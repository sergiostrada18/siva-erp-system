# -*- coding: utf-8 -*-
"""
Script para generar datos de prueba para el módulo de IT
"""
import asyncio
import sys
from pathlib import Path
sys.path.append(str(Path(__file__).parent))

from app.models.it_asset import ITAsset, AssetStatus, AssetType
from app.models.it_consumable import ITConsumable, ConsumableCategory, ConsumableStatus
from app.models.employee import Employee
from beanie import init_beanie
from motor.motor_asyncio import AsyncIOMotorClient
from datetime import datetime, timedelta
import random

ASSET_TYPES = [
    AssetType.COMPUTER, AssetType.LAPTOP, AssetType.MONITOR, AssetType.PRINTER, 
    AssetType.IP_PHONE, AssetType.ROUTER, AssetType.SWITCH, AssetType.CAMERA
]

BRANDS = [
    "Dell", "HP", "Lenovo", "Apple", "Samsung", "Canon", 
    "Cisco", "Microsoft", "Logitech", "Epson"
]

CONSUMABLE_CATEGORIES = [
    ConsumableCategory.TONER, ConsumableCategory.INK, ConsumableCategory.PAPER, 
    ConsumableCategory.CABLE, ConsumableCategory.CONNECTOR, ConsumableCategory.CLEANING,
    ConsumableCategory.BATTERY, ConsumableCategory.STORAGE_MEDIA, ConsumableCategory.NETWORK
]

async def create_it_test_data():
    """Crear datos de prueba para IT"""
    try:
        print("============================================================")
        print("GENERANDO DATOS DE PRUEBA PARA EL MODULO DE IT")
        print("============================================================")
        
        # Inicializar base de datos
        DATABASE_URL = "mongodb://localhost:27017"
        DATABASE_NAME = "erp_db"
        client = AsyncIOMotorClient(DATABASE_URL)
        
        await init_beanie(
            database=client[DATABASE_NAME],
            document_models=[ITAsset, ITConsumable, Employee]
        )
        
        # Limpiar datos existentes
        await ITAsset.delete_all()
        await ITConsumable.delete_all()
        print("Datos existentes eliminados")
        
        # Obtener empleados existentes
        employees = await Employee.find_all().to_list()
        if not employees:
            print("Creando empleados de prueba...")
            # Crear algunos empleados de prueba
            for i in range(1, 11):
                employee = Employee(
                    employee_id=f"EMP{i:03d}",
                    first_name=f"Empleado{i}",
                    last_name=f"Apellido{i}",
                    full_name=f"Empleado{i} Apellido{i}",
                    email=f"empleado{i:03d}@empresa.com",
                    phone=f"555-{i:04d}",
                    department=["IT", "HR", "Finance", "Operations"][i % 4],
                    position=["Analyst", "Manager", "Specialist"][i % 3],
                    hire_date=datetime.now() - timedelta(days=i*30),
                    salary=30000 + (i * 2000),
                    status="active"
                )
                await employee.insert()
            
            employees = await Employee.find_all().to_list()
            print(f"Empleados creados: {len(employees)}")
        
        # Crear activos IT
        print("Creando activos IT...")
        assets_created = 0
        
        for i in range(1, 31):  # 30 activos
            asset_type = random.choice(ASSET_TYPES)
            brand = random.choice(BRANDS)
            employee = random.choice(employees) if employees else None
            
            asset = ITAsset(
                asset_code=f"IT{i:03d}",
                name=f"{brand} {asset_type.value.replace('_', ' ').title()} {i}",
                asset_type=asset_type,
                manufacturer=brand,
                model=f"Model-{i}",
                serial_number=f"SN{i:010d}",
                purchase_date=datetime.now() - timedelta(days=random.randint(30, 365)),
                purchase_price=500 + (i * 50),
                warranty_expiry=datetime.now() + timedelta(days=random.randint(180, 730)),
                status=random.choice([AssetStatus.ACTIVE, AssetStatus.INACTIVE, AssetStatus.MAINTENANCE]),
                location="Oficina Principal",
                assigned_to=employee.employee_id if employee else None,
                created_by="admin",
                notes=f"Activo IT {i} - Notas de prueba"
            )
            
            await asset.insert()
            assets_created += 1
            
            if assets_created % 10 == 0:
                print(f"Activos IT creados: {assets_created}")
        
        # Crear consumibles IT
        print("Creando consumibles IT...")
        consumables_created = 0
        
        for i in range(1, 21):  # 20 consumibles
            category = random.choice(CONSUMABLE_CATEGORIES)
            
            consumible = ITConsumable(
                item_code=f"CON{i:03d}",
                name=f"Consumible {category.value.replace('_', ' ').title()} {i}",
                category=category,
                description=f"Descripcion del consumible {i}",
                current_stock=random.randint(10, 100),
                minimum_stock=random.randint(5, 15),
                maximum_stock=random.randint(50, 200),
                unit_cost=random.uniform(10.0, 500.0),
                manufacturer="Proveedor IT " + str((i % 5) + 1),
                storage_location="Almacen IT",
                status=ConsumableStatus.IN_STOCK,
                created_by="admin"
            )
            
            await consumible.insert()
            consumables_created += 1
            
            if consumables_created % 10 == 0:
                print(f"Consumibles IT creados: {consumables_created}")
        
        # Mostrar resumen
        total_assets = await ITAsset.count()
        total_consumables = await ITConsumable.count()
        
        print("============================================================")
        print("RESUMEN DE DATOS CREADOS:")
        print(f"Activos IT: {total_assets}")
        print(f"Consumibles IT: {total_consumables}")
        print("============================================================")
        print("Datos de prueba para IT creados exitosamente!")
        
    except Exception as e:
        print(f"Error: {e}")
        import traceback
        traceback.print_exc()

async def main():
    """Función principal"""
    await create_it_test_data()

if __name__ == "__main__":
    asyncio.run(main())
