#!/usr/bin/env python3
"""
Configuración de producción para SIVA ERP
"""

import os
from typing import List

class ProductionSettings:
    # Base de datos MongoDB Atlas
    MONGODB_URL: str = os.getenv("MONGODB_URL", "mongodb+srv://username:password@cluster.mongodb.net/erp_db?retryWrites=true&w=majority")
    DATABASE_NAME: str = os.getenv("DATABASE_NAME", "erp_db")
    
    # Configuración de la aplicación
    APP_NAME: str = "SIVA ERP System"
    APP_VERSION: str = "1.0.0"
    DEBUG: bool = False
    
    # Configuración de CORS
    BACKEND_CORS_ORIGINS: List[str] = [
        "http://localhost:3000",  # Flutter web local
        "https://your-frontend-domain.vercel.app",  # Tu dominio de frontend
        "https://siva-erp-frontend.vercel.app",  # Ejemplo
    ]
    
    # Configuración de JWT
    SECRET_KEY: str = os.getenv("SECRET_KEY", "your-super-secret-key-change-this-in-production")
    ACCESS_TOKEN_EXPIRE_MINUTES: int = int(os.getenv("ACCESS_TOKEN_EXPIRE_MINUTES", "60"))
    ALGORITHM: str = "HS256"
    
    # Configuración del servidor
    HOST: str = "0.0.0.0"
    PORT: int = int(os.getenv("PORT", "8000"))
    
    # Configuración de archivos
    UPLOAD_DIR: str = os.getenv("UPLOAD_DIR", "/tmp/uploads")
    MAX_FILE_SIZE: int = 10 * 1024 * 1024  # 10MB
    
    # Configuración de logging
    LOG_LEVEL: str = os.getenv("LOG_LEVEL", "INFO")

# Instancia de configuración
settings = ProductionSettings()
