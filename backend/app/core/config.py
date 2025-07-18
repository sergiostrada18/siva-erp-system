from typing import List, Union
from pydantic import BaseModel, field_validator
from pydantic_settings import BaseSettings
import os


class Settings(BaseSettings):
    PROJECT_NAME: str = "Sistema ERP Integral"
    VERSION: str = "1.0.0"
    API_V1_STR: str = "/api/v1"
    
    # Database - These will be overridden by .env file
    MONGODB_URL: str = "mongodb://localhost:27017"
    DATABASE_NAME: str = "erp_db"
    
    # Security
    SECRET_KEY: str = "your-secret-key-here"
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 30
    
    # CORS
    BACKEND_CORS_ORIGINS: List[str] = [
        "http://localhost:3000", 
        "http://localhost:5173",
        "http://localhost:8080",
        "http://localhost:58622",
        "http://127.0.0.1:58622",
        "http://localhost:*",
        "http://127.0.0.1:*"
    ]
    
    @field_validator("BACKEND_CORS_ORIGINS", mode="before")
    @classmethod
    def assemble_cors_origins(cls, v: Union[str, List[str]]) -> Union[List[str], str]:
        if isinstance(v, str) and not v.startswith("["):
            return [i.strip() for i in v.split(",")]
        elif isinstance(v, (list, str)):
            return v
    
    # Environment
    ENVIRONMENT: str = "development"
    DEBUG: bool = False
    
    # File uploads
    UPLOAD_DIR: str = "uploads"
    MAX_UPLOAD_SIZE: int = 10 * 1024 * 1024  # 10MB
    
    # Reloj Checador
    CHECADOR_DB_PATH: str = ""
    
    model_config = {
        "env_file": ".env",
        "case_sensitive": True,
        "extra": "ignore"
    }


settings = Settings()
