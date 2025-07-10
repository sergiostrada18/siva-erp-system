#!/usr/bin/env python3
"""
Script para limpiar y crear datos de prueba de resguardos (custody) con información completa
"""

import asyncio
from datetime import datetime, timedelta
from beanie import init_beanie
import motor.motor_asyncio
from app.models.asset_custody import AssetCustody
from app.models.employee import Employee
from app.models.asset import Asset
from app.models.user import User
from app.core.config import settings

async def clean_and_create_custody_data():
    """Limpiar y crear datos de prueba de resguardos con información completa"""
    
    # Conectar a la base de datos
    client = motor.motor_asyncio.AsyncIOMotorClient(settings.MONGODB_URL)
    await init_beanie(database=client[settings.DATABASE_NAME], document_models=[AssetCustody, Employee, Asset, User])
    
    print("🧹 Limpiando resguardos existentes...")
    await AssetCustody.delete_all()
    
    print("📋 Obteniendo empleados, activos y usuarios...")
    employees = await Employee.find_all().to_list()
    assets = await Asset.find_all().to_list()
    users = await User.find_all().to_list()
    
    if not employees:
        print("❌ No hay empleados en la base de datos. Ejecuta create_test_data.py primero.")
        return
    
    if not assets:
        print("❌ No hay activos en la base de datos. Ejecuta create_additional_assets.py primero.")
        return
    
    if not users:
        print("❌ No hay usuarios en la base de datos. Ejecuta create_test_data.py primero.")
        return
    
    admin_user = users[0]  # Usar el primer usuario como admin
    print(f"👤 Usuario admin: {admin_user.email}")
    
    # Crear resguardos de prueba con información completa
    custody_data = [
        {
            "employee": employees[0],  # Juan Pérez
            "assets": [assets[0], assets[1]],  # Primeros 2 activos
            "custody_type": "asignacion",
            "notes": "Asignación inicial de equipos de trabajo",
            "assignment_condition": "Nuevo",
        },
        {
            "employee": employees[1],  # María González López
            "assets": [assets[2]],  # Un activo
            "custody_type": "asignacion_permanente", 
            "notes": "Equipo asignado permanentemente para RRHH",
            "assignment_condition": "Excelente",
        },
        {
            "employee": employees[2],  # Carlos Rodríguez Martín
            "assets": [assets[3], assets[4]],  # Herramientas de mantenimiento
            "custody_type": "asignacion",
            "notes": "Herramientas de trabajo para mantenimiento",
            "assignment_condition": "Buena",
        },
        {
            "employee": employees[3],  # Ana Fernández Silva
            "assets": [assets[5]] if len(assets) > 5 else [assets[0]],
            "custody_type": "prestamo_temporal",
            "notes": "Equipo temporal para proyecto especial",
            "assignment_condition": "Buena",
            "expected_return_date": datetime.now() + timedelta(days=30),
        },
        {
            "employee": employees[4] if len(employees) > 4 else employees[0],  # Luis Martínez Díaz
            "assets": [assets[6], assets[7]] if len(assets) > 7 else [assets[1], assets[2]],
            "custody_type": "asignacion",
            "notes": "Equipos para supervisión de almacén",
            "assignment_condition": "Excelente",
        },
    ]
    
    print("🎯 Creando resguardos con información completa...")
    
    created_count = 0
    for i, data in enumerate(custody_data):
        try:
            # Generar custody_id único
            custody_id = f"RSG{str(created_count + 1).zfill(6)}"
            
            # Crear el resguardo con toda la información
            custody = AssetCustody(
                custody_id=custody_id,
                employee_id=data["employee"].employee_id,
                employee_name=data["employee"].full_name,
                employee_department=data["employee"].department,
                employee_position=data["employee"].position,
                asset_codes=[asset.asset_code for asset in data["assets"]],
                assets=[
                    {
                        "asset_code": asset.asset_code,
                        "name": asset.name,
                        "asset_type": asset.asset_type,
                        "description": asset.description,
                        "brand": asset.brand,
                        "model": asset.model,
                        "serial_number": asset.serial_number,
                    } for asset in data["assets"]
                ],
                custody_type=data["custody_type"],
                assignment_date=datetime.now() - timedelta(days=i * 5),  # Fechas escalonadas
                expected_return_date=data.get("expected_return_date"),
                assignment_condition=data["assignment_condition"],
                assignment_notes=data["notes"],
                assigned_by=str(admin_user.id),
                status="activo",
            )
            
            await custody.save()
            created_count += 1
            
            print(f"✅ Resguardo {custody_id} creado para {data['employee'].full_name}")
            print(f"   - Activos: {[asset.name for asset in data['assets']]}")
            print(f"   - Tipo: {data['custody_type']}")
            
        except Exception as e:
            print(f"❌ Error creando resguardo {i+1}: {e}")
    
    print(f"\n🎉 Se crearon {created_count} resguardos de prueba con información completa!")
    
    # Mostrar resumen
    print("\n📊 Resumen de resguardos creados:")
    custodies = await AssetCustody.find_all().to_list()
    for custody in custodies:
        print(f"- {custody.custody_id}: {custody.employee_id} ({len(custody.asset_codes)} activos)")

if __name__ == "__main__":
    asyncio.run(clean_and_create_custody_data())
