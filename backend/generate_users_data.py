"""
Script para generar datos de prueba para el modelo User
"""
import asyncio
import sys
from pathlib import Path
sys.path.append(str(Path(__file__).parent))

from app.models.user import User, UserRole
from app.core.security import get_password_hash
from app.core.database import init_db
from datetime import datetime, timedelta
import random
from faker import Faker

fake = Faker(['es_ES'])

async def create_users_data():
    """Crear usuarios de prueba"""
    try:
        print("🔄 Iniciando creación de usuarios de prueba...")
        
        # Crear usuario admin por defecto
        admin_user = User(
            email="admin@erp.com",
            hashed_password=get_password_hash("admin123"),
            full_name="Administrador Sistema",
            role=UserRole.ADMIN,
            is_active=True,
            created_at=datetime.utcnow()
        )
        
        # Verificar si ya existe
        existing_admin = await User.find_one(User.email == "admin@erp.com")
        if not existing_admin:
            await admin_user.insert()
            print("✅ Usuario admin creado")
        else:
            print("ℹ️  Usuario admin ya existe")
        
        # Crear usuarios de prueba
        test_users = [
            {
                "email": "manager@erp.com",
                "password": "manager123",
                "full_name": "Gerente General",
                "role": UserRole.MANAGER
            },
            {
                "email": "employee1@erp.com",
                "password": "employee123",
                "full_name": "Juan Pérez García",
                "role": UserRole.EMPLOYEE
            },
            {
                "email": "employee2@erp.com",
                "password": "employee123",
                "full_name": "María López Rodríguez",
                "role": UserRole.EMPLOYEE
            },
            {
                "email": "viewer@erp.com",
                "password": "viewer123",
                "full_name": "Consultor Externo",
                "role": UserRole.VIEWER
            }
        ]
        
        created_count = 0
        for user_data in test_users:
            existing = await User.find_one(User.email == user_data["email"])
            if not existing:
                user = User(
                    email=user_data["email"],
                    hashed_password=get_password_hash(user_data["password"]),
                    full_name=user_data["full_name"],
                    role=user_data["role"],
                    is_active=True,
                    created_at=datetime.utcnow() - timedelta(days=random.randint(1, 30))
                )
                await user.insert()
                created_count += 1
                print(f"✅ Usuario {user_data['email']} creado")
            else:
                print(f"ℹ️  Usuario {user_data['email']} ya existe")
        
        # Crear usuarios adicionales aleatorios
        for i in range(10):
            email = fake.email()
            existing = await User.find_one(User.email == email)
            if not existing:
                user = User(
                    email=email,
                    hashed_password=get_password_hash("password123"),
                    full_name=fake.name(),
                    role=random.choice(list(UserRole)),
                    is_active=random.choice([True, True, True, False]),  # 75% activos
                    created_at=datetime.utcnow() - timedelta(days=random.randint(1, 90)),
                    last_login=datetime.utcnow() - timedelta(days=random.randint(0, 30)) if random.choice([True, False]) else None
                )
                await user.insert()
                created_count += 1
        
        print(f"✅ {created_count} usuarios nuevos creados")
        print("✅ Datos de usuarios generados exitosamente")
        
    except Exception as e:
        print(f"❌ Error creando usuarios: {e}")
        import traceback
        traceback.print_exc()

async def main():
    """Función principal"""
    await init_db()
    await create_users_data()

if __name__ == "__main__":
    asyncio.run(main())
