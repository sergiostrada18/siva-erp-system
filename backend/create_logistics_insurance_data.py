#!/usr/bin/env python3
"""
🛡️ GENERADOR DE DATOS MOCK - MÓDULO DE SEGUROS LOGÍSTICA
🎯 Script para crear datos de prueba del módulo de seguros de logística

Genera:
- Pólizas de seguro para vehículos, equipos y embarcaciones
- Registros de mantenimiento
- Activos de logística
"""

import asyncio
import sys
import os
from datetime import datetime, timedelta
from typing import List, Dict, Any
import random

# Agregar el directorio de la aplicación al path
sys.path.append(os.path.join(os.path.dirname(__file__), '.'))

from motor.motor_asyncio import AsyncIOMotorClient
from beanie import init_beanie

# Modelos
from app.models.logistics_asset import (
    LogisticsAsset, 
    LogisticsAssetType, 
    LogisticsAssetStatus,
    MaintenanceRecord,
    MaintenanceType,
    MaintenanceStatus,
    Priority,
    FuelType
)

# Crear modelo de seguros si no existe
from beanie import Document
from pydantic import Field
from typing import Optional
from enum import Enum

class InsuranceType(str, Enum):
    VEHICLE = "vehiculo"
    EQUIPMENT = "equipo"
    VESSEL = "embarcacion"
    LIABILITY = "responsabilidad_civil"
    COMPREHENSIVE = "todo_riesgo"

class InsuranceStatus(str, Enum):
    ACTIVE = "activa"
    EXPIRED = "vencida"
    CANCELLED = "cancelada"
    PENDING = "pendiente"

class InsurancePolicy(Document):
    """Póliza de seguro para activos de logística"""
    
    # Información básica
    policy_number: str = Field(..., description="Número de póliza")
    policy_name: str = Field(..., description="Nombre de la póliza")
    insurance_company: str = Field(..., description="Compañía aseguradora")
    insurance_type: InsuranceType
    status: InsuranceStatus = InsuranceStatus.ACTIVE
    
    # Activo asegurado
    asset_id: Optional[str] = Field(None, description="ID del activo asegurado")
    asset_code: Optional[str] = Field(None, description="Código del activo")
    asset_name: Optional[str] = Field(None, description="Nombre del activo")
    
    # Fechas
    start_date: datetime = Field(..., description="Fecha de inicio")
    end_date: datetime = Field(..., description="Fecha de vencimiento")
    renewal_date: Optional[datetime] = Field(None, description="Fecha de renovación")
    
    # Información financiera
    premium_amount: float = Field(..., description="Prima anual")
    coverage_amount: float = Field(..., description="Monto de cobertura")
    deductible: Optional[float] = Field(None, description="Deducible")
    
    # Coberturas
    coverages: List[str] = Field(default_factory=list, description="Tipos de cobertura")
    
    # Agente y contacto
    agent_name: Optional[str] = Field(None, description="Nombre del agente")
    agent_phone: Optional[str] = Field(None, description="Teléfono del agente")
    agent_email: Optional[str] = Field(None, description="Email del agente")
    
    # Documentos
    policy_document: Optional[str] = Field(None, description="ID del documento de póliza")
    attachments: List[str] = Field(default_factory=list, description="Documentos adjuntos")
    
    # Metadatos
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    created_by: Optional[str] = Field(None, description="Usuario que creó el registro")
    
    # Notas
    notes: Optional[str] = Field(None, description="Notas adicionales")
    
    class Settings:
        name = "insurance_policies"
        indexes = [
            "policy_number",
            "asset_id",
            "insurance_company",
            "status",
            "end_date",
            "created_at"
        ]

# Configuración de base de datos
MONGODB_URL = "mongodb://localhost:27017"
DATABASE_NAME = "erp_system"

