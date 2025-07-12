#!/usr/bin/env python3
"""
Script de inicialización simplificado de la base de datos SIVA ERP
Crea datos de prueba básicos usando los modelos existentes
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
from app.models.employee import Employee
from app.models.asset import Asset, AssetType, AssetStatus
from app.models.logistics_asset import (
    LogisticsAsset, LogisticsAssetType, LogisticsAssetStatus,
    MaintenanceRecord, MaintenanceType, MaintenanceStatus,
    FuelRecord, FuelType, InsurancePolicy
)
from app.core.security import get_password_hash

class SimpleDBInitializer:
    def __init__(self):
        self.users = []
        self.employees = []
        self.assets = []
        self.logistics_assets = []
        self.maintenance_records = []
        self.fuel_records = []
        self.insurance_policies = []

    async def initialize_database(self):
        """Inicializar base de datos con datos básicos"""
        print("🚀 Iniciando inicialización de base de datos SIVA ERP...")
        
        # Inicializar conexión
        await init_database()
        print("✅ Conexión a MongoDB Atlas establecida")
        
        # Limpiar y crear datos
        await self.clean_collections()
        await self.create_users()
        await self.create_employees()
        await self.create_basic_assets()
        await self.create_logistics_assets()
        await self.create_maintenance_records()
        await self.create_fuel_records()
        await self.create_insurance_policies()
        
        print("🎉 Inicialización completada")
        self.print_summary()

    async def clean_collections(self):
        """Limpiar colecciones existentes"""
        print("🧹 Limpiando datos existentes...")
        
        collections = [User, Employee, Asset, LogisticsAsset, MaintenanceRecord, FuelRecord, InsurancePolicy]
        
        for collection in collections:
            try:
                await collection.delete_all()
                print(f"   ✅ {collection.__name__} limpiado")
            except Exception as e:
                print(f"   ⚠️ Error limpiando {collection.__name__}: {e}")

    async def create_users(self):
        """Crear usuarios del sistema"""
        print("👤 Creando usuarios...")
        
        users_data = [
            {
                "email": "admin@erp.com",
                "password": "admin123",
                "full_name": "Administrador Sistema",
                "role": UserRole.ADMIN,
                "is_active": True
            },
            {
                "email": "manager@erp.com", 
                "password": "manager123",
                "full_name": "Gerente General",
                "role": UserRole.MANAGER,
                "is_active": True
            },
            {
                "email": "employee@erp.com",
                "password": "employee123",
                "full_name": "Empleado General", 
                "role": UserRole.EMPLOYEE,
                "is_active": True
            }
        ]
        
        for user_data in users_data:
            user = User(
                email=user_data["email"],
                hashed_password=get_password_hash(user_data["password"]),
                full_name=user_data["full_name"],
                role=user_data["role"],
                is_active=user_data["is_active"],
                created_at=datetime.now()
            )
            await user.save()
            self.users.append(user)
        
        print(f"   ✅ {len(self.users)} usuarios creados")

    async def create_employees(self):
        """Crear empleados"""
        print("👥 Creando empleados...")
        
        employees_data = [
            {
                "employee_code": "EMP-001",
                "first_name": "Juan Carlos",
                "last_name": "Pérez González",
                "email": "juan.perez@siva.com",
                "phone": "55-1234-5678",
                "department": "Operaciones",
                "position": "Operador Senior",
                "hire_date": datetime.utcnow() - timedelta(days=365),
                "salary": 25000.0,
                "is_active": True
            },
            {
                "employee_code": "EMP-002", 
                "first_name": "María Elena",
                "last_name": "García López",
                "email": "maria.garcia@siva.com",
                "phone": "55-2345-6789",
                "department": "Administración",
                "position": "Coordinadora Administrativa",
                "hire_date": datetime.utcnow() - timedelta(days=200),
                "salary": 35000.0,
                "is_active": True
            },
            {
                "employee_code": "EMP-003",
                "first_name": "Carlos Alberto",
                "last_name": "Rodríguez Morales",
                "email": "carlos.rodriguez@siva.com", 
                "phone": "55-3456-7890",
                "department": "Mantenimiento",
                "position": "Técnico Especialista",
                "hire_date": datetime.utcnow() - timedelta(days=500),
                "salary": 28000.0,
                "is_active": True
            }
        ]
        
        for emp_data in employees_data:
            employee = Employee(
                employee_code=emp_data["employee_code"],
                first_name=emp_data["first_name"],
                last_name=emp_data["last_name"],
                email=emp_data["email"],
                phone=emp_data["phone"],
                department=emp_data["department"],
                position=emp_data["position"],
                hire_date=emp_data["hire_date"],
                salary=emp_data["salary"],
                is_active=emp_data["is_active"],
                created_at=datetime.utcnow()
            )
            await employee.save()
            self.employees.append(employee)
        
        print(f"   ✅ {len(self.employees)} empleados creados")

    async def create_basic_assets(self):
        """Crear activos básicos"""
        print("📦 Creando activos básicos...")
        
        assets_data = [
            {
                "asset_code": "AS-001",
                "name": "Computadora Dell OptiPlex",
                "description": "Computadora de escritorio para oficina",
                "asset_type": AssetType.COMPUTER,
                "brand": "Dell",
                "model": "OptiPlex 3080",
                "status": AssetStatus.AVAILABLE,
                "location": "Oficina Principal",
                "purchase_price": 15000.0,
                "purchase_date": datetime.utcnow() - timedelta(days=180)
            },
            {
                "asset_code": "AS-002",
                "name": "Taladro Industrial",
                "description": "Taladro eléctrico para trabajos pesados",
                "asset_type": AssetType.TOOL,
                "brand": "Bosch",
                "model": "GSB 21-2",
                "status": AssetStatus.AVAILABLE,
                "location": "Taller",
                "purchase_price": 2500.0,
                "purchase_date": datetime.utcnow() - timedelta(days=120)
            },
            {
                "asset_code": "AS-003",
                "name": "Escritorio Ejecutivo",
                "description": "Escritorio de madera con cajones",
                "asset_type": AssetType.FURNITURE,
                "status": AssetStatus.IN_USE,
                "location": "Oficina Gerencia",
                "purchase_price": 5000.0,
                "purchase_date": datetime.utcnow() - timedelta(days=300)
            }
        ]
        
        for asset_data in assets_data:
            asset = Asset(
                asset_code=asset_data["asset_code"],
                name=asset_data["name"],
                description=asset_data["description"],
                asset_type=asset_data["asset_type"],
                brand=asset_data.get("brand"),
                model=asset_data.get("model"),
                status=asset_data["status"],
                location=asset_data["location"],
                purchase_price=asset_data["purchase_price"],
                purchase_date=asset_data["purchase_date"],
                created_at=datetime.utcnow()
            )
            await asset.save()
            self.assets.append(asset)
        
        print(f"   ✅ {len(self.assets)} activos básicos creados")

    async def create_logistics_assets(self):
        """Crear activos de logística"""
        print("🚛 Creando activos de logística...")
        
        logistics_data = [
            {
                "asset_code": "VH-001",
                "name": "Camioneta Ford F-150",
                "description": "Camioneta pickup para transporte ligero",
                "asset_type": LogisticsAssetType.VEHICLE,
                "brand": "Ford",
                "model": "F-150",
                "year": 2022,
                "license_plate": "ABC-123-D",
                "acquisition_cost": 450000.0,
                "current_value": 380000.0,
                "status": LogisticsAssetStatus.ACTIVE,
                "location": "Patio de Vehículos"
            },
            {
                "asset_code": "VH-002", 
                "name": "Camión Volvo FH16",
                "description": "Camión de carga pesada",
                "asset_type": LogisticsAssetType.VEHICLE,
                "brand": "Volvo",
                "model": "FH16",
                "year": 2021,
                "license_plate": "DEF-456-E",
                "acquisition_cost": 1200000.0,
                "current_value": 950000.0,
                "status": LogisticsAssetStatus.ACTIVE,
                "location": "Patio de Vehículos"
            },
            {
                "asset_code": "EB-001",
                "name": "Lancha Patrulla",
                "description": "Embarcación para patrullaje marítimo",
                "asset_type": LogisticsAssetType.VESSEL,
                "brand": "Yamaha",
                "model": "Patrol 250",
                "year": 2023,
                "acquisition_cost": 250000.0,
                "current_value": 230000.0,
                "status": LogisticsAssetStatus.ACTIVE,
                "location": "Muelle Principal"
            },
            {
                "asset_code": "AC-001",
                "name": "Aire Acondicionado Central",
                "description": "Sistema de climatización central",
                "asset_type": LogisticsAssetType.AIR_CONDITIONER,
                "brand": "Carrier",
                "model": "Central 5000",
                "year": 2022,
                "acquisition_cost": 85000.0,
                "current_value": 70000.0,
                "status": LogisticsAssetStatus.ACTIVE,
                "location": "Edificio Principal"
            },
            {
                "asset_code": "WM-001",
                "name": "Soldadora Miller",
                "description": "Soldadora de electrodo y TIG",
                "asset_type": LogisticsAssetType.WELDING_MACHINE,
                "brand": "Miller",
                "model": "Maxstar 210",
                "year": 2023,
                "acquisition_cost": 35000.0,
                "current_value": 32000.0,
                "status": LogisticsAssetStatus.ACTIVE,
                "location": "Taller de Soldadura"
            }
        ]
        
        for logistics_data_item in logistics_data:
            logistics_asset = LogisticsAsset(
                asset_code=logistics_data_item["asset_code"],
                name=logistics_data_item["name"],
                description=logistics_data_item["description"],
                asset_type=logistics_data_item["asset_type"],
                brand=logistics_data_item["brand"],
                model=logistics_data_item["model"],
                year=logistics_data_item["year"],
                license_plate=logistics_data_item.get("license_plate"),
                acquisition_cost=logistics_data_item["acquisition_cost"],
                current_value=logistics_data_item["current_value"],
                status=logistics_data_item["status"],
                location=logistics_data_item["location"],
                created_at=datetime.utcnow()
            )
            await logistics_asset.save()
            self.logistics_assets.append(logistics_asset)
        
        print(f"   ✅ {len(self.logistics_assets)} activos de logística creados")

    async def create_maintenance_records(self):
        """Crear registros de mantenimiento"""
        print("🔧 Creando registros de mantenimiento...")
        
        for i, asset in enumerate(self.logistics_assets):
            # Mantenimiento preventivo completado
            maintenance1 = MaintenanceRecord(
                asset_id=str(asset.id),
                asset_code=asset.asset_code,
                maintenance_type=MaintenanceType.PREVENTIVE,
                description=f"Mantenimiento preventivo {asset.name}",
                scheduled_date=datetime.utcnow() - timedelta(days=30 + i*5),
                completed_date=datetime.utcnow() - timedelta(days=28 + i*5),
                technician_name=f"Técnico {(i % 3) + 1}",
                status=MaintenanceStatus.COMPLETED,
                estimated_cost=500.0 + (i * 100),
                actual_cost=480.0 + (i * 95),
                parts_used=["Filtro de aceite", "Aceite motor"],
                notes=f"Mantenimiento rutinario completado para {asset.name}",
                created_at=datetime.utcnow() - timedelta(days=30 + i*5)
            )
            await maintenance1.save()
            self.maintenance_records.append(maintenance1)
            
            # Mantenimiento en progreso
            if i < 3:
                maintenance2 = MaintenanceRecord(
                    asset_id=str(asset.id),
                    asset_code=asset.asset_code,
                    maintenance_type=MaintenanceType.CORRECTIVE,
                    description=f"Reparación {asset.name}",
                    scheduled_date=datetime.utcnow() - timedelta(days=5),
                    technician_name=f"Técnico Especialista {i + 1}",
                    status=MaintenanceStatus.IN_PROGRESS,
                    estimated_cost=800.0 + (i * 150),
                    notes=f"Reparación en curso",
                    created_at=datetime.utcnow() - timedelta(days=5)
                )
                await maintenance2.save()
                self.maintenance_records.append(maintenance2)
        
        print(f"   ✅ {len(self.maintenance_records)} registros de mantenimiento creados")

    async def create_fuel_records(self):
        """Crear registros de combustible"""
        print("⛽ Creando registros de combustible...")
        
        vehicle_assets = [asset for asset in self.logistics_assets if asset.asset_type == LogisticsAssetType.VEHICLE]
        
        for i, vehicle in enumerate(vehicle_assets):
            for j in range(3):  # 3 registros por vehículo
                fuel_record = FuelRecord(
                    asset_id=str(vehicle.id),
                    asset_code=vehicle.asset_code,
                    driver_id=str(self.employees[i % len(self.employees)].id) if self.employees else None,
                    driver_name=f"{self.employees[i % len(self.employees)].first_name} {self.employees[i % len(self.employees)].last_name}" if self.employees else "Conductor",
                    fuel_date=datetime.utcnow() - timedelta(days=j*7 + i),
                    quantity=round(random.uniform(30.0, 80.0), 2),
                    fuel_type=FuelType.DIESEL if "Camión" in vehicle.name else FuelType.GASOLINE,
                    cost_per_liter=round(22.50 + random.uniform(-1.0, 1.0), 2),
                    odometer_reading=15000 + (j * 500) + random.randint(-100, 100),
                    gas_station="PEMEX Estación Central",
                    receipt_number=f"REC-{vehicle.asset_code}-{j+1:03d}",
                    notes=f"Carga rutinaria {vehicle.name}",
                    created_at=datetime.utcnow() - timedelta(days=j*7 + i)
                )
                await fuel_record.save()
                self.fuel_records.append(fuel_record)
        
        print(f"   ✅ {len(self.fuel_records)} registros de combustible creados")

    async def create_insurance_policies(self):
        """Crear pólizas de seguro"""
        print("🛡️ Creando pólizas de seguro...")
        
        companies = ["Qualitas Seguros", "GNP Seguros", "HDI Seguros"]
        
        for i, asset in enumerate(self.logistics_assets):
            company = companies[i % len(companies)]
            
            policy_number = f"POL-{asset.asset_code}-{random.randint(1000, 9999)}"
            start_date = datetime.utcnow() - timedelta(days=random.randint(30, 300))
            end_date = start_date + timedelta(days=365)
            
            coverage_amount = asset.current_value * random.uniform(0.8, 1.2)
            premium_amount = coverage_amount * random.uniform(0.02, 0.05)
            deductible = coverage_amount * random.uniform(0.05, 0.15)
            
            # Coberturas básicas
            coverages = ["Responsabilidad civil", "Daños materiales", "Robo total"]
            if asset.asset_type == LogisticsAssetType.VEHICLE:
                coverages.extend(["Cristales", "Gastos médicos"])
            
            insurance_policy = InsurancePolicy(
                policy_number=policy_number,
                policy_name=f"Seguro {asset.name}",
                insurance_company=company,
                insurance_type=asset.asset_type.value,
                status="activa",
                asset_id=str(asset.id),
                asset_code=asset.asset_code,
                asset_name=asset.name,
                start_date=start_date,
                end_date=end_date,
                premium_amount=round(premium_amount, 2),
                coverage_amount=round(coverage_amount, 2),
                deductible=round(deductible, 2),
                coverages=coverages,
                agent_name=f"Agente {random.choice(['Juan', 'María', 'Carlos'])}",
                agent_phone=f"55-{random.randint(1000, 9999)}-{random.randint(1000, 9999)}",
                agent_email=f"agente{random.randint(10, 99)}@seguros.com",
                notes=f"Póliza para {asset.name}",
                created_at=start_date
            )
            await insurance_policy.save()
            self.insurance_policies.append(insurance_policy)
        
        print(f"   ✅ {len(self.insurance_policies)} pólizas de seguro creadas")

    def print_summary(self):
        """Imprimir resumen de datos creados"""
        print("\n📊 Resumen de inicialización:")
        print(f"   👤 Usuarios: {len(self.users)}")
        print(f"   👥 Empleados: {len(self.employees)}")
        print(f"   📦 Activos: {len(self.assets)}")
        print(f"   🚛 Activos Logística: {len(self.logistics_assets)}")
        print(f"   🔧 Mantenimientos: {len(self.maintenance_records)}")
        print(f"   ⛽ Combustible: {len(self.fuel_records)}")
        print(f"   🛡️ Seguros: {len(self.insurance_policies)}")

async def main():
    """Función principal"""
    initializer = SimpleDBInitializer()
    await initializer.initialize_database()

if __name__ == "__main__":
    print("🚀 SIVA ERP - Inicializador de Base de Datos")
    print("=" * 50)
    asyncio.run(main())
    print("=" * 50)
    print("✅ Base de datos inicializada correctamente")
