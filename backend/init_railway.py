#!/usr/bin/env python3
"""
Script de inicialización para Railway deployment
"""

import asyncio
import os
from app.db.database import init_database
from app.models.user import User, UserRole
from app.core.security import get_password_hash

async def init_railway_db():
    """Inicializar base de datos en Railway"""
    print("🚀 Inicializando base de datos en Railway...")
    
    try:
        # Inicializar conexión a MongoDB Atlas
        await init_database()
        print("✅ Conexión a MongoDB Atlas establecida")
        
        # Verificar si existe usuario admin
        admin_user = await User.find_one({"email": "admin@erp.com"})
        
        if not admin_user:
            # Crear usuario admin por defecto
            admin_user = User(
                email="admin@erp.com",
                full_name="Administrador SIVA ERP",
                hashed_password=get_password_hash("admin123"),
                is_active=True,
                role=UserRole.ADMIN
            )
            await admin_user.save()
            print("✅ Usuario admin creado en producción")
        else:
            print("ℹ️ Usuario admin ya existe")
            
        print("🎉 Base de datos inicializada correctamente")
        
    except Exception as e:
        print(f"❌ Error inicializando base de datos: {e}")
        raise e

if __name__ == "__main__":
    asyncio.run(init_railway_db())