async def init_database():
    """Inicializar conexión a la base de datos"""
    client = AsyncIOMotorClient(MONGODB_URL)
    await init_beanie(
        database=client[DATABASE_NAME],
        document_models=[
            LogisticsAsset,
            MaintenanceRecord,
            InsurancePolicy
        ]
    )

async def create_logistics_assets():
    """Crear activos de logística"""
    print("🚗 Creando activos de logística...")
    
    # Limpiar datos existentes
    await LogisticsAsset.delete_all()
    
    assets_data = [
        # Vehículos
        {
            "asset_code": "VEH-001",
            "name": "Toyota Hilux 2022",
            "description": "Camioneta pick-up para trabajo de campo",
            "asset_type": LogisticsAssetType.VEHICLE,
            "status": LogisticsAssetStatus.ACTIVE,
            "manufacturer": "Toyota",
            "model": "Hilux Double Cab",
            "year": 2022,
            "location": "Almacén Principal",
            "department": "Logística",
            "purchase_price": 450000.0,
            "purchase_date": datetime.now() - timedelta(days=365),
            "vehicle_info": {
                "license_plate": "ABC-123",
                "fuel_type": "diesel",
                "engine_capacity": "2.5L",
                "transmission": "manual",
                "mileage": 25000,
                "tank_capacity": 80,
                "seats": 5
            }
        },
        {
            "asset_code": "VEH-002", 
            "name": "Ford Transit 2021",
            "description": "Van para transporte de personal",
            "asset_type": LogisticsAssetType.VEHICLE,
            "status": LogisticsAssetStatus.ACTIVE,
            "manufacturer": "Ford",
            "model": "Transit",
            "year": 2021,
            "location": "Almacén Principal",
            "department": "Recursos Humanos",
            "purchase_price": 380000.0,
            "purchase_date": datetime.now() - timedelta(days=300),
            "vehicle_info": {
                "license_plate": "DEF-456",
                "fuel_type": "diesel",
                "engine_capacity": "2.0L",
                "transmission": "automatic",
                "mileage": 18000,
                "tank_capacity": 70,
                "seats": 12
            }
        },
        {
            "asset_code": "VEH-003",
            "name": "Caterpillar 320D",
            "description": "Excavadora hidráulica",
            "asset_type": LogisticsAssetType.CONSTRUCTION_EQUIPMENT,
            "status": LogisticsAssetStatus.IN_MAINTENANCE,
            "manufacturer": "Caterpillar",
            "model": "320D",
            "year": 2020,
            "location": "Proyecto Norte",
            "department": "Construcción",
            "purchase_price": 1200000.0,
            "purchase_date": datetime.now() - timedelta(days=800),
            "equipment_info": {
                "operating_hours": 2500,
                "fuel_type": "diesel",
                "attachment": "bucket",
                "reach": "9.7m",
                "dig_depth": "6.5m"
            }
        },
        # Embarcaciones
        {
            "asset_code": "EMB-001",
            "name": "Lancha Yamaha 25 pies",
            "description": "Embarcación para inspecciones marítimas",
            "asset_type": LogisticsAssetType.VESSEL,
            "status": LogisticsAssetStatus.ACTIVE,
            "manufacturer": "Yamaha",
            "model": "252 FSH",
            "year": 2021,
            "location": "Puerto Principal",
            "department": "Inspecciones",
            "purchase_price": 850000.0,
            "purchase_date": datetime.now() - timedelta(days=500),
            "vessel_info": {
                "length": "25 feet",
                "beam": "8.5 feet",
                "engine_hp": 300,
                "fuel_capacity": 250,
                "max_passengers": 8,
                "registration": "YAM-2021-001"
            }
        },
        # Equipos
        {
            "asset_code": "GEN-001",
            "name": "Generador Diesel 50KW",
            "description": "Generador eléctrico para emergencias",
            "asset_type": LogisticsAssetType.GENERATOR,
            "status": LogisticsAssetStatus.ACTIVE,
            "manufacturer": "Caterpillar",
            "model": "DE50",
            "year": 2022,
            "location": "Almacén B",
            "department": "Mantenimiento",
            "purchase_price": 125000.0,
            "purchase_date": datetime.now() - timedelta(days=200),
            "equipment_info": {
                "power_output": "50KW",
                "fuel_type": "diesel",
                "fuel_consumption": "12L/hour",
                "voltage": "220V/440V",
                "operating_hours": 450
            }
        },
        {
            "asset_code": "COMP-001",
            "name": "Compresor Atlas Copco",
            "description": "Compresor de aire portátil",
            "asset_type": LogisticsAssetType.COMPRESSOR,
            "status": LogisticsAssetStatus.ACTIVE,
            "manufacturer": "Atlas Copco",
            "model": "XAS 185",
            "year": 2021,
            "location": "Taller",
            "department": "Mantenimiento",
            "purchase_price": 95000.0,
            "purchase_date": datetime.now() - timedelta(days=400),
            "equipment_info": {
                "pressure": "12 bar",
                "flow_rate": "10.5 m³/min",
                "engine_power": "129 kW",
                "fuel_type": "diesel",
                "operating_hours": 1200
            }
        }
    ]
    
    created_assets = []
    for asset_data in assets_data:
        asset = LogisticsAsset(**asset_data)
        await asset.insert()
        created_assets.append(asset)
        print(f"  ✅ {asset.name} ({asset.asset_code})")
    
    print(f"✅ {len(created_assets)} activos de logística creados")
    return created_assets

