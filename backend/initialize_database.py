#!/usr/bin/env python3
"""
Script de inicialización completa de la base de datos SIVA ERP
Crea todos los datos de prueba necesarios para el sistema
"""

import asyncio
import sys
from datetime import datetime, timedelta
from pathlib import Path
from typing import List
import random

# Agregar el directorio raíz al path
sys.path.insert(0, str(Path(__file__).parent))

from app.db.database import init_database
from app.models.user import User
from app.models.employee import Employee
from app.models.asset import Asset
from app.models.asset_custody import AssetCustody
from app.models.logistics_asset import (
    LogisticsAsset, MaintenanceRecord, FuelRecord, InsurancePolicy
)
from app.models.consumable import Consumable
from app.models.it_asset import ITAsset
from app.models.it_consumable import ITConsumable
from app.core.security import get_password_hash

class DatabaseInitializer:
    def __init__(self):
        self.users = []
        self.employees = []
        self.assets = []
        self.logistics_assets = []
        self.maintenance_records = []
        self.fuel_records = []
        self.insurance_policies = []
        self.inventory_items = []
        self.it_assets = []
        self.it_consumables = []
        self.custody_records = []

    async def initialize_database(self):
        """Inicializar toda la base de datos con datos de prueba"""
        print("🚀 Iniciando inicialización de base de datos SIVA ERP...")
        
        # Inicializar conexión
        await init_db()
        print("✅ Conexión a MongoDB Atlas establecida")
        
        # Limpiar colecciones existentes
        await self.clean_database()
        
        # Crear datos de prueba
        await self.create_users()
        await self.create_employees()
        await self.create_assets()
        await self.create_logistics_assets()
        await self.create_maintenance_records()
        await self.create_fuel_records()
        await self.create_insurance_policies()
        await self.create_inventory_items()
        await self.create_it_assets()
        await self.create_it_consumables()
        await self.create_custody_records()
        
        print("🎉 Inicialización completa de la base de datos terminada")
        print(f"📊 Resumen de datos creados:")
        print(f"   👤 Usuarios: {len(self.users)}")
        print(f"   👥 Empleados: {len(self.employees)}")
        print(f"   📦 Activos: {len(self.assets)}")
        print(f"   🚛 Activos Logística: {len(self.logistics_assets)}")
        print(f"   🔧 Mantenimientos: {len(self.maintenance_records)}")
        print(f"   ⛽ Registros Combustible: {len(self.fuel_records)}")
        print(f"   🛡️ Pólizas Seguro: {len(self.insurance_policies)}")
        print(f"   📋 Inventario: {len(self.inventory_items)}")
        print(f"   💻 Activos IT: {len(self.it_assets)}")
        print(f"   🖨️ Consumibles IT: {len(self.it_consumables)}")
        print(f"   🤝 Registros Custodia: {len(self.custody_records)}")

    async def clean_database(self):
        """Limpiar todas las colecciones"""
        print("🧹 Limpiando base de datos existente...")
        
        collections = [
            User, Employee, Asset, LogisticsAsset, MaintenanceRecord,
            FuelRecord, InsurancePolicy, InventoryItem, ITAsset, 
            ITConsumable, CustodyRecord
        ]
        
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
                "full_name": "Administrador del Sistema",
                "role": "admin",
                "is_active": True
            },
            {
                "email": "manager@erp.com", 
                "password": "manager123",
                "full_name": "Gerente General",
                "role": "manager",
                "is_active": True
            },
            {
                "email": "operator@erp.com",
                "password": "operator123", 
                "full_name": "Operador",
                "role": "operator",
                "is_active": True
            },
            {
                "email": "hr@erp.com",
                "password": "hr123",
                "full_name": "Recursos Humanos",
                "role": "hr",
                "is_active": True
            },
            {
                "email": "logistics@erp.com",
                "password": "logistics123",
                "full_name": "Coordinador Logística", 
                "role": "logistics",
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
                "hire_date": datetime.now() - timedelta(days=365),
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
                "hire_date": datetime.now() - timedelta(days=200),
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
                "hire_date": datetime.now() - timedelta(days=500),
                "salary": 28000.0,
                "is_active": True
            },
            {
                "employee_code": "EMP-004",
                "first_name": "Ana Patricia",
                "last_name": "Martínez Silva",
                "email": "ana.martinez@siva.com",
                "phone": "55-4567-8901",
                "department": "Recursos Humanos",
                "position": "Analista RH",
                "hire_date": datetime.now() - timedelta(days=300),
                "salary": 32000.0,
                "is_active": True
            },
            {
                "employee_code": "EMP-005",
                "first_name": "Luis Fernando",
                "last_name": "Hernández Castro",
                "email": "luis.hernandez@siva.com",
                "phone": "55-5678-9012",
                "department": "Logística",
                "position": "Coordinador de Flota",
                "hire_date": datetime.now() - timedelta(days=150),
                "salary": 30000.0,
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
                created_at=datetime.now()
            )
            await employee.save()
            self.employees.append(employee)
        
        print(f"   ✅ {len(self.employees)} empleados creados")

    async def create_assets(self):
        """Crear activos generales"""
        print("📦 Creando activos generales...")
        
        assets_data = [
            {
                "asset_code": "AS-001",
                "name": "Computadora Dell OptiPlex",
                "description": "Computadora de escritorio para oficina",
                "category": AssetCategory.EQUIPMENT,
                "acquisition_date": datetime.now() - timedelta(days=180),
                "acquisition_cost": 15000.0,
                "current_value": 12000.0,
                "status": AssetStatus.ACTIVE,
                "location": "Oficina Principal"
            },
            {
                "asset_code": "AS-002",
                "name": "Impresora HP LaserJet",
                "description": "Impresora láser multifunción",
                "category": AssetCategory.EQUIPMENT,
                "acquisition_date": datetime.now() - timedelta(days=120),
                "acquisition_cost": 8000.0,
                "current_value": 6500.0,
                "status": AssetStatus.ACTIVE,
                "location": "Área de Impresión"
            },
            {
                "asset_code": "AS-003",
                "name": "Escritorio Ejecutivo",
                "description": "Escritorio de madera con cajones",
                "category": AssetCategory.FURNITURE,
                "acquisition_date": datetime.now() - timedelta(days=300),
                "acquisition_cost": 5000.0,
                "current_value": 4000.0,
                "status": AssetStatus.ACTIVE,
                "location": "Oficina Gerencia"
            }
        ]
        
        for asset_data in assets_data:
            asset = Asset(
                asset_code=asset_data["asset_code"],
                name=asset_data["name"],
                description=asset_data["description"],
                category=asset_data["category"],
                acquisition_date=asset_data["acquisition_date"],
                acquisition_cost=asset_data["acquisition_cost"],
                current_value=asset_data["current_value"],
                status=asset_data["status"],
                location=asset_data["location"],
                created_at=datetime.now()
            )
            await asset.save()
            self.assets.append(asset)
        
        print(f"   ✅ {len(self.assets)} activos creados")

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
                "location": "Patio de Vehículos",
                "next_maintenance": datetime.now() + timedelta(days=30)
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
                "location": "Patio de Vehículos",
                "next_maintenance": datetime.now() + timedelta(days=15)
            },
            {
                "asset_code": "EB-001",
                "name": "Lancha Patrulla Yamaha",
                "description": "Embarcación para patrullaje marítimo",
                "asset_type": LogisticsAssetType.WATERCRAFT,
                "brand": "Yamaha",
                "model": "Patrol 250",
                "year": 2023,
                "acquisition_cost": 250000.0,
                "current_value": 230000.0,
                "status": LogisticsAssetStatus.ACTIVE,
                "location": "Muelle Principal",
                "next_maintenance": datetime.now() + timedelta(days=45)
            },
            {
                "asset_code": "AC-001",
                "name": "Aire Acondicionado Central Carrier",
                "description": "Sistema de climatización central",
                "asset_type": LogisticsAssetType.EQUIPMENT,
                "brand": "Carrier",
                "model": "Central 5000",
                "year": 2022,
                "acquisition_cost": 85000.0,
                "current_value": 70000.0,
                "status": LogisticsAssetStatus.ACTIVE,
                "location": "Edificio Principal",
                "next_maintenance": datetime.now() + timedelta(days=60)
            },
            {
                "asset_code": "WM-001",
                "name": "Soldadora Miller Maxstar 210",
                "description": "Soldadora de electrodo y TIG",
                "asset_type": LogisticsAssetType.EQUIPMENT,
                "brand": "Miller",
                "model": "Maxstar 210",
                "year": 2023,
                "acquisition_cost": 35000.0,
                "current_value": 32000.0,
                "status": LogisticsAssetStatus.ACTIVE,
                "location": "Taller de Soldadura",
                "next_maintenance": datetime.now() + timedelta(days=90)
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
                next_maintenance=logistics_data_item["next_maintenance"],
                created_at=datetime.now()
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
                scheduled_date=datetime.now() - timedelta(days=30 + i*5),
                completed_date=datetime.now() - timedelta(days=28 + i*5),
                technician_name=f"Técnico {(i % 3) + 1}",
                status="completed",
                estimated_cost=500.0 + (i * 100),
                actual_cost=480.0 + (i * 95),
                parts_used=["Filtro de aceite", "Aceite motor", "Filtro de aire"],
                notes=f"Mantenimiento rutinario completado para {asset.name}",
                next_maintenance_date=datetime.now() + timedelta(days=90),
                created_at=datetime.now() - timedelta(days=30 + i*5)
            )
            await maintenance1.save()
            self.maintenance_records.append(maintenance1)
            
            # Mantenimiento correctivo en progreso
            maintenance2 = MaintenanceRecord(
                asset_id=str(asset.id),
                asset_code=asset.asset_code,
                maintenance_type=MaintenanceType.CORRECTIVE,
                description=f"Reparación de falla en {asset.name}",
                scheduled_date=datetime.now() - timedelta(days=5),
                technician_name=f"Técnico Especialista {(i % 2) + 1}",
                status="in_progress",
                estimated_cost=800.0 + (i * 150),
                parts_used=["Repuesto específico", "Componente electrónico"],
                notes=f"Reparación en curso - falla detectada en sistema principal",
                created_at=datetime.now() - timedelta(days=5)
            )
            await maintenance2.save()
            self.maintenance_records.append(maintenance2)
            
            # Mantenimiento programado (solo primeros 3)
            if i < 3:
                maintenance3 = MaintenanceRecord(
                    asset_id=str(asset.id),
                    asset_code=asset.asset_code,
                    maintenance_type=MaintenanceType.EMERGENCY,
                    description=f"Mantenimiento de emergencia {asset.name}",
                    scheduled_date=datetime.now() + timedelta(days=7 + i),
                    technician_name=f"Técnico Emergencia {i + 1}",
                    status="scheduled",
                    estimated_cost=1200.0 + (i * 200),
                    notes=f"Mantenimiento urgente programado",
                    created_at=datetime.now()
                )
                await maintenance3.save()
                self.maintenance_records.append(maintenance3)
        
        print(f"   ✅ {len(self.maintenance_records)} registros de mantenimiento creados")

    async def create_fuel_records(self):
        """Crear registros de combustible"""
        print("⛽ Creando registros de combustible...")
        
        vehicle_assets = [asset for asset in self.logistics_assets if asset.asset_type == LogisticsAssetType.VEHICLE]
        
        for i, vehicle in enumerate(vehicle_assets):
            for j in range(5):  # 5 registros por vehículo
                fuel_record = FuelRecord(
                    asset_id=str(vehicle.id),
                    asset_code=vehicle.asset_code,
                    driver_id=str(self.employees[i % len(self.employees)].id) if self.employees else None,
                    driver_name=f"{self.employees[i % len(self.employees)].first_name} {self.employees[i % len(self.employees)].last_name}" if self.employees else "Conductor Asignado",
                    fuel_date=datetime.now() - timedelta(days=j*7 + i),
                    quantity=random.uniform(30.0, 80.0),
                    fuel_type="diesel" if "Camión" in vehicle.name else "gasoline",
                    cost_per_liter=22.50 + random.uniform(-1.0, 1.0),
                    total_cost=0.0,  # Se calculará automáticamente
                    odometer_reading=15000 + (j * 500) + random.randint(-100, 100),
                    gas_station="Estación de Servicio PEMEX",
                    receipt_number=f"REC-{vehicle.asset_code}-{j+1:03d}",
                    notes=f"Carga de combustible rutinaria para {vehicle.name}",
                    created_at=datetime.now() - timedelta(days=j*7 + i)
                )
                # Calcular costo total
                fuel_record.total_cost = fuel_record.quantity * fuel_record.cost_per_liter
                await fuel_record.save()
                self.fuel_records.append(fuel_record)
        
        print(f"   ✅ {len(self.fuel_records)} registros de combustible creados")

    async def create_insurance_policies(self):
        """Crear pólizas de seguro"""
        print("🛡️ Creando pólizas de seguro...")
        
        insurance_companies = ["Qualitas Seguros", "GNP Seguros", "HDI Seguros", "BBVA Seguros", "Seguros Monterrey"]
        
        for i, asset in enumerate(self.logistics_assets):
            company = insurance_companies[i % len(insurance_companies)]
            
            # Generar número de póliza único
            policy_types = {
                LogisticsAssetType.VEHICLE: "VH",
                LogisticsAssetType.WATERCRAFT: "EB", 
                LogisticsAssetType.EQUIPMENT: "AC"
            }
            
            policy_prefix = policy_types.get(asset.asset_type, "GN")
            policy_number = f"POL-{policy_prefix}-{asset.asset_code.split('-')[1]}-{random.randint(1000, 9999)}"
            
            # Calcular fechas
            start_date = datetime.now() - timedelta(days=random.randint(30, 300))
            end_date = start_date + timedelta(days=365)
            
            # Calcular montos basados en el valor del activo
            coverage_amount = asset.current_value * random.uniform(0.8, 1.2)
            premium_amount = coverage_amount * random.uniform(0.02, 0.05)  # 2-5% del valor
            deductible = coverage_amount * random.uniform(0.05, 0.15)  # 5-15% del valor
            
            # Generar coberturas específicas por tipo
            coverages = []
            if asset.asset_type == LogisticsAssetType.VEHICLE:
                coverages = ["Responsabilidad civil", "Daños materiales", "Robo total", "Cristales", "Gastos médicos"]
            elif asset.asset_type == LogisticsAssetType.WATERCRAFT:
                coverages = ["Responsabilidad civil", "Daños materiales", "Robo total", "Asistencia náutica"]
            else:
                coverages = ["Todo riesgo", "Fenómenos naturales", "Vandalismo", "Responsabilidad civil"]
            
            insurance_policy = InsurancePolicy(
                policy_number=policy_number,
                policy_name=f"Seguro {asset.name}",
                insurance_company=company,
                insurance_type=asset.asset_type.value if hasattr(asset.asset_type, 'value') else str(asset.asset_type),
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
                agent_name=f"Agente {random.choice(['Juan', 'María', 'Carlos', 'Ana', 'Luis'])} {random.choice(['García', 'López', 'Martínez', 'González', 'Hernández'])}",
                agent_phone=f"55-{random.randint(1000, 9999)}-{random.randint(1000, 9999)}",
                agent_email=f"agente{random.randint(10, 99)}@seguros.com",
                notes=f"Póliza de seguro para {asset.name} - Renovación automática",
                created_at=start_date
            )
            await insurance_policy.save()
            self.insurance_policies.append(insurance_policy)
        
        # Crear póliza de responsabilidad civil general
        general_policy = InsurancePolicy(
            policy_number=f"POL-RC-GENERAL-{random.randint(1000, 9999)}",
            policy_name="Responsabilidad Civil General",
            insurance_company="BBVA Seguros",
            insurance_type="responsabilidad_civil",
            status="activa",
            start_date=datetime.now() - timedelta(days=60),
            end_date=datetime.now() + timedelta(days=305),
            premium_amount=round(random.uniform(50000, 100000), 2),
            coverage_amount=round(random.uniform(3000000, 6000000), 2),
            deductible=round(random.uniform(10000, 20000), 2),
            coverages=["Responsabilidad civil general", "Daños a terceros", "Gastos legales"],
            agent_name="Agente Corporativo",
            agent_phone="55-1234-5678",
            agent_email="corporativo@seguros.com",
            notes="Póliza de responsabilidad civil general de la empresa",
            created_at=datetime.now() - timedelta(days=60)
        )
        await general_policy.save()
        self.insurance_policies.append(general_policy)
        
        print(f"   ✅ {len(self.insurance_policies)} pólizas de seguro creadas")

    async def create_inventory_items(self):
        """Crear elementos de inventario"""
        print("📋 Creando elementos de inventario...")
        
        inventory_data = [
            {
                "item_code": "INV-001",
                "name": "Papel Bond Carta",
                "description": "Resma de papel bond tamaño carta 75g",
                "category": InventoryCategory.OFFICE_SUPPLIES,
                "unit": "resma",
                "current_stock": 50,
                "minimum_stock": 10,
                "maximum_stock": 100,
                "unit_cost": 85.0,
                "location": "Almacén General - Estante A1"
            },
            {
                "item_code": "INV-002", 
                "name": "Tinta para Impresora HP",
                "description": "Cartucho de tinta negra HP original",
                "category": InventoryCategory.OFFICE_SUPPLIES,
                "unit": "pieza",
                "current_stock": 25,
                "minimum_stock": 5,
                "maximum_stock": 50,
                "unit_cost": 650.0,
                "location": "Almacén General - Estante B2"
            },
            {
                "item_code": "INV-003",
                "name": "Aceite Motor 15W-40",
                "description": "Aceite multigrado para motores diesel",
                "category": InventoryCategory.MAINTENANCE,
                "unit": "litro",
                "current_stock": 200,
                "minimum_stock": 50,
                "maximum_stock": 500,
                "unit_cost": 45.0,
                "location": "Almacén Mantenimiento - Área Lubricantes"
            },
            {
                "item_code": "INV-004",
                "name": "Filtro de Aire",
                "description": "Filtro de aire para vehículos Ford F-150",
                "category": InventoryCategory.MAINTENANCE,
                "unit": "pieza",
                "current_stock": 15,
                "minimum_stock": 3,
                "maximum_stock": 30,
                "unit_cost": 320.0,
                "location": "Almacén Mantenimiento - Estante Filtros"
            },
            {
                "item_code": "INV-005",
                "name": "Soldadura Electrodo 6013",
                "description": "Electrodo para soldadura 6013 de 3.2mm",
                "category": InventoryCategory.RAW_MATERIALS,
                "unit": "kg",
                "current_stock": 80,
                "minimum_stock": 20,
                "maximum_stock": 200,
                "unit_cost": 85.0,
                "location": "Almacén Soldadura"
            }
        ]
        
        for inv_data in inventory_data:
            inventory_item = InventoryItem(
                item_code=inv_data["item_code"],
                name=inv_data["name"],
                description=inv_data["description"],
                category=inv_data["category"],
                unit=inv_data["unit"],
                current_stock=inv_data["current_stock"],
                minimum_stock=inv_data["minimum_stock"],
                maximum_stock=inv_data["maximum_stock"],
                unit_cost=inv_data["unit_cost"],
                location=inv_data["location"],
                created_at=datetime.now()
            )
            await inventory_item.save()
            self.inventory_items.append(inventory_item)
        
        print(f"   ✅ {len(self.inventory_items)} elementos de inventario creados")

    async def create_it_assets(self):
        """Crear activos de IT"""
        print("💻 Creando activos de IT...")
        
        it_assets_data = [
            {
                "asset_code": "IT-001",
                "name": "Laptop Dell Latitude 5520",
                "description": "Laptop corporativa para desarrollo",
                "asset_type": ITAssetType.LAPTOP,
                "brand": "Dell",
                "model": "Latitude 5520",
                "serial_number": "DL5520001",
                "specifications": {
                    "processor": "Intel Core i7-1165G7",
                    "ram": "16GB DDR4",
                    "storage": "512GB SSD",
                    "os": "Windows 11 Pro"
                },
                "status": ITAssetStatus.ACTIVE,
                "assigned_to": self.employees[0].id if self.employees else None,
                "location": "Oficina Desarrollo",
                "purchase_date": datetime.now() - timedelta(days=180),
                "purchase_cost": 25000.0,
                "warranty_expiry": datetime.now() + timedelta(days=185)
            },
            {
                "asset_code": "IT-002",
                "name": "Desktop HP EliteDesk 800",
                "description": "Computadora de escritorio para oficina",
                "asset_type": ITAssetType.DESKTOP,
                "brand": "HP",
                "model": "EliteDesk 800 G8",
                "serial_number": "HP800G8002",
                "specifications": {
                    "processor": "Intel Core i5-11500",
                    "ram": "8GB DDR4",
                    "storage": "256GB SSD",
                    "os": "Windows 11 Pro"
                },
                "status": ITAssetStatus.ACTIVE,
                "assigned_to": self.employees[1].id if len(self.employees) > 1 else None,
                "location": "Oficina Administración",
                "purchase_date": datetime.now() - timedelta(days=120),
                "purchase_cost": 18000.0,
                "warranty_expiry": datetime.now() + timedelta(days=245)
            },
            {
                "asset_code": "IT-003",
                "name": "Monitor Samsung 27",
                "description": "Monitor LED 27 pulgadas Full HD",
                "asset_type": ITAssetType.MONITOR,
                "brand": "Samsung",
                "model": "F27T450FQN",
                "serial_number": "SM27T450003",
                "specifications": {
                    "size": "27 inches",
                    "resolution": "1920x1080",
                    "panel": "IPS",
                    "ports": "HDMI, DisplayPort, USB-C"
                },
                "status": ITAssetStatus.ACTIVE,
                "location": "Oficina Desarrollo",
                "purchase_date": datetime.now() - timedelta(days=90),
                "purchase_cost": 4500.0,
                "warranty_expiry": datetime.now() + timedelta(days=275)
            },
            {
                "asset_code": "IT-004",
                "name": "Servidor Dell PowerEdge T340",
                "description": "Servidor para aplicaciones empresariales",
                "asset_type": ITAssetType.SERVER,
                "brand": "Dell",
                "model": "PowerEdge T340",
                "serial_number": "DLT340004",
                "specifications": {
                    "processor": "Intel Xeon E-2224G",
                    "ram": "32GB DDR4 ECC",
                    "storage": "2TB RAID 1",
                    "os": "Windows Server 2022"
                },
                "status": ITAssetStatus.ACTIVE,
                "location": "Sala de Servidores",
                "purchase_date": datetime.now() - timedelta(days=360),
                "purchase_cost": 85000.0,
                "warranty_expiry": datetime.now() + timedelta(days=5),
                "maintenance_schedule": "trimestral"
            },
            {
                "asset_code": "IT-005",
                "name": "Switch Cisco SG350-28",
                "description": "Switch administrable 28 puertos Gigabit",
                "asset_type": ITAssetType.NETWORK,
                "brand": "Cisco",
                "model": "SG350-28",
                "serial_number": "CSG350005",
                "specifications": {
                    "ports": "28x Gigabit Ethernet",
                    "features": "VLAN, QoS, STP",
                    "management": "Web GUI, CLI"
                },
                "status": ITAssetStatus.ACTIVE,
                "location": "Sala de Telecomunicaciones",
                "purchase_date": datetime.now() - timedelta(days=200),
                "purchase_cost": 12000.0,
                "warranty_expiry": datetime.now() + timedelta(days=165)
            }
        ]
        
        for it_data in it_assets_data:
            it_asset = ITAsset(
                asset_code=it_data["asset_code"],
                name=it_data["name"],
                description=it_data["description"],
                asset_type=it_data["asset_type"],
                brand=it_data["brand"],
                model=it_data["model"],
                serial_number=it_data["serial_number"],
                specifications=it_data["specifications"],
                status=it_data["status"],
                assigned_to=it_data.get("assigned_to"),
                location=it_data["location"],
                purchase_date=it_data["purchase_date"],
                purchase_cost=it_data["purchase_cost"],
                warranty_expiry=it_data["warranty_expiry"],
                maintenance_schedule=it_data.get("maintenance_schedule"),
                created_at=datetime.now()
            )
            await it_asset.save()
            self.it_assets.append(it_asset)
        
        print(f"   ✅ {len(self.it_assets)} activos de IT creados")

    async def create_it_consumables(self):
        """Crear consumibles de IT"""
        print("🖨️ Creando consumibles de IT...")
        
        consumables_data = [
            {
                "item_code": "IT-CONS-001",
                "name": "Tóner HP 85A",
                "description": "Cartucho de tóner negro HP LaserJet",
                "category": "printer_supplies",
                "current_stock": 12,
                "minimum_stock": 3,
                "maximum_stock": 25,
                "unit_cost": 850.0,
                "supplier": "HP Oficial",
                "compatible_models": ["HP LaserJet P1102", "HP LaserJet M1132"],
                "location": "Almacén IT - Estante A"
            },
            {
                "item_code": "IT-CONS-002",
                "name": "Cable HDMI 2.0",
                "description": "Cable HDMI macho-macho 1.8m",
                "category": "cables",
                "current_stock": 20,
                "minimum_stock": 5,
                "maximum_stock": 40,
                "unit_cost": 120.0,
                "supplier": "Distribuidora Tech",
                "specifications": {
                    "length": "1.8m",
                    "version": "2.0",
                    "resolution": "4K@60Hz"
                },
                "location": "Almacén IT - Estante B"
            },
            {
                "item_code": "IT-CONS-003",
                "name": "Memoria USB 32GB",
                "description": "Memoria USB 3.0 de 32GB Kingston",
                "category": "storage",
                "current_stock": 15,
                "minimum_stock": 10,
                "maximum_stock": 50,
                "unit_cost": 180.0,
                "supplier": "Kingston",
                "specifications": {
                    "capacity": "32GB",
                    "interface": "USB 3.0",
                    "speed": "Read 100MB/s"
                },
                "location": "Almacén IT - Caja Segura"
            },
            {
                "item_code": "IT-CONS-004",
                "name": "Mouse Inalámbrico Logitech",
                "description": "Mouse óptico inalámbrico ergonómico",
                "category": "peripherals",
                "current_stock": 8,
                "minimum_stock": 5,
                "maximum_stock": 20,
                "unit_cost": 350.0,
                "supplier": "Logitech",
                "specifications": {
                    "connectivity": "2.4GHz Wireless",
                    "battery": "1x AA",
                    "dpi": "1000"
                },
                "location": "Almacén IT - Estante C"
            },
            {
                "item_code": "IT-CONS-005",
                "name": "Pasta Térmica Arctic Silver",
                "description": "Pasta térmica de alta conductividad",
                "category": "maintenance",
                "current_stock": 6,
                "minimum_stock": 2,
                "maximum_stock": 15,
                "unit_cost": 250.0,
                "supplier": "Arctic Silver",
                "specifications": {
                    "thermal_conductivity": "8.9 W/mK",
                    "volume": "3.5g tube"
                },
                "location": "Almacén IT - Área Mantenimiento"
            }
        ]
        
        for cons_data in consumables_data:
            consumable = ITConsumable(
                item_code=cons_data["item_code"],
                name=cons_data["name"],
                description=cons_data["description"],
                category=cons_data["category"],
                current_stock=cons_data["current_stock"],
                minimum_stock=cons_data["minimum_stock"],
                maximum_stock=cons_data["maximum_stock"],
                unit_cost=cons_data["unit_cost"],
                supplier=cons_data["supplier"],
                compatible_models=cons_data.get("compatible_models", []),
                specifications=cons_data.get("specifications", {}),
                location=cons_data["location"],
                created_at=datetime.now()
            )
            await consumable.save()
            self.it_consumables.append(consumable)
        
        print(f"   ✅ {len(self.it_consumables)} consumibles de IT creados")

    async def create_custody_records(self):
        """Crear registros de custodia"""
        print("🤝 Creando registros de custodia...")
        
        # Crear registros de custodia para activos IT
        for i, it_asset in enumerate(self.it_assets[:3]):  # Solo primeros 3
            if i < len(self.employees):
                custody_record = CustodyRecord(
                    asset_id=str(it_asset.id),
                    asset_code=it_asset.asset_code,
                    asset_name=it_asset.name,
                    employee_id=str(self.employees[i].id),
                    employee_name=f"{self.employees[i].first_name} {self.employees[i].last_name}",
                    assignment_date=datetime.now() - timedelta(days=30 + i*10),
                    assigned_by=str(self.users[0].id) if self.users else None,
                    status="active",
                    condition_on_assignment="Excelente",
                    notes=f"Asignado para uso diario en {self.employees[i].department}",
                    created_at=datetime.now() - timedelta(days=30 + i*10)
                )
                await custody_record.save()
                self.custody_records.append(custody_record)
        
        # Crear algunos registros de custodia devueltos
        for i, asset in enumerate(self.assets):
            if i < len(self.employees):
                custody_record = CustodyRecord(
                    asset_id=str(asset.id),
                    asset_code=asset.asset_code,
                    asset_name=asset.name,
                    employee_id=str(self.employees[i].id),
                    employee_name=f"{self.employees[i].first_name} {self.employees[i].last_name}",
                    assignment_date=datetime.now() - timedelta(days=60),
                    return_date=datetime.now() - timedelta(days=10),
                    assigned_by=str(self.users[0].id) if self.users else None,
                    returned_by=str(self.users[1].id) if len(self.users) > 1 else None,
                    status="returned",
                    condition_on_assignment="Bueno",
                    condition_on_return="Bueno",
                    notes=f"Uso temporal completado",
                    created_at=datetime.now() - timedelta(days=60)
                )
                await custody_record.save()
                self.custody_records.append(custody_record)
        
        print(f"   ✅ {len(self.custody_records)} registros de custodia creados")

async def main():
    """Función principal"""
    initializer = DatabaseInitializer()
    await initializer.initialize_database()

if __name__ == "__main__":
    print("🚀 SIVA ERP - Inicializador de Base de Datos")
    print("=" * 50)
    asyncio.run(main())
    print("=" * 50)
    print("✅ Inicialización completada exitosamente")
