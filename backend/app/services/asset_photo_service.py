import os
import uuid
import aiofiles
from fastapi import UploadFile, HTTPException, status
from typing import List, Optional
from PIL import Image
from io import BytesIO
from pathlib import Path
from datetime import datetime
from app.models.asset_photo import AssetPhoto, PhotoCategory
from app.models.asset import Asset
from app.core.config import settings
from beanie import PydanticObjectId
import logging

logger = logging.getLogger(__name__)

class AssetPhotoService:
    def __init__(self):
        self.upload_dir = Path(settings.UPLOAD_DIR) / "asset_photos"
        self.thumbnail_dir = self.upload_dir / "thumbnails"
        self.max_file_size = 5 * 1024 * 1024  # 5MB
        self.allowed_extensions = {'.jpg', '.jpeg', '.png', '.gif', '.bmp', '.webp'}
        self.thumbnail_size = (300, 300)
        
        # Crear directorios si no existen
        self.upload_dir.mkdir(parents=True, exist_ok=True)
        self.thumbnail_dir.mkdir(parents=True, exist_ok=True)
    
    async def validate_file(self, file: UploadFile) -> None:
        """Validar archivo antes de subir"""
        if not file.filename:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Nombre de archivo requerido"
            )
        
        # Verificar extensión
        file_extension = Path(file.filename).suffix.lower()
        if file_extension not in self.allowed_extensions:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"Tipo de archivo no permitido. Extensiones permitidas: {', '.join(self.allowed_extensions)}"
            )
        
        # Verificar tamaño
        file.file.seek(0, 2)  # Ir al final del archivo
        file_size = file.file.tell()
        file.file.seek(0)  # Volver al inicio
        
        if file_size > self.max_file_size:
            raise HTTPException(
                status_code=status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
                detail=f"Archivo demasiado grande. Tamaño máximo: {self.max_file_size / (1024*1024):.1f}MB"
            )
    
    async def create_thumbnail(self, image_path: Path, thumbnail_path: Path) -> tuple[int, int]:
        """Crear miniatura de la imagen"""
        try:
            with Image.open(image_path) as img:
                # Obtener dimensiones originales
                original_width, original_height = img.size
                
                # Convertir a RGB si es necesario
                if img.mode != 'RGB':
                    img = img.convert('RGB')
                
                # Crear miniatura manteniendo proporción
                img.thumbnail(self.thumbnail_size, Image.Resampling.LANCZOS)
                
                # Guardar miniatura
                img.save(thumbnail_path, 'JPEG', quality=85)
                
                return original_width, original_height
        except Exception as e:
            logger.error(f"Error creando miniatura: {e}")
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail="Error al procesar la imagen"
            )
    
    async def save_file(self, file: UploadFile, asset_id: str) -> tuple[str, str, int, int]:
        """Guardar archivo y crear miniatura"""
        # Generar nombre único para el archivo
        file_extension = Path(file.filename).suffix.lower()
        unique_filename = f"{asset_id}_{uuid.uuid4()}{file_extension}"
        
        # Rutas de archivo
        file_path = self.upload_dir / unique_filename
        thumbnail_path = self.thumbnail_dir / f"thumb_{unique_filename}"
        
        try:
            # Guardar archivo original
            async with aiofiles.open(file_path, 'wb') as f:
                content = await file.read()
                await f.write(content)
            
            # Crear miniatura y obtener dimensiones
            width, height = await self.create_thumbnail(file_path, thumbnail_path)
            
            return str(file_path), str(thumbnail_path), width, height
            
        except Exception as e:
            # Limpiar archivos si hay error
            if file_path.exists():
                file_path.unlink()
            if thumbnail_path.exists():
                thumbnail_path.unlink()
            raise e
    
    async def upload_photo(
        self,
        asset_id: str,
        file: UploadFile,
        description: Optional[str] = None,
        category: PhotoCategory = PhotoCategory.GENERAL,
        user_id: Optional[str] = None
    ) -> AssetPhoto:
        """Subir foto de activo"""
        
        # Verificar que el activo existe
        asset = await Asset.get(PydanticObjectId(asset_id))
        if not asset:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Activo no encontrado"
            )
        
        # Validar archivo
        await self.validate_file(file)
        
        # Guardar archivo
        file_path, thumbnail_path, width, height = await self.save_file(file, asset_id)
        
        # Obtener tamaño del archivo guardado
        file_size = Path(file_path).stat().st_size
        
        # Crear registro en base de datos
        photo = AssetPhoto(
            asset_id=asset_id,
            filename=Path(file_path).name,
            original_name=file.filename,
            description=description,
            category=category,
            mime_type=file.content_type,
            file_size=file_size,
            file_path=file_path,
            thumbnail_url=f"/api/v1/inventory/assets/{asset_id}/photos/thumbnails/{Path(thumbnail_path).name}",
            download_url=f"/api/v1/inventory/assets/{asset_id}/photos/{Path(file_path).name}/download",
            uploaded_by=user_id,
            width=width,
            height=height
        )
        
        await photo.insert()
        return photo
    
    async def get_asset_photos(self, asset_id: str) -> List[AssetPhoto]:
        """Obtener todas las fotos de un activo"""
        photos = await AssetPhoto.find({"asset_id": asset_id}).sort("-upload_date").to_list()
        return photos
    
    async def get_photo_by_id(self, asset_id: str, photo_id: str) -> Optional[AssetPhoto]:
        """Obtener foto específica"""
        photo = await AssetPhoto.get(PydanticObjectId(photo_id))
        if photo and photo.asset_id == asset_id:
            return photo
        return None
    
    async def get_photo(self, photo_id: str) -> Optional[AssetPhoto]:
        """Obtener foto por ID"""
        try:
            return await AssetPhoto.get(PydanticObjectId(photo_id))
        except Exception as e:
            logger.error(f"Error obteniendo foto: {e}")
            return None
    
    async def delete_photo(self, asset_id: str, photo_id: str) -> bool:
        """Eliminar foto"""
        photo = await self.get_photo_by_id(asset_id, photo_id)
        if not photo:
            return False
        
        # Eliminar archivos del sistema
        try:
            file_path = Path(photo.file_path)
            if file_path.exists():
                file_path.unlink()
            
            # Eliminar miniatura
            thumbnail_name = f"thumb_{Path(photo.file_path).name}"
            thumbnail_path = self.thumbnail_dir / thumbnail_name
            if thumbnail_path.exists():
                thumbnail_path.unlink()
        except Exception as e:
            logger.error(f"Error eliminando archivos: {e}")
        
        # Eliminar registro de base de datos
        await photo.delete()
        return True
    
    async def update_photo(
        self,
        asset_id: str,
        photo_id: str,
        description: Optional[str] = None,
        category: Optional[PhotoCategory] = None
    ) -> Optional[AssetPhoto]:
        """Actualizar información de foto"""
        photo = await self.get_photo_by_id(asset_id, photo_id)
        if not photo:
            return None
        
        if description is not None:
            photo.description = description
        if category is not None:
            photo.category = category
        
        photo.updated_at = datetime.utcnow()
        await photo.save()
        return photo
    
    def get_file_path(self, filename: str) -> Path:
        """Obtener ruta completa del archivo"""
        return self.upload_dir / filename
    
    def get_thumbnail_path(self, filename: str) -> Path:
        """Obtener ruta completa de la miniatura"""
        return self.thumbnail_dir / filename