async def create_insurance_policies(assets: List[LogisticsAsset]):
    """Crear pólizas de seguro"""
    print("🛡️ Creando pólizas de seguro...")
    
    # Limpiar datos existentes
    await InsurancePolicy.delete_all()
    
    insurance_companies = [
        "AXA Seguros", "MAPFRE", "Seguros Monterrey",
        "GNP Seguros", "Qualitas", "HDI Seguros"
    ]
    
    agents = [
        {"name": "Carlos Mendoza", "phone": "+52 555 123-4567", "email": "carlos.mendoza@axa.com"},
        {"name": "Ana García", "phone": "+52 555 234-5678", "email": "ana.garcia@mapfre.com"},
        {"name": "Luis Rodríguez", "phone": "+52 555 345-6789", "email": "luis.rodriguez@gnp.com"},
        {"name": "María Santos", "phone": "+52 555 456-7890", "email": "maria.santos@qualitas.com"}
    ]
    
    coverages_by_type = {
        InsuranceType.VEHICLE: [
            "Daños Materiales", "Responsabilidad Civil", "Robo Total",
            "Daños por Fenómenos Naturales", "Gastos Médicos"
        ],
        InsuranceType.EQUIPMENT: [
            "Todo Riesgo", "Responsabilidad Civil", "Rotura de Maquinaria",
            "Pérdida de Beneficios", "Gastos de Rescate"
        ],
        InsuranceType.VESSEL: [
            "Casco y Maquinaria", "Responsabilidad Civil", "Protección e Indemnización",
            "Daños por Temporal", "Gastos de Salvamento"
        ]
    }
    
    created_policies = []
    policy_counter = 1
    
    for asset in assets:
        # Determinar tipo de seguro basado en el tipo de activo
        if asset.asset_type == LogisticsAssetType.VEHICLE:
            insurance_type = InsuranceType.VEHICLE
        elif asset.asset_type == LogisticsAssetType.VESSEL:
            insurance_type = InsuranceType.VESSEL
        else:
            insurance_type = InsuranceType.EQUIPMENT
        
        # Datos de la póliza
        company = random.choice(insurance_companies)
        agent = random.choice(agents)
        coverages = coverages_by_type[insurance_type]
        
        # Calcular fechas
        start_date = datetime.now() - timedelta(days=random.randint(30, 300))
        end_date = start_date + timedelta(days=365)
        
        # Calcular costos basados en el valor del activo
        coverage_amount = asset.purchase_price * random.uniform(0.8, 1.2) if asset.purchase_price else 100000
        premium_amount = coverage_amount * random.uniform(0.02, 0.05)  # 2-5% del valor
        deductible = coverage_amount * random.uniform(0.01, 0.03)  # 1-3% del valor
        
        # Determinar estado
        days_to_expiry = (end_date - datetime.now()).days
        if days_to_expiry < 0:
            status = InsuranceStatus.EXPIRED
        elif days_to_expiry < 30:
            status = InsuranceStatus.PENDING  # Por vencer
        else:
            status = InsuranceStatus.ACTIVE
        
        policy_data = {
            "policy_number": f"POL-{policy_counter:04d}",
            "policy_name": f"Seguro {asset.name}",
            "insurance_company": company,
            "insurance_type": insurance_type,
            "status": status,
            "asset_id": str(asset.id),
            "asset_code": asset.asset_code,
            "asset_name": asset.name,
            "start_date": start_date,
            "end_date": end_date,
            "premium_amount": round(premium_amount, 2),
            "coverage_amount": round(coverage_amount, 2),
            "deductible": round(deductible, 2),
            "coverages": coverages,
            "agent_name": agent["name"],
            "agent_phone": agent["phone"],
            "agent_email": agent["email"],
            "notes": f"Póliza automática para {asset.name} - Renovación requerida antes del {end_date.strftime('%d/%m/%Y')}"
        }
        
        policy = InsurancePolicy(**policy_data)
        await policy.insert()
        created_policies.append(policy)
        
        print(f"  ✅ {policy.policy_name} - {company} (${premium_amount:,.2f})")
        policy_counter += 1
    
    # Crear algunas pólizas adicionales (responsabilidad civil general, etc.)
    general_policies = [
        {
            "policy_number": f"POL-{policy_counter:04d}",
            "policy_name": "Responsabilidad Civil General",
            "insurance_company": "AXA Seguros",
            "insurance_type": InsuranceType.LIABILITY,
            "status": InsuranceStatus.ACTIVE,
            "start_date": datetime.now() - timedelta(days=60),
            "end_date": datetime.now() + timedelta(days=305),
            "premium_amount": 25000.0,
            "coverage_amount": 5000000.0,
            "deductible": 50000.0,
            "coverages": ["Responsabilidad Civil", "Daños a Terceros", "Defensa Jurídica"],
            "agent_name": "Carlos Mendoza",
            "agent_phone": "+52 555 123-4567",
            "agent_email": "carlos.mendoza@axa.com",
            "notes": "Póliza corporativa de responsabilidad civil"
        }
    ]
    
    for policy_data in general_policies:
        policy = InsurancePolicy(**policy_data)
        await policy.insert()
        created_policies.append(policy)
        print(f"  ✅ {policy.policy_name} - {policy.insurance_company}")
        policy_counter += 1
    
    print(f"✅ {len(created_policies)} pólizas de seguro creadas")
    return created_policies

