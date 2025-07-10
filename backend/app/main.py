from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
import os
from dotenv import load_dotenv

from app.core.config import settings
from app.api.v1.api import api_router
from app.db.database import init_database

# Load environment variables
load_dotenv()

app = FastAPI(
    title="Sistema ERP Integral",
    description="Sistema completo de Planificación de Recursos Empresariales para empresas industriales",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc"
)

# Set up CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Permitir todos los orígenes para desarrollo
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include API routes
app.include_router(api_router, prefix="/api/v1")

@app.on_event("startup")
async def startup_event():
    """Initialize database on startup"""
    await init_database()

@app.get("/")
async def root():
    return {"message": "Bienvenido al Sistema ERP Integral"}

@app.get("/health")
async def health_check():
    return {"status": "healthy", "message": "Sistema funcionando correctamente"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
