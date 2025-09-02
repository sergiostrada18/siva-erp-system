from beanie import Document
from pydantic import EmailStr, Field
from typing import Optional, List
from datetime import datetime
from enum import Enum

class UserRole(str, Enum):
    ADMIN = "admin"
    MANAGER = "manager"
    SUPERVISOR = "supervisor"
    EMPLOYEE = "employee"
    VIEWER = "viewer"
    IT_MANAGER = "it_manager"
    IT_TECHNICIAN = "it_technician"

class UserStatus(str, Enum):
    ACTIVE = "active"
    INACTIVE = "inactive"
    SUSPENDED = "suspended"
    PENDING = "pending"

class User(Document):
    email: EmailStr
    hashed_password: str
    full_name: str
    role: UserRole = UserRole.EMPLOYEE
    status: UserStatus = UserStatus.PENDING
    is_active: bool = True
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    last_login: Optional[datetime] = None
    department: Optional[str] = None
    phone_number: Optional[str] = None
    profile_image_url: Optional[str] = None
    must_change_password: bool = True
    password_last_changed: Optional[datetime] = None
    permissions: List[str] = Field(default_factory=list)
    
    class Settings:
        name = "users"
        indexes = [
            "email",
            "role",
            "status",
            "department",
        ]
