import re
from langchain_openai import ChatOpenAI
from config import settings
from rag.retriever import retrieve
from rag.prompt import build_prompt

llm = ChatOpenAI(
    model="gpt-4o-mini",
    api_key=settings.openai_api_key,
    temperature=0.7
)

# ── 노드 1: 주제 가드 ──────────────────────────────
def topic_guard(state: dict) -> dict:
    """불교/삶의 고민 관련 질문인지 판단"""
    query = state["query"]
    prompt = f"""
다음 질문이 불교 가르침, 삶의 고민, 마음 수행, 인간관계, 괴로움과 관련된 주제인지 판단하세요.
관련 있으면 "yes", 없으면 "no"만 답하세요.

질문: {query}
"""
    response = llm.invoke(prompt)
    is_relevant = "yes" in response.content.lower()
    return {**state, "is_relevant": is_relevant}


# ── 노드 2: 경전 검색 ──────────────────────────────
def retrieve_docs(state: dict) -> dict:
    """Pinecone에서 관련 경전 청크 검색"""
    docs = retrieve(state["query"])
    return {**state, "docs": docs}


# ── 노드 3: 문서 품질 평가 ──────────────────────────
def grade_docs(state: dict) -> dict:
    """검색된 경전이 질문과 실제로 관련 있는지 평가"""
    query = state["query"]
    docs = state["docs"]

    graded = []
    for doc in docs:
        prompt = f"""
다음 경전 구절이 질문에 답하는 데 관련이 있는지 판단하세요.
관련 있으면 "yes", 없으면 "no"만 답하세요.

질문: {query}
경전: {doc['text']}
"""
        response = llm.invoke(prompt)
        if "yes" in response.content.lower():
            graded.append(doc)

    return {**state, "docs": graded}


# ── 노드 4: 답변 생성 ──────────────────────────────
def generate(state: dict) -> dict:
    """부처님 말투로 답변 생성"""
    query = state["query"]
    docs = state["docs"]
    history = state.get("history", [])

    context = "\n\n".join([
        f"[{doc['source']}]\n{doc['text']}" for doc in docs
    ])

    history_text = "\n".join([
        f"{'수행자' if h['role'] == 'user' else '부처님'}: {h['content']}"
        for h in history[-6:]  # 최근 3턴만 유지
    ])

    prompt = build_prompt(query, context, history_text)
    response = llm.invoke(prompt)
    return {**state, "answer": response.content}


# ── 노드 5: 환각 체크 ──────────────────────────────
def check_hallucination(state: dict) -> dict:
    """답변이 경전에 근거했는지 확인"""
    answer = state["answer"]
    docs = state["docs"]
    context = "\n".join([doc["text"] for doc in docs])

    prompt = f"""
다음 답변이 제공된 경전 내용에 근거하고 있는지 판단하세요.
근거가 있으면 "yes", 경전과 무관한 내용이 많으면 "no"만 답하세요.

경전: {context}
답변: {answer}
"""
    response = llm.invoke(prompt)
    is_grounded = "yes" in response.content.lower()
    return {**state, "is_grounded": is_grounded}


_NIKAYA_KO = {
    "dn": "디가 니까야",
    "mn": "맛지마 니까야",
    "sn": "상윳따 니까야",
    "an": "앙굿따라 니까야",
    "kn": "쿠다까 니까야",
}

def _source_to_korean(source: str) -> str:
    """SuttaCentral/mn1 → 맛지마 니까야 제1경"""
    sutta_id = source.split("/")[-1]
    match = re.match(r"^([a-z]+)(\d+.*)", sutta_id)
    if not match:
        return source
    prefix, number = match.group(1), match.group(2)
    nikaya = _NIKAYA_KO.get(prefix, prefix.upper())
    return f"{nikaya} 제{number}경"


# ── 노드 6: 한국어 필터 ────────────────────────────
def filter_korean(state: dict) -> dict:
    """한국어·숫자·기본 문장부호 외 문자(한문·영어·태국어 등) 제거, 출처 한글화"""
    text = state.get("answer", "")
    cleaned = re.sub(
        r"[^가-힣ᄀ-ᇿ㄰-㆏0-9\s\n.,!?…·\-~()\[\]'\"『』「」《》〈〉【】:;%]",
        "",
        text
    )
    cleaned = re.sub(r" {2,}", " ", cleaned)
    cleaned = re.sub(r"\n{3,}", "\n\n", cleaned)

    ko_docs = [
        {**doc, "source": _source_to_korean(doc["source"])}
        for doc in state.get("docs", [])
    ]

    return {**state, "answer": cleaned.strip(), "docs": ko_docs}


# ── 노드 7: 주제 벗어난 경우 ───────────────────────
def out_of_scope(state: dict) -> dict:
    return {
        **state,
        "answer": "수행자여, 저는 삶의 괴로움과 마음 수행에 관한 이야기를 나눌 수 있습니다. 마음속 고민이 있다면 편히 말씀해 주세요."
    }