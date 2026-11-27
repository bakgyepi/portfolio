# main.py
from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import StreamingResponse
from pydantic import BaseModel, Field
from slowapi import Limiter, _rate_limit_exceeded_handler
from slowapi.errors import RateLimitExceeded
from slowapi.util import get_remote_address
from graph.builder import build_graph
from langchain_groq import ChatGroq
from langchain_openai import ChatOpenAI
from config import settings
from rag.prompt import build_prompt
import json
import logging

logger = logging.getLogger("uvicorn.error")

# IP당 요청 제한 (API 비용 보호)
limiter = Limiter(key_func=get_remote_address)

app = FastAPI()
app.state.limiter = limiter
app.add_exception_handler(RateLimitExceeded, _rate_limit_exceeded_handler)

app.add_middleware(
    CORSMiddleware,
    allow_origins=[o.strip() for o in settings.allowed_origins.split(",") if o.strip()],
    allow_methods=["GET", "POST"],
    allow_headers=["Content-Type"],
)
graph = build_graph()

# llm = ChatGroq(
#     model="llama-3.3-70b-versatile",
#     api_key=settings.groq_api_key,
#     temperature=0.7
# )

llm = ChatOpenAI(
    model="gpt-4o-mini",
    api_key=settings.openai_api_key,
    temperature=0.7
)

# 요청 모델
class ChatRequest(BaseModel):
    message: str = Field(min_length=1, max_length=1000)
    session_id: str = Field(default="default", max_length=100)
    history: list[dict] = Field(default=[], max_length=20)

# 응답 모델
class ChatResponse(BaseModel):
    answer: str
    sources: list[str]

@app.get("/")
def root():
    return {"message": "부처님 서버가 실행 중.."}

@app.post("/chat", response_model=ChatResponse)
@limiter.limit(settings.rate_limit)
async def chat(request: Request, body: ChatRequest):
    result = graph.invoke({
        "query": body.message,
        "history": body.history
    })
    sources = list(set([
        doc["source"] for doc in result.get("docs", [])
    ]))
    return ChatResponse(
        answer=result["answer"],
        sources=sources
    )

@app.post("/chat/stream")
@limiter.limit(settings.rate_limit)
async def chat_stream(request: Request, body: ChatRequest):
    """스트리밍 응답 엔드포인트"""

    async def generate_stream():
        try:
            result = graph.invoke({
                "query": body.message,
                "history": body.history
            })

            docs = result.get("docs", [])
            sources = list(set([doc["source"] for doc in docs]))
            context = "\n\n".join([
                f"[{doc['source']}]\n{doc['text']}" for doc in docs
            ])
            history_text = "\n".join([
                f"{'수행자' if h['role'] == 'user' else '부처님'}: {h['content']}"
                for h in body.history[-6:]
            ])

            yield f"data: {json.dumps({'type': 'sources', 'sources': sources}, ensure_ascii=False)}\n\n"

            prompt = build_prompt(body.message, context, history_text)
            async for chunk in llm.astream(prompt):
                token = chunk.content
                if token:
                    yield f"data: {json.dumps({'type': 'token', 'token': token}, ensure_ascii=False)}\n\n"

            yield f"data: {json.dumps({'type': 'done'}, ensure_ascii=False)}\n\n"

        except Exception:
            # 내부 오류 상세는 서버 로그에만 남기고 클라이언트에는 노출하지 않음
            logger.exception("chat_stream failed")
            yield f"data: {json.dumps({'type': 'error', 'message': '잠시 후 다시 시도해 주세요.'}, ensure_ascii=False)}\n\n"

    return StreamingResponse(
        generate_stream(),
        media_type="text/event-stream",
        headers={"Cache-Control": "no-cache", "X-Accel-Buffering": "no"}
    )