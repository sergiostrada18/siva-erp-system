from typing import Union, Optional
from pydantic import BaseModel, EmailStr
from beanie import PydanticObjectId

class UserBase(BaseModel):
    email: Optional[EmailStr] = None
    is_active: Optional[bool] = True
    is_superuser: bool = False
    full_name: Optional[str] = None
    role: Optional[str] = "user"

class UserCreate(UserBase):
    email: EmailStr
    password: str
    full_name: str

class UserUpdate(UserBase):
    password: Optional[str] = None

class UserInDB(UserBase):
    id: Optional[PydanticObjectId] = None

class User(UserInDB):
    pass

class UserResponse(BaseModel):
    id: str
    email: str
    full_name: str
    is_active: bool
    role: str
    created_at: str
    
    class Config:
        from_attributes = True
