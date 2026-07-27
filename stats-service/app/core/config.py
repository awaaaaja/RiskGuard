from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    PROJECT_NAME: str = "RiskGuard Stats Service"
    VERSION: str = "0.1.0"
    CORS_ORIGINS: list[str] = ["http://localhost:5173", "http://localhost:4173"]

    class Config:
        env_file = ".env"
        env_file_encoding = "utf-8"


settings = Settings()
