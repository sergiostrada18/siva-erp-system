from fastapi import APIRouter, Depends, HTTPException, status, Request
from fastapi.security import OAuth2PasswordRequestForm
from typing import Any
from datetime import timedelta, datetime

from app.core.config import settings
from app.core.security import create_access_token, verify_password, get_password_hash, get_current_user
from app.models.user import User
from app.schemas.token import Token
from app.schemas.user import UserResponse
from app.services.audit_service import AuditService

router = APIRouter()

@router.post("/login", response_model=Token)
async def login_for_access_token(
    form_data: OAuth2PasswordRequestForm = Depends(),
    request: Request = None
) -> Any:
    """
    OAuth2 compatible token login, get an access token for future requests
    """
    user = await User.find_one(User.email == form_data.username)
    
    # Verificar credenciales
    if not user or not verify_password(form_data.password, user.hashed_password):
        # Log failed login attempt
        if user:
            await AuditService.log_login(
                user=user,
                request=request,
                success=False,
                error_message="Contraseña incorrecta"
            )
        else:
            # Create temporary user object for logging
            temp_user = User(email=form_data.username, hashed_password="", full_name="Unknown")
            await AuditService.log_login(
                user=temp_user,
                request=request,
                success=False,
                error_message="Usuario no encontrado"
            )
        
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Email o contraseña incorrectos",
            headers={"WWW-Authenticate": "Bearer"},
        )
    elif not user.is_active:
        # Log inactive user attempt
        await AuditService.log_login(
            user=user,
            request=request,
            success=False,
            error_message="Usuario inactivo"
        )
        
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST, 
            detail="Usuario inactivo"
        )
    
    # Generate token
    access_token_expires = timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
    access_token = create_access_token(
        data={"sub": user.email}, expires_delta=access_token_expires
    )
    
    # Update last login
    user.last_login = datetime.utcnow()
    await user.save()
    
    # Log successful login
    await AuditService.log_login(
        user=user,
        request=request,
        success=True
    )
    
    return {
        "access_token": access_token,
        "token_type": "bearer",
    }

@router.post("/register", response_model=dict)
async def register_user(
    email: str,
    password: str,
    full_name: str
) -> Any:
    """
    Registrar nuevo usuario
    """
    # Check if user exists
    existing_user = await User.find_one(User.email == email)
    if existing_user:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="El email ya está registrado"
        )
    
    # Create new user
    user = User(
        email=email,
        hashed_password=get_password_hash(password),
        full_name=full_name
    )
    await user.save()
    
    return {"message": "Usuario creado exitosamente"}

@router.get("/me", response_model=UserResponse)
async def read_users_me(current_user: User = Depends(get_current_user)):
    """
    Get current user profile
    """
    return UserResponse(
        id=str(current_user.id),
        email=current_user.email,
        full_name=current_user.full_name,
        is_active=current_user.is_active,
        role=current_user.role,
        status=current_user.status,
        department=current_user.department,
        phone_number=current_user.phone_number,
        must_change_password=current_user.must_change_password,
        permissions=current_user.permissions or [],
        created_at=current_user.created_at.isoformat(),
        updated_at=current_user.updated_at.isoformat() if current_user.updated_at else current_user.created_at.isoformat()
    )
