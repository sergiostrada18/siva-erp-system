"""
Script para crear usuario admin en la base de datos correcta
"""
import asyncio
from motor.motor_asyncio import AsyncIOMotorClient
from beanie import init_beanie
from app.core.config import settings
from app.models.user import User
from app.core.security import get_password_hash

async def create_admin_user():
    """Crear usuario admin"""
    try:
        print("🔍 Conectando a MongoDB...")
        print(f"📡 URL: {settings.MONGODB_URL}")
        print(f"🏛️ Base de datos: {settings.DATABASE_NAME}")
        
        # Conectar a MongoDB
        client = AsyncIOMotorClient(settings.MONGODB_URL)
        database = client[settings.DATABASE_NAME]
        
        # Inicializar Beanie
        await init_beanie(database=database, document_models=[User])
        
        # Verificar si el usuario ya existe
        existing_user = await User.find_one(User.email == "admin@erp.com")
        if existing_user:
            print("✅ El usuario admin ya existe")
            print(f"   - Email: {existing_user.email}")
            print(f"   - Nombre: {existing_user.full_name}")
            print(f"   - Activo: {existing_user.is_active}")
            return
        
        # Crear usuario admin
        print("👤 Creando usuario admin...")
        admin_user = User(
            email="admin@erp.com",
            full_name="Administrador",
            hashed_password=get_password_hash("admin123"),
            is_active=True,
            is_superuser=True,
            department="Administración",
            position="Administrador del Sistema"
        )
        
        await admin_user.create()
        print("✅ Usuario admin creado exitosamente")
        print(f"   - Email: {admin_user.email}")
        print(f"   - Nombre: {admin_user.full_name}")
        
    except Exception as e:
        print(f"❌ Error al crear usuario admin: {e}")
        import traceback
        traceback.print_exc()
    
    finally:
        # Cerrar conexión
        if 'client' in locals():
            client.close()

if __name__ == "__main__":
    asyncio.run(create_admin_user())
