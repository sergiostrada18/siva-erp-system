from typing import Union, Optional, List
from pydantic import BaseModel, EmailStr
from beanie import PydanticObjectId
from datetime import datetime
from app.models.user import UserRole, UserStatus

class UserBase(BaseModel):
    email: Optional[EmailStr] = None
    full_name: Optional[str] = None
    role: Optional[UserRole] = UserRole.EMPLOYEE
    status: Optional[UserStatus] = UserStatus.PENDING
    is_active: Optional[bool] = True
    department: Optional[str] = None
    phone_number: Optional[str] = None
    profile_image_url: Optional[str] = None
    permissions: List[str] = []

class UserCreate(UserBase):
    email: EmailStr
    password: str
    full_name: str
    role: UserRole = UserRole.EMPLOYEE

class UserUpdate(UserBase):
    password: Optional[str] = None

class UserChangePassword(BaseModel):
    new_password: str
    force_change: bool = False

class UserSearch(BaseModel):
    query: Optional[str] = None
    role: Optional[UserRole] = None
    status: Optional[UserStatus] = None
    department: Optional[str] = None

class UserInDB(UserBase):
    id: Optional[PydanticObjectId] = None
    hashed_password: str
    created_at: datetime
    updated_at: datetime
    last_login: Optional[datetime] = None
    must_change_password: bool = True
    password_last_changed: Optional[datetime] = None

class UserResponse(BaseModel):
    id: str
    email: str
    full_name: str
    role: UserRole
    status: UserStatus
    is_active: bool
    created_at: datetime
    updated_at: datetime
    last_login: Optional[datetime] = None
    department: Optional[str] = None
    phone_number: Optional[str] = None
    profile_image_url: Optional[str] = None
    must_change_password: bool
    password_last_changed: Optional[datetime] = None
    permissions: List[str]
    
    class Config:
        from_attributes = True
