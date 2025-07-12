#!/usr/bin/env python3
"""
Script para generar un token de acceso válido para pruebas
"""

import asyncio
import sys
from pathlib import Path

# Agregar el directorio raíz al path
sys.path.insert(0, str(Path(__file__).parent))

from app.core.security import create_access_token
from app.database.mongodb import init_db
from app.models.user import User

async def get_test_token():
    """Obtener token de acceso para usuario de prueba"""
    
    # Inicializar base de datos
    await init_db()
    
    # Buscar usuario admin
    admin_user = await User.find_one({"email": "admin@example.com"})
    if not admin_user:
        print("❌ No se encontró usuario admin")
        return None
    
    # Crear token
    token = create_access_token(data={"sub": str(admin_user.id)})
    print(f"✅ Token generado:")
    print(f"Bearer {token}")
    return token

if __name__ == "__main__":
    print("🔑 Generando token de acceso...")
    asyncio.run(get_test_token())
