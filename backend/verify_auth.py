"""
Script para verificar autenticación
"""
import asyncio
from motor.motor_asyncio import AsyncIOMotorClient
from beanie import init_beanie
from app.core.config import settings
from app.models.user import User
from app.core.security import verify_password, get_password_hash

async def verify_auth():
    """Verificar autenticación"""
    try:
        print("🔍 Verificando autenticación...")
        print(f"📡 URL: {settings.MONGODB_URL}")
        print(f"🏛️ Base de datos: {settings.DATABASE_NAME}")
        
        # Conectar a MongoDB
        client = AsyncIOMotorClient(settings.MONGODB_URL)
        database = client[settings.DATABASE_NAME]
        
        # Inicializar Beanie
        await init_beanie(database=database, document_models=[User])
        
        # Buscar usuario
        user = await User.find_one(User.email == "admin@erp.com")
        if not user:
            print("❌ Usuario no encontrado")
            return
        
        print(f"✅ Usuario encontrado: {user.email}")
        print(f"   - Nombre: {user.full_name}")
        print(f"   - Activo: {user.is_active}")
        print(f"   - Rol: {user.role}")
        
        # Verificar contraseña
        password_correct = verify_password("admin123", user.hashed_password)
        print(f"   - Contraseña correcta: {password_correct}")
        
        # Mostrar hash de contraseña
        print(f"   - Hash actual: {user.hashed_password[:20]}...")
        
        # Crear nuevo hash para comparar
        new_hash = get_password_hash("admin123")
        print(f"   - Hash nuevo: {new_hash[:20]}...")
        
        if not password_correct:
            print("⚠️ Actualizando contraseña...")
            user.hashed_password = new_hash
            await user.save()
            print("✅ Contraseña actualizada")
        
    except Exception as e:
        print(f"❌ Error: {e}")
        import traceback
        traceback.print_exc()
    
    finally:
        # Cerrar conexión
        if 'client' in locals():
            client.close()

if __name__ == "__main__":
    asyncio.run(verify_auth())
