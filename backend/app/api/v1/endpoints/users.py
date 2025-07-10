from fastapi import APIRouter, Depends, HTTPException, status
from typing import Any, List
from beanie import PydanticObjectId

from app.models.user import User
from app.core.security import get_current_user
from app.schemas.user import UserCreate, UserUpdate, UserInDB

router = APIRouter()

@router.get("/", response_model=List[UserInDB])
async def get_users(
    skip: int = 0,
    limit: int = 100,
    current_user: User = Depends(get_current_user)
) -> Any:
    """
    Retrieve users
    """
    users = await User.find().skip(skip).limit(limit).to_list()
    return users

@router.get("/{user_id}", response_model=UserInDB)
async def get_user(
    user_id: PydanticObjectId,
    current_user: User = Depends(get_current_user)
) -> Any:
    """
    Get user by ID
    """
    user = await User.get(user_id)
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Usuario no encontrado"
        )
    return user

@router.post("/", response_model=UserInDB)
async def create_user(
    user_data: UserCreate,
    current_user: User = Depends(get_current_user)
) -> Any:
    """
    Create new user
    """
    # Check if user already exists
    existing_user = await User.find_one(User.email == user_data.email)
    if existing_user:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="El usuario con este email ya existe"
        )
    
    # Create new user
    user = User(**user_data.dict())
    await user.insert()
    return user

@router.put("/{user_id}", response_model=UserInDB)
async def update_user(
    user_id: PydanticObjectId,
    user_data: UserUpdate,
    current_user: User = Depends(get_current_user)
) -> Any:
    """
    Update user
    """
    user = await User.get(user_id)
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Usuario no encontrado"
        )
    
    update_data = user_data.dict(exclude_unset=True)
    for field, value in update_data.items():
        setattr(user, field, value)
    
    await user.save()
    return user

@router.delete("/{user_id}")
async def delete_user(
    user_id: PydanticObjectId,
    current_user: User = Depends(get_current_user)
) -> Any:
    """
    Delete user
    """
    user = await User.get(user_id)
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Usuario no encontrado"
        )
    
    await user.delete()
    return {"message": "Usuario eliminado exitosamente"}
