#!/usr/bin/env python3
"""
Script de inicialización para producción
Crea usuario admin y datos básicos si no existen
"""

import asyncio
import os
import sys
from pathlib import Path

# Agregar el directorio raíz al path
sys.path.insert(0, str(Path(__file__).parent))

from app.db.database import init_database
from app.models.user import User, UserRole
from app.core.security import get_password_hash

async def init_production_data():
    """Inicializar datos básicos para producción"""
    print("🚀 Inicializando SIVA ERP para Producción")
    print("=" * 50)
    
    try:
        # Inicializar base de datos
        await init_database()
        print("✅ Base de datos inicializada")
        
        # Crear usuario admin si no existe
        admin_email = os.getenv("ADMIN_EMAIL", "admin@sivaerp.com")
        admin_password = os.getenv("ADMIN_PASSWORD", "SivaERP2024!")
        
        admin_user = await User.find_one({"email": admin_email})
        
        if not admin_user:
            admin_user = User(
                email=admin_email,
                full_name="Administrador SIVA ERP",
                hashed_password=get_password_hash(admin_password),
                is_active=True,
                role=UserRole.ADMIN
            )
            await admin_user.save()
            print(f"✅ Usuario admin creado: {admin_email}")
            print(f"🔑 Contraseña: {admin_password}")
        else:
            print(f"ℹ️ Usuario admin ya existe: {admin_email}")
        
        print("=" * 50)
        print("✅ Inicialización completada exitosamente")
        
    except Exception as e:
        print(f"❌ Error durante la inicialización: {e}")
        import traceback
        traceback.print_exc()
        sys.exit(1)

if __name__ == "__main__":
    asyncio.run(init_production_data())
