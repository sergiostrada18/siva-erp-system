#!/usr/bin/env python3
"""
Script básico de inicialización de base de datos SIVA ERP
"""

import asyncio
import sys
from datetime import datetime, timedelta
from pathlib import Path
import random

# Agregar el directorio raíz al path
sys.path.insert(0, str(Path(__file__).parent))

from app.db.database import init_database
from app.models.user import User, UserRole
from app.models.employee import Employee, EmployeeStatus, PaymentMethod
from app.models.asset import Asset, AssetType, AssetStatus
from app.models.logistics_asset import (
    LogisticsAsset, LogisticsAssetType, LogisticsAssetStatus,
    MaintenanceRecord, MaintenanceType, MaintenanceStatus,
    FuelRecord, FuelType, InsurancePolicy
)
from app.core.security import get_password_hash

async def create_test_data():
    """Crear datos de prueba básicos"""
    print("🚀 Inicializando base de datos...")
    
    # Inicializar conexión
    await init_database()
    print("✅ Conexión establecida")
    
    # Limpiar datos existentes
    await User.delete_all()
    await Employee.delete_all()
    await LogisticsAsset.delete_all()
    await MaintenanceRecord.delete_all()
    await FuelRecord.delete_all()
    await InsurancePolicy.delete_all()
    print("🧹 Datos existentes eliminados")
    
    # Crear usuarios
    print("👤 Creando usuarios...")
    users = []
    
    admin_user = User(
        email="admin@erp.com",
        hashed_password=get_password_hash("admin123"),
        full_name="Administrador Sistema",
        role=UserRole.ADMIN,
        is_active=True
    )
    await admin_user.save()
    users.append(admin_user)
    
    manager_user = User(
        email="manager@erp.com",
        hashed_password=get_password_hash("manager123"),
        full_name="Gerente General",
        role=UserRole.MANAGER,
        is_active=True
    )
    await manager_user.save()
    users.append(manager_user)
    
    employee_user = User(
        email="employee@erp.com",
        hashed_password=get_password_hash("employee123"),
        full_name="Empleado General",
        role=UserRole.EMPLOYEE,
        is_active=True
    )
    await employee_user.save()
    users.append(employee_user)
    
    print(f"   ✅ {len(users)} usuarios creados")
    
    # Crear empleados
    print("👥 Creando empleados...")
    employees = []
    
    emp1 = Employee(
        employee_id="EMP-001",
        full_name="Juan Carlos Pérez González",
        email="juan.perez@siva.com",
        phone="55-1234-5678",
        department="Operaciones",
        position="Operador Senior",
        hire_date=datetime.now() - timedelta(days=365),
        salary=25000.0,
        payment_method=PaymentMethod.BANK_TRANSFER,
        status=EmployeeStatus.ACTIVE
    )
    await emp1.save()
    employees.append(emp1)
    
    emp2 = Employee(
        employee_id="EMP-002",
        full_name="María Elena García López",
        email="maria.garcia@siva.com",
        phone="55-2345-6789",
        department="Mantenimiento",
        position="Técnica Especialista",
        hire_date=datetime.now() - timedelta(days=200),
        salary=28000.0,
        payment_method=PaymentMethod.BANK_TRANSFER,
        status=EmployeeStatus.ACTIVE
    )
    await emp2.save()
    employees.append(emp2)
    
    print(f"   ✅ {len(employees)} empleados creados")
    
    # Crear activos de logística
    print("🚛 Creando activos de logística...")
    logistics_assets = []
    
    # Vehículo 1
    asset1 = LogisticsAsset(
        asset_code="VH-001",
        name="Camioneta Ford F-150",
        description="Camioneta pickup para transporte",
        asset_type=LogisticsAssetType.VEHICLE,
        manufacturer="Ford",
        model="F-150",
        year=2022,
        purchase_price=450000.0,
        status=LogisticsAssetStatus.ACTIVE,
        location="Patio Principal",
        vehicle_info={"license_plate": "ABC-123-D", "fuel_type": "gasoline"}
    )
    await asset1.save()
    logistics_assets.append(asset1)
    
    # Vehículo 2
    asset2 = LogisticsAsset(
        asset_code="VH-002",
        name="Camión Volvo FH16",
        description="Camión de carga pesada",
        asset_type=LogisticsAssetType.VEHICLE,
        manufacturer="Volvo",
        model="FH16",
        year=2021,
        purchase_price=1200000.0,
        status=LogisticsAssetStatus.ACTIVE,
        location="Patio Principal",
        vehicle_info={"license_plate": "DEF-456-E", "fuel_type": "diesel"}
    )
    await asset2.save()
    logistics_assets.append(asset2)
    
    # Embarcación
    asset3 = LogisticsAsset(
        asset_code="EB-001",
        name="Lancha Patrulla",
        description="Embarcación para patrullaje",
        asset_type=LogisticsAssetType.VESSEL,
        manufacturer="Yamaha",
        model="Patrol 250",
        year=2023,
        purchase_price=250000.0,
        status=LogisticsAssetStatus.ACTIVE,
        location="Muelle",
        vessel_info={"type": "patrol_boat", "capacity": "8 personas"}
    )
    await asset3.save()
    logistics_assets.append(asset3)
    
    # Aire acondicionado
    asset4 = LogisticsAsset(
        asset_code="AC-001",
        name="Aire Acondicionado Central",
        description="Sistema de climatización",
        asset_type=LogisticsAssetType.AIR_CONDITIONER,
        brand="Carrier",
        model="Central 5000",
        year=2022,
        acquisition_cost=85000.0,
        current_value=70000.0,
        status=LogisticsAssetStatus.ACTIVE,
        location="Edificio Principal"
    )
    await asset4.save()
    logistics_assets.append(asset4)
    
    # Soldadora
    asset5 = LogisticsAsset(
        asset_code="WM-001",
        name="Soldadora Miller",
        description="Soldadora electrodo y TIG",
        asset_type=LogisticsAssetType.WELDING_MACHINE,
        brand="Miller",
        model="Maxstar 210",
        year=2023,
        acquisition_cost=35000.0,
        current_value=32000.0,
        status=LogisticsAssetStatus.ACTIVE,
        location="Taller"
    )
    await asset5.save()
    logistics_assets.append(asset5)
    
    print(f"   ✅ {len(logistics_assets)} activos de logística creados")
    
    # Crear mantenimientos
    print("🔧 Creando mantenimientos...")
    maintenance_records = []
    
    for i, asset in enumerate(logistics_assets):
        # Mantenimiento completado
        maint1 = MaintenanceRecord(
            maintenance_id=f"MAINT-{asset.asset_code}-001",
            asset_id=str(asset.id),
            asset_code=asset.asset_code,
            maintenance_type=MaintenanceType.PREVENTIVE,
            description=f"Mantenimiento preventivo {asset.name}",
            scheduled_date=datetime.now() - timedelta(days=30),
            completed_date=datetime.now() - timedelta(days=28),
            technician_name="Técnico Principal",
            status=MaintenanceStatus.COMPLETED,
            estimated_cost=500.0,
            actual_cost=480.0,
            parts_used=[
                {"name": "Filtro de aceite", "quantity": 1, "cost": 80.0},
                {"name": "Aceite motor", "quantity": 4, "cost": 200.0}
            ],
            work_performed="Mantenimiento rutinario completado satisfactoriamente"
        )
        await maint1.save()
        maintenance_records.append(maint1)
        
        # Mantenimiento en progreso (solo para primeros 2)
        if i < 2:
            maint2 = MaintenanceRecord(
                maintenance_id=f"MAINT-{asset.asset_code}-002",
                asset_id=str(asset.id),
                asset_code=asset.asset_code,
                maintenance_type=MaintenanceType.CORRECTIVE,
                description=f"Reparación {asset.name}",
                scheduled_date=datetime.now() - timedelta(days=3),
                technician_name="Técnico Especialista",
                status=MaintenanceStatus.IN_PROGRESS,
                estimated_cost=800.0,
                work_performed="Reparación en curso"
            )
            await maint2.save()
            maintenance_records.append(maint2)
    
    print(f"   ✅ {len(maintenance_records)} mantenimientos creados")
    
    # Crear registros de combustible (solo vehículos)
    print("⛽ Creando registros de combustible...")
    fuel_records = []
    
    vehicles = [a for a in logistics_assets if a.asset_type == LogisticsAssetType.VEHICLE]
    
    for i, vehicle in enumerate(vehicles):
        for j in range(3):  # 3 registros por vehículo
            fuel = FuelRecord(
                fuel_id=f"FUEL-{vehicle.asset_code}-{j+1:03d}",
                asset_id=str(vehicle.id),
                asset_code=vehicle.asset_code,
                driver_id=str(employees[i % len(employees)].id),
                driver_name=employees[i % len(employees)].full_name,
                fuel_date=datetime.now() - timedelta(days=j*7),
                quantity=round(random.uniform(40.0, 80.0), 2),
                fuel_type=FuelType.DIESEL if "Camión" in vehicle.name else FuelType.GASOLINE,
                cost_per_unit=22.50,
                total_cost=round(22.50 * round(random.uniform(40.0, 80.0), 2), 2),
                mileage=15000 + (j * 200),
                gas_station="PEMEX Central",
                receipt_id=f"REC-{vehicle.asset_code}-{j+1:03d}",
                notes=f"Carga {vehicle.name}"
            )
            await fuel.save()
            fuel_records.append(fuel)
    
    print(f"   ✅ {len(fuel_records)} registros de combustible creados")
    
    # Crear pólizas de seguro
    print("🛡️ Creando pólizas de seguro...")
    insurance_policies = []
    
    companies = ["Qualitas Seguros", "GNP Seguros", "HDI Seguros"]
    
    for i, asset in enumerate(logistics_assets):
        company = companies[i % len(companies)]
        
        policy = InsurancePolicy(
            policy_number=f"POL-{asset.asset_code}-{1000 + i}",
            policy_name=f"Seguro {asset.name}",
            insurance_company=company,
            insurance_type=asset.asset_type.value,
            status="activa",
            asset_id=str(asset.id),
            asset_code=asset.asset_code,
            asset_name=asset.name,
            start_date=datetime.now() - timedelta(days=100),
            end_date=datetime.now() + timedelta(days=265),
            premium_amount=round(asset.purchase_price * 0.03, 2),
            coverage_amount=round(asset.purchase_price * 1.1, 2),
            deductible=round(asset.purchase_price * 0.1, 2),
            coverages=["Responsabilidad civil", "Daños materiales", "Robo"],
            agent_name="Agente Seguros",
            agent_phone="55-1111-2222",
            agent_email="agente@seguros.com",
            notes=f"Póliza para {asset.name}"
        )
        await policy.save()
        insurance_policies.append(policy)
    
    print(f"   ✅ {len(insurance_policies)} pólizas creadas")
    
    # Resumen
    print("\n📊 Resumen de datos creados:")
    print(f"   👤 Usuarios: {len(users)}")
    print(f"   👥 Empleados: {len(employees)}")
    print(f"   🚛 Activos Logística: {len(logistics_assets)}")
    print(f"   🔧 Mantenimientos: {len(maintenance_records)}")
    print(f"   ⛽ Combustible: {len(fuel_records)}")
    print(f"   🛡️ Seguros: {len(insurance_policies)}")
    print("\n🎉 Base de datos inicializada correctamente!")

async def main():
    await create_test_data()

if __name__ == "__main__":
    print("🚀 SIVA ERP - Inicializador Base de Datos")
    print("=" * 50)
    asyncio.run(main())
    print("=" * 50)
