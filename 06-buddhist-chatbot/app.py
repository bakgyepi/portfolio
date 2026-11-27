# app.py
import streamlit as st
import requests
import json
import time

API_URL = "http://localhost:8001"

st.markdown("""
<style>
/* 채팅 아이콘 숨기기 */
[data-testid="stChatMessageAvatarUser"],
[data-testid="stChatMessageAvatarAssistant"] {
    display: none;
}
</style>
""", unsafe_allow_html=True)

st.set_page_config(
    page_title="부처님과의 대화",
    page_icon="🪷",
    layout="centered"
)

st.subheader("🪷 붓다톡..")
st.caption("경전에 근거한 부처님의 말씀을 전해드립니다.")

if "messages" not in st.session_state:
    st.session_state.messages = []

for msg in st.session_state.messages:
    with st.chat_message(msg["role"]):
        st.markdown(msg["content"])
        if msg.get("sources"):
            with st.expander("📖 참고 경전"):
                for source in msg["sources"]:
                    st.caption(source)

if prompt := st.chat_input("마음속 고민을 말씀해 주세요..."):

    with st.chat_message("user"):
        st.markdown(prompt)
    st.session_state.messages.append({
        "role": "user",
        "content": prompt
    })

    with st.chat_message("assistant"):
        sources = []
        full_answer = ""
        answer_placeholder = st.empty()

        try:
            history = [
                {"role": m["role"], "content": m["content"]}
                for m in st.session_state.messages[:-1]
            ]
            with st.spinner("부처님께서 대답을 준비중이십니다..."):
                with requests.post(
                    f"{API_URL}/chat/stream",
                    json={
                        "message": prompt,
                        "session_id": "streamlit",
                        "history": history
                    },
                    stream=True
                ) as response:
                    for line in response.iter_lines():
                        if not line:
                            continue
                        line = line.decode("utf-8")
                        if not line.startswith("data: "):
                            continue

                        data = json.loads(line[6:])

                        if data["type"] == "sources":
                            sources = data["sources"]

                        elif data["type"] == "token":
                            full_answer += data["token"]
                            answer_placeholder.markdown(full_answer + "▌")
                            if any(data["token"].endswith(p) for p in [".", "!", "?", "다.", "오.", "니다."]):
                                time.sleep(0.5)

                        elif data["type"] == "error":
                            full_answer = f"오류가 발생했습니다.\n\n```\n{data['message']}\n```"
                            answer_placeholder.markdown(full_answer)
                            break

                        elif data["type"] == "done":
                            answer_placeholder.markdown(full_answer)

        except Exception as e:
            full_answer = f"죄송합니다. 서버 연결에 문제가 생겼습니다.\n\n```\n{type(e).__name__}: {e}\n```"
            answer_placeholder.markdown(full_answer)

        if sources:
            with st.expander("📖 참고 경전"):
                for source in sources:
                    st.caption(source)

    st.session_state.messages.append({
        "role": "assistant",
        "content": full_answer,
        "sources": sources
    })