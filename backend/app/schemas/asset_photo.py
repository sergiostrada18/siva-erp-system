from pydantic import BaseModel, Field
from typing import Optional
from datetime import datetime
from app.models.asset_photo import PhotoCategory

class AssetPhotoBase(BaseModel):
    description: Optional[str] = None
    category: PhotoCategory = PhotoCategory.GENERAL

class AssetPhotoCreate(AssetPhotoBase):
    pass

class AssetPhotoUpdate(BaseModel):
    description: Optional[str] = None
    category: Optional[PhotoCategory] = None

class AssetPhotoResponse(AssetPhotoBase):
    id: str
    asset_id: str
    filename: str
    original_name: Optional[str] = None
    mime_type: Optional[str] = None
    file_size: Optional[int] = None
    thumbnail_url: Optional[str] = None
    download_url: Optional[str] = None
    upload_date: datetime
    uploaded_by: Optional[str] = None
    width: Optional[int] = None
    height: Optional[int] = None
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True