async def create_maintenance_records(assets: List[LogisticsAsset]):
    """Crear registros de mantenimiento"""
    print("🔧 Creando registros de mantenimiento...")
    
    # Limpiar datos existentes
    await MaintenanceRecord.delete_all()
    
    technicians = [
        {"id": "TECH001", "name": "José Martínez"},
        {"id": "TECH002", "name": "Pedro Sánchez"},
        {"id": "TECH003", "name": "Roberto García"},
        {"id": "TECH004", "name": "Miguel Torres"}
    ]
    
    maintenance_types_by_asset = {
        LogisticsAssetType.VEHICLE: [
            ("Cambio de aceite", "Cambio de aceite y filtros", 2500.0),
            ("Revisión general", "Inspección completa del vehículo", 4500.0),
            ("Cambio de llantas", "Sustitución de neumáticos", 8000.0),
            ("Alineación y balanceo", "Alineación y balanceo de ruedas", 1200.0)
        ],
        LogisticsAssetType.VESSEL: [
            ("Mantenimiento del motor", "Revisión y mantenimiento del motor marino", 15000.0),
            ("Inspección del casco", "Revisión de casco y estructura", 8000.0),
            ("Cambio de hélice", "Sustitución de hélice", 12000.0),
            ("Pintura antifouling", "Aplicación de pintura protectora", 5000.0)
        ],
        LogisticsAssetType.GENERATOR: [
            ("Cambio de aceite", "Cambio de aceite del motor", 1500.0),
            ("Revisión eléctrica", "Inspección del sistema eléctrico", 3000.0),
            ("Cambio de filtros", "Sustitución de filtros de aire y combustible", 800.0),
            ("Prueba de carga", "Prueba de funcionamiento bajo carga", 2000.0)
        ],
        LogisticsAssetType.COMPRESSOR: [
            ("Cambio de aceite", "Cambio de aceite del compresor", 1200.0),
            ("Limpieza de filtros", "Limpieza y cambio de filtros", 600.0),
            ("Revisión de válvulas", "Inspección y ajuste de válvulas", 2500.0),
            ("Calibración de presión", "Calibración del sistema de presión", 1800.0)
        ]
    }
    
    created_records = []
    record_counter = 1
    
    for asset in assets:
        # Obtener tipos de mantenimiento para este tipo de activo
        asset_maintenances = maintenance_types_by_asset.get(
            asset.asset_type, 
            [("Mantenimiento general", "Mantenimiento preventivo general", 2000.0)]
        )
        
        # Crear múltiples registros de mantenimiento para cada activo
        num_records = random.randint(2, 5)
        
        for i in range(num_records):
            maintenance_info = random.choice(asset_maintenances)
            technician = random.choice(technicians)
            
            # Fechas de mantenimiento
            days_ago = random.randint(30, 365)
            scheduled_date = datetime.now() - timedelta(days=days_ago)
            
            # Determinar estado del mantenimiento
            if days_ago > 7:
                status = MaintenanceStatus.COMPLETED
                started_date = scheduled_date + timedelta(hours=random.randint(1, 8))
                completed_date = started_date + timedelta(hours=random.randint(2, 24))
            elif days_ago > 0:
                status = MaintenanceStatus.IN_PROGRESS
                started_date = scheduled_date + timedelta(hours=random.randint(1, 8))
                completed_date = None
            else:
                status = MaintenanceStatus.SCHEDULED
                started_date = None
                completed_date = None
            
            # Determinar tipo de mantenimiento
            maintenance_type = random.choice([
                MaintenanceType.PREVENTIVE,
                MaintenanceType.CORRECTIVE,
                MaintenanceType.INSPECTION
            ])
            
            # Calcular próximo mantenimiento
            if status == MaintenanceStatus.COMPLETED:
                next_maintenance_date = completed_date + timedelta(days=random.randint(90, 180))
            else:
                next_maintenance_date = scheduled_date + timedelta(days=random.randint(90, 180))
            
            record_data = {
                "maintenance_id": f"MAINT-{record_counter:05d}",
                "asset_id": str(asset.id),
                "asset_code": asset.asset_code,
                "maintenance_type": maintenance_type,
                "status": status,
                "priority": random.choice(list(Priority)),
                "scheduled_date": scheduled_date,
                "started_date": started_date,
                "completed_date": completed_date,
                "technician_id": technician["id"],
                "technician_name": technician["name"],
                "description": maintenance_info[1],
                "work_performed": f"Se realizó {maintenance_info[0].lower()} según especificaciones del fabricante" if status == MaintenanceStatus.COMPLETED else None,
                "estimated_cost": maintenance_info[2],
                "actual_cost": maintenance_info[2] * random.uniform(0.8, 1.2) if status == MaintenanceStatus.COMPLETED else None,
                "next_maintenance_date": next_maintenance_date,
                "notes": f"Mantenimiento {maintenance_type.value} para {asset.name}"
            }
            
            # Agregar información específica por tipo de activo
            if asset.asset_type == LogisticsAssetType.VEHICLE:
                record_data["mileage_at_maintenance"] = random.randint(15000, 50000)
                record_data["next_maintenance_mileage"] = record_data["mileage_at_maintenance"] + random.randint(5000, 10000)
            
            record = MaintenanceRecord(**record_data)
            await record.insert()
            created_records.append(record)
            
            print(f"  ✅ {record.maintenance_id} - {asset.name} ({status.value})")
            record_counter += 1
    
    print(f"✅ {len(created_records)} registros de mantenimiento creados")
    return created_records

