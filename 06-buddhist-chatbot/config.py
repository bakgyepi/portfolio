from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    pinecone_api_key: str
    openai_api_key: str
    # 현재 미사용 (배포 환경에서 없어도 서버가 뜨도록 기본값 지정)
    groq_api_key: str = ""
    gemini_api_key: str = ""
    pinecone_index_name: str = "buddhist-texts"
    data_path: str = "../bilara-data/translation/en/sujato/sutta"
    top_k: int = 5

    # 배포 설정 (Render 환경변수로 덮어쓰기 가능)
    allowed_origins: str = "http://localhost:5173,https://bakgyepi.github.io"
    rate_limit: str = "10/minute;100/day"

    class Config:
        env_file = ".env"

settings = Settings()