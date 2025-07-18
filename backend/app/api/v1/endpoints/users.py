from fastapi import APIRouter, Depends, HTTPException, status, Query
from typing import Any, List, Optional
from beanie import PydanticObjectId
from datetime import datetime

from app.models.user import User, UserRole, UserStatus
from app.core.security import get_current_user, get_password_hash
from app.schemas.user import (
    UserCreate, UserUpdate, UserInDB, UserResponse, 
    UserChangePassword, UserSearch
)

router = APIRouter()

@router.get("/", response_model=List[UserResponse])
async def get_users(
    skip: int = 0,
    limit: int = 100,
    current_user: User = Depends(get_current_user)
) -> Any:
    """
    Retrieve users - Admin only
    """
    if current_user.role != UserRole.ADMIN:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="No tienes permisos para ver usuarios"
        )
    
    users = await User.find().skip(skip).limit(limit).to_list()
    result = []
    for user in users:
        user_dict = user.dict()
        user_dict["id"] = str(user.id)
        result.append(UserResponse(**user_dict))
    return result

@router.get("/search", response_model=List[UserResponse])
async def search_users(
    query: Optional[str] = Query(None, description="Buscar por nombre o email"),
    role: Optional[UserRole] = Query(None, description="Filtrar por rol"),
    status: Optional[UserStatus] = Query(None, description="Filtrar por estado"),
    department: Optional[str] = Query(None, description="Filtrar por departamento"),
    current_user: User = Depends(get_current_user)
) -> Any:
    """
    Search users with criteria - Admin only
    """
    if current_user.role != UserRole.ADMIN:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="No tienes permisos para buscar usuarios"
        )
    
    filters = {}
    if role:
        filters["role"] = role
    if status:
        filters["status"] = status
    if department:
        filters["department"] = department
    
    query_obj = User.find(filters)
    
    if query:
        # Búsqueda por texto en nombre o email
        query_obj = User.find({
            "$and": [
                filters,
                {
                    "$or": [
                        {"full_name": {"$regex": query, "$options": "i"}},
                        {"email": {"$regex": query, "$options": "i"}}
                    ]
                }
            ]
        })
    
    users = await query_obj.to_list()
    result = []
    for user in users:
        user_dict = user.dict()
        user_dict["id"] = str(user.id)
        result.append(UserResponse(**user_dict))
    return result

@router.get("/{user_id}", response_model=UserResponse)
async def get_user(
    user_id: PydanticObjectId,
    current_user: User = Depends(get_current_user)
) -> Any:
    """
    Get user by ID - Admin only
    """
    if current_user.role != UserRole.ADMIN:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="No tienes permisos para ver usuarios"
        )
    
    user = await User.get(user_id)
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Usuario no encontrado"
        )
    user_dict = user.dict()
    user_dict["id"] = str(user.id)
    return UserResponse(**user_dict)

@router.post("/", response_model=UserResponse)
async def create_user(
    user_data: UserCreate,
    current_user: User = Depends(get_current_user)
) -> Any:
    """
    Create new user - Admin only
    """
    if current_user.role != UserRole.ADMIN:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="No tienes permisos para crear usuarios"
        )
    
    # Check if user already exists
    existing_user = await User.find_one(User.email == user_data.email)
    if existing_user:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="El usuario con este email ya existe"
        )
    
    # Create new user
    user_dict = user_data.dict(exclude={"password"})
    user_dict["hashed_password"] = get_password_hash(user_data.password)
    user_dict["created_at"] = datetime.utcnow()
    user_dict["updated_at"] = datetime.utcnow()
    user_dict["password_last_changed"] = datetime.utcnow()
    
    user = User(**user_dict)
    await user.insert()
    user_dict = user.dict()
    user_dict["id"] = str(user.id)
    return UserResponse(**user_dict)

@router.put("/{user_id}", response_model=UserResponse)
async def update_user(
    user_id: PydanticObjectId,
    user_data: UserUpdate,
    current_user: User = Depends(get_current_user)
) -> Any:
    """
    Update user - Admin only
    """
    if current_user.role != UserRole.ADMIN:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="No tienes permisos para actualizar usuarios"
        )
    
    user = await User.get(user_id)
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Usuario no encontrado"
        )
    
    update_data = user_data.dict(exclude_unset=True, exclude={"password"})
    update_data["updated_at"] = datetime.utcnow()
    
    # Hash password if provided
    if user_data.password:
        update_data["hashed_password"] = get_password_hash(user_data.password)
        update_data["password_last_changed"] = datetime.utcnow()
        update_data["must_change_password"] = False
    
    for field, value in update_data.items():
        setattr(user, field, value)
    
    await user.save()
    user_dict = user.dict()
    user_dict["id"] = str(user.id)
    return UserResponse(**user_dict)

@router.post("/{user_id}/change-password")
async def change_user_password(
    user_id: PydanticObjectId,
    password_data: UserChangePassword,
    current_user: User = Depends(get_current_user)
) -> Any:
    """
    Change user password - Admin only
    """
    if current_user.role != UserRole.ADMIN:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="No tienes permisos para cambiar contraseñas"
        )
    
    user = await User.get(user_id)
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Usuario no encontrado"
        )
    
    user.hashed_password = get_password_hash(password_data.new_password)
    user.password_last_changed = datetime.utcnow()
    user.must_change_password = password_data.force_change
    user.updated_at = datetime.utcnow()
    
    await user.save()
    return {"message": "Contraseña actualizada exitosamente"}

@router.delete("/{user_id}")
async def delete_user(
    user_id: PydanticObjectId,
    current_user: User = Depends(get_current_user)
) -> Any:
    """
    Delete user - Admin only
    """
    if current_user.role != UserRole.ADMIN:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="No tienes permisos para eliminar usuarios"
        )
    
    user = await User.get(user_id)
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Usuario no encontrado"
        )
    
    # Don't allow deleting yourself
    if user.id == current_user.id:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="No puedes eliminar tu propia cuenta"
        )
    
    await user.delete()
    return {"message": "Usuario eliminado exitosamente"}