async def generate_statistics():
    """Generar estadísticas de los datos creados"""
    print("\n📊 Estadísticas de datos generados:")
    
    # Estadísticas de activos
    total_assets = await LogisticsAsset.count()
    active_assets = await LogisticsAsset.find(LogisticsAsset.status == LogisticsAssetStatus.ACTIVE).count()
    maintenance_assets = await LogisticsAsset.find(LogisticsAsset.status == LogisticsAssetStatus.IN_MAINTENANCE).count()
    
    print(f"  📦 Activos: {total_assets} total ({active_assets} activos, {maintenance_assets} en mantenimiento)")
    
    # Estadísticas de seguros
    total_policies = await InsurancePolicy.count()
    active_policies = await InsurancePolicy.find(InsurancePolicy.status == InsuranceStatus.ACTIVE).count()
    expired_policies = await InsurancePolicy.find(InsurancePolicy.status == InsuranceStatus.EXPIRED).count()
    pending_policies = await InsurancePolicy.find(InsurancePolicy.status == InsuranceStatus.PENDING).count()
    
    print(f"  🛡️ Seguros: {total_policies} pólizas ({active_policies} activas, {expired_policies} vencidas, {pending_policies} por vencer)")
    
    # Estadísticas de mantenimiento
    total_maintenance = await MaintenanceRecord.count()
    completed_maintenance = await MaintenanceRecord.find(MaintenanceRecord.status == MaintenanceStatus.COMPLETED).count()
    scheduled_maintenance = await MaintenanceRecord.find(MaintenanceRecord.status == MaintenanceStatus.SCHEDULED).count()
    in_progress_maintenance = await MaintenanceRecord.find(MaintenanceRecord.status == MaintenanceStatus.IN_PROGRESS).count()
    
    print(f"  🔧 Mantenimiento: {total_maintenance} registros ({completed_maintenance} completados, {in_progress_maintenance} en progreso, {scheduled_maintenance} programados)")

async def main():
    """Función principal"""
    print("🚀 Iniciando generación de datos mock para Logística...")
    print("=" * 60)
    
    try:
        # Inicializar base de datos
        await init_database()
        print("✅ Conexión a base de datos establecida")
        
        # Crear datos
        assets = await create_logistics_assets()
        policies = await create_insurance_policies(assets)
        maintenance_records = await create_maintenance_records(assets)
        
        # Generar estadísticas
        await generate_statistics()
        
        print("\n" + "=" * 60)
        print("🎉 ¡Datos mock generados exitosamente!")
        print("\n📋 Resumen:")
        print(f"  • {len(assets)} activos de logística")
        print(f"  • {len(policies)} pólizas de seguro")
        print(f"  • {len(maintenance_records)} registros de mantenimiento")
        print("\n🌐 Puedes verificar los datos en:")
        print("  • Frontend: Módulo de Logística")
        print("  • API: /api/v1/logistics/")
        
    except Exception as e:
        print(f"❌ Error durante la generación de datos: {e}")
        import traceback
        traceback.print_exc()

if __name__ == "__main__":
    asyncio.run(main())
