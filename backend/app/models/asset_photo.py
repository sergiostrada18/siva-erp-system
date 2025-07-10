from beanie import Document
from pydantic import Field
from typing import Optional
from datetime import datetime
from enum import Enum

class PhotoCategory(str, Enum):
    GENERAL = "general"
    FRONT = "front"
    BACK = "back"
    SIDE = "side"
    SERIAL = "serial"
    DAMAGE = "damage"
    DETAIL = "detail"
    INSTALLATION = "installation"

class AssetPhoto(Document):
    asset_id: str = Field(..., description="ID del activo")
    filename: str = Field(..., description="Nombre del archivo")
    original_name: Optional[str] = Field(None, description="Nombre original del archivo")
    description: Optional[str] = Field(None, description="Descripción de la foto")
    category: PhotoCategory = Field(PhotoCategory.GENERAL, description="Categoría de la foto")
    
    # Información del archivo
    mime_type: Optional[str] = Field(None, description="Tipo MIME del archivo")
    file_size: Optional[int] = Field(None, description="Tamaño del archivo en bytes")
    file_path: str = Field(..., description="Ruta del archivo en el sistema")
    
    # URLs generadas
    thumbnail_url: Optional[str] = Field(None, description="URL de la miniatura")
    download_url: Optional[str] = Field(None, description="URL de descarga")
    
    # Metadatos
    upload_date: datetime = Field(default_factory=datetime.utcnow)
    uploaded_by: Optional[str] = Field(None, description="ID del usuario que subió la foto")
    
    # Información de la imagen
    width: Optional[int] = Field(None, description="Ancho de la imagen en píxeles")
    height: Optional[int] = Field(None, description="Alto de la imagen en píxeles")
    
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    
    class Settings:
        name = "asset_photos"
        indexes = [
            "asset_id",
            "category",
            "upload_date",
            "uploaded_by",
        ]
