# -*- coding: utf-8 -*-
"""
Script para generar activos generales de prueba
"""
import asyncio
import sys
from pathlib import Path
sys.path.append(str(Path(__file__).parent))

from app.models.asset import Asset, AssetStatus, AssetType
from app.models.employee import Employee
from beanie import init_beanie
from motor.motor_asyncio import AsyncIOMotorClient
from datetime import datetime, timedelta
import random

async def create_assets():
    """Crear activos generales de prueba"""
    try:
        print("============================================================")
        print("GENERANDO ACTIVOS GENERALES DE PRUEBA")
        print("============================================================")
        
        # Inicializar base de datos
        DATABASE_URL = "mongodb://localhost:27017"
        DATABASE_NAME = "erp_db"
        client = AsyncIOMotorClient(DATABASE_URL)
        
        await init_beanie(
            database=client[DATABASE_NAME],
            document_models=[Asset, Employee]
        )
        
        # Obtener empleados
        employees = await Employee.find_all().to_list()
        print(f"Empleados disponibles: {len(employees)}")
        
        # Crear activos si no existen
        existing_count = await Asset.count()
        print(f"Activos existentes: {existing_count}")
        
        if existing_count < 20:
            asset_types = [AssetType.EQUIPMENT, AssetType.TOOL, AssetType.FURNITURE, AssetType.COMPUTER]
            brands = ["HP", "Dell", "Lenovo", "Samsung", "Ford", "Toyota"]
            
            for i in range(existing_count + 1, 31):  # Crear hasta 30 activos
                employee = random.choice(employees) if employees and random.random() > 0.3 else None
                
                asset = Asset(
                    asset_code=f"AST{i:03d}",
                    name=f"Activo {random.choice(['Mobiliario', 'Equipo', 'Herramienta']) } {i}",
                    description=f"Descripción del activo {i}",
                    asset_type=random.choice(asset_types),
                    brand=random.choice(brands),
                    model=f"Modelo-{i}",
                    serial_number=f"SN{i:010d}",
                    status=random.choice([AssetStatus.AVAILABLE, AssetStatus.IN_USE, AssetStatus.MAINTENANCE]),
                    location="Oficina Principal",
                    purchase_date=datetime.now() - timedelta(days=random.randint(30, 365)),
                    purchase_price=1000 + (i * 100),
                    assigned_to=str(employee.id) if employee else None
                )
                await asset.insert()
                print(f"Activo creado: {asset.asset_code} - {asset.name}")
        
        total_assets = await Asset.count()
        print(f"Total de activos en la base de datos: {total_assets}")
        
    except Exception as e:
        print(f"Error: {e}")
        import traceback
        traceback.print_exc()

if __name__ == "__main__":
    asyncio.run(create_assets())
