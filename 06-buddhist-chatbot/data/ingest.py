import sys
import os
import json
import glob
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent))

from openai import OpenAI
from pinecone import Pinecone, ServerlessSpec
from config import settings

client = OpenAI(api_key=settings.openai_api_key)
pc = Pinecone(api_key=settings.pinecone_api_key)


def init_index():
    existing = [i.name for i in pc.list_indexes()]
    if settings.pinecone_index_name not in existing:
        pc.create_index(
            name=settings.pinecone_index_name,
            dimension=1536,
            metric="cosine",
            spec=ServerlessSpec(cloud="aws", region="us-east-1")
        )
        print(f"✅ 인덱스 '{settings.pinecone_index_name}' 생성 완료")
    else:
        print(f"✅ 인덱스 '{settings.pinecone_index_name}' 이미 존재")
    return pc.Index(settings.pinecone_index_name)


def parse_sutta(file_path: str) -> list[dict]:
    """JSON 파일을 섹션 단위로 청킹"""
    with open(file_path, "r", encoding="utf-8") as f:
        data = json.load(f)

    # 파일명에서 경전 ID 추출 (mn1_translation-en-sujato.json → mn1)
    sutta_id = Path(file_path).name.split("_")[0]

    chunks = []
    current_texts = []
    current_section = None

    for key, text in data.items():
        if not text.strip() or text.strip() == "…":
            continue

        # 섹션 추출: mn1:3.1 → mn1:3
        section = key.rsplit(".", 1)[0]

        if current_section != section:
            if current_texts:
                chunks.append({
                    "text": " ".join(current_texts),
                    "sutta_id": sutta_id,
                    "section": current_section,
                    "source": f"SuttaCentral/{sutta_id}"
                })
            current_texts = [text]
            current_section = section
        else:
            current_texts.append(text)

    # 마지막 청크
    if current_texts:
        chunks.append({
            "text": " ".join(current_texts),
            "sutta_id": sutta_id,
            "section": current_section,
            "source": f"SuttaCentral/{sutta_id}"
        })

    return chunks


def embed_texts(texts: list[str]) -> list[list[float]]:
    response = client.embeddings.create(
        model="text-embedding-3-small",
        input=texts
    )
    return [r.embedding for r in response.data]


def upsert_chunks(index, chunks: list[dict], batch_size: int = 50):
    for i in range(0, len(chunks), batch_size):
        batch = chunks[i:i + batch_size]
        texts = [c["text"] for c in batch]
        embeddings = embed_texts(texts)

        vectors = [
            {
                "id": f"{c['section']}_{i+j}",
                "values": embeddings[j],
                "metadata": {
                    "text": c["text"],
                    "sutta_id": c["sutta_id"],
                    "section": c["section"],
                    "source": c["source"]
                }
            }
            for j, c in enumerate(batch)
        ]
        index.upsert(vectors=vectors)
        print(f"  📤 {i + len(batch)}개 업로드 완료")


def main():
    print("🪷 Pinecone 인덱스 초기화 중...\n")
    index = init_index()

    # an, dn, mn, sn, kn 전체 수집
    json_files = glob.glob(
        f"{settings.data_path}/**/*.json",
        recursive=True
    )
    print(f"📖 경전 파일 {len(json_files)}개 발견\n")

    all_chunks = []
    for file_path in json_files:
        chunks = parse_sutta(file_path)
        all_chunks.extend(chunks)
        print(f"  - {Path(file_path).name}: {len(chunks)}개 청크")

    print(f"\n총 {len(all_chunks)}개 청크 → Pinecone 업로드 시작\n")
    upsert_chunks(index, all_chunks)
    print("\n🎉 데이터 적재 완료!")


if __name__ == "__main__":
    main()