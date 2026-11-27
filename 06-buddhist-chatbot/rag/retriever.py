from pinecone import Pinecone
from openai import OpenAI
from config import settings

pc = Pinecone(api_key=settings.pinecone_api_key)
index = pc.Index(settings.pinecone_index_name)
client = OpenAI(api_key=settings.openai_api_key)


def embed_query(query: str) -> list[float]:
    response = client.embeddings.create(
        model="text-embedding-3-small",
        input=query
    )
    return response.data[0].embedding


def retrieve(query: str) -> list[dict]:
    """쿼리와 유사한 경전 청크 검색"""
    embedding = embed_query(query)
    results = index.query(
        vector=embedding,
        top_k=settings.top_k,
        include_metadata=True
    )
    return [
        {
            "text": match.metadata["text"],
            "source": match.metadata["source"],
            "section": match.metadata["section"],
            "score": match.score
        }
        for match in results.matches
    ]