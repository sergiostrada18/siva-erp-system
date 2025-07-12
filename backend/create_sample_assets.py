#!/usr/bin/env python3
"""
Script para crear activos de prueba con autenticación
"""

import asyncio
import sys
from datetime import datetime, timedelta
from pathlib import Path

# Agregar el directorio raíz al path
sys.path.insert(0, str(Path(__file__).parent))

from app.db.database import init_database
from app.models.asset import Asset, AssetType, AssetStatus
from app.models.user import User, UserRole
from app.core.security import get_password_hash

async def create_admin_user():
    """Crear usuario admin si no existe"""
    print("👤 Verificando usuario administrador...")
    
    # Asegurar que la base de datos esté inicializada
    await init_database()
    
    admin_user = await User.find_one({"email": "admin@erp.com"})
    
    if not admin_user:
        admin_user = User(
            email="admin@erp.com",
            full_name="Administrador SIVA ERP",
            hashed_password=get_password_hash("admin123"),
            is_active=True,
            role=UserRole.ADMIN
        )
        await admin_user.save()
        print("   ✅ Usuario admin creado: admin@erp.com / admin123")
    else:
        print("   ℹ️ Usuario admin ya existe")
    
    return admin_user

async def create_sample_assets():
    """Crear activos de prueba"""
    print("📦 Creando activos de prueba...")
    
    # La base de datos ya está inicializada en create_admin_user
    
    # Limpiar activos existentes
    await Asset.delete_all()
    
    # Activos empresariales realistas para SIVA ERP
    assets_data = [
        # EQUIPOS DE CÓMPUTO EMPRESARIALES
        {
            "asset_code": "SV-PC-001",
            "name": "Workstation Dell Precision 3660",
            "description": "Estación de trabajo para ingeniería y diseño CAD con procesador Intel i9",
            "asset_type": AssetType.COMPUTER,
            "brand": "Dell",
            "model": "Precision 3660 Tower",
            "serial_number": "DLPC3660-001-SV",
            "status": AssetStatus.IN_USE,
            "location": "Oficina Ingeniería - Estación 1",
            "purchase_price": 95000.00,
            "purchase_date": datetime.now() - timedelta(days=120),
            "supplier": "Dell Technologies México"
        },
        {
            "asset_code": "SV-LAP-001",
            "name": "Laptop MacBook Pro 16 M2",
            "description": "Laptop profesional para desarrollo de software y diseño gráfico",
            "asset_type": AssetType.COMPUTER,
            "brand": "Apple",
            "model": "MacBook Pro 16 M2 Max",
            "serial_number": "APLMBP16M2-001-SV",
            "status": AssetStatus.IN_USE,
            "location": "Oficina Desarrollo - Mesa 3",
            "purchase_price": 125000.00,
            "purchase_date": datetime.now() - timedelta(days=60),
            "supplier": "Apple México"
        },
        {
            "asset_code": "SV-PC-002",
            "name": "PC Empresarial HP EliteDesk 800",
            "description": "Computadora de escritorio para tareas administrativas y contables",
            "asset_type": AssetType.COMPUTER,
            "brand": "HP",
            "model": "EliteDesk 800 G9 SFF",
            "serial_number": "HPED800G9-002-SV",
            "status": AssetStatus.AVAILABLE,
            "location": "Almacén TI - Rack B2",
            "purchase_price": 35000.00,
            "purchase_date": datetime.now() - timedelta(days=90),
            "supplier": "HP Enterprise México"
        },
        
        # EQUIPOS DE OFICINA PROFESIONALES
        {
            "asset_code": "SV-IMP-001",
            "name": "Impresora Multifuncional Canon ImageClass",
            "description": "Impresora láser multifuncional a color para oficina con escáner y fax",
            "asset_type": AssetType.EQUIPMENT,
            "brand": "Canon",
            "model": "ImageClass MF644Cdw",
            "serial_number": "CNIC644CDW-001-SV",
            "status": AssetStatus.IN_USE,
            "location": "Área Administrativa - Centro",
            "purchase_price": 18500.00,
            "purchase_date": datetime.now() - timedelta(days=180),
            "supplier": "Canon México"
        },
        {
            "asset_code": "SV-PRJ-001",
            "name": "Proyector BenQ Business Series",
            "description": "Proyector 4K profesional para presentaciones ejecutivas y capacitaciones",
            "asset_type": AssetType.EQUIPMENT,
            "brand": "BenQ",
            "model": "MW632ST",
            "serial_number": "BNQMW632ST-001-SV",
            "status": AssetStatus.AVAILABLE,
            "location": "Sala de Juntas Ejecutiva",
            "purchase_price": 28000.00,
            "purchase_date": datetime.now() - timedelta(days=45),
            "supplier": "BenQ México"
        },
        {
            "asset_code": "SV-MON-001",
            "name": "Monitor Dell UltraSharp 32 4K",
            "description": "Monitor profesional 4K de 32 pulgadas para diseño y productividad",
            "asset_type": AssetType.EQUIPMENT,
            "brand": "Dell",
            "model": "UltraSharp U3223QE",
            "serial_number": "DLU3223QE-001-SV",
            "status": AssetStatus.IN_USE,
            "location": "Oficina Diseño - Estación Principal",
            "purchase_price": 42000.00,
            "purchase_date": datetime.now() - timedelta(days=75),
            "supplier": "Dell Technologies México"
        },
        
        # HERRAMIENTAS INDUSTRIALES PROFESIONALES
        {
            "asset_code": "SV-TAL-001",
            "name": "Taladro Industrial Hilti TE 6-A36",
            "description": "Taladro percutor inalámbrico profesional para construcción pesada",
            "asset_type": AssetType.TOOL,
            "brand": "Hilti",
            "model": "TE 6-A36",
            "serial_number": "HLTTE6A36-001-SV",
            "status": AssetStatus.IN_USE,
            "location": "Obra Constructora Los Pinos",
            "purchase_price": 15800.00,
            "purchase_date": datetime.now() - timedelta(days=210),
            "supplier": "Hilti México"
        },
        {
            "asset_code": "SV-SOL-001",
            "name": "Soldadora MIG Miller Electric Millermatic",
            "description": "Soldadora MIG profesional para trabajos de metalurgia y fabricación",
            "asset_type": AssetType.TOOL,
            "brand": "Miller Electric",
            "model": "Millermatic 211",
            "serial_number": "MLMM211-001-SV",
            "status": AssetStatus.MAINTENANCE,
            "location": "Taller de Soldadura - Bahía 2",
            "purchase_price": 65000.00,
            "purchase_date": datetime.now() - timedelta(days=450),
            "supplier": "Miller Electric México"
        },
        {
            "asset_code": "SV-COM-001",
            "name": "Compresor Atlas Copco GA22",
            "description": "Compresor de aire industrial de tornillo rotativo para taller",
            "asset_type": AssetType.TOOL,
            "brand": "Atlas Copco",
            "model": "GA22",
            "serial_number": "ACGA22-001-SV",
            "status": AssetStatus.AVAILABLE,
            "location": "Taller Mecánico - Área de Compresores",
            "purchase_price": 185000.00,
            "purchase_date": datetime.now() - timedelta(days=320),
            "supplier": "Atlas Copco México"
        },
        
        # MOBILIARIO EJECUTIVO Y PROFESIONAL
        {
            "asset_code": "SV-ESC-001",
            "name": "Escritorio Ejecutivo Steelcase Series 1",
            "description": "Escritorio ejecutivo de madera nogal con sistema de gestión de cables",
            "asset_type": AssetType.FURNITURE,
            "brand": "Steelcase",
            "model": "Series 1 Executive",
            "serial_number": "SCS1EXEC-001-SV",
            "status": AssetStatus.IN_USE,
            "location": "Oficina Dirección General",
            "purchase_price": 45000.00,
            "purchase_date": datetime.now() - timedelta(days=240),
            "supplier": "Steelcase México"
        },
        {
            "asset_code": "SV-SIL-001",
            "name": "Silla Ergonómica Herman Miller Aeron",
            "description": "Silla ergonómica de alta gama con soporte lumbar y ajustes personalizados",
            "asset_type": AssetType.FURNITURE,
            "brand": "Herman Miller",
            "model": "Aeron Chair Remastered",
            "serial_number": "HMAERON-001-SV",
            "status": AssetStatus.IN_USE,
            "location": "Oficina Gerencia de Proyectos",
            "purchase_price": 32000.00,
            "purchase_date": datetime.now() - timedelta(days=150),
            "supplier": "Herman Miller México"
        },
        {
            "asset_code": "SV-MES-001",
            "name": "Mesa de Juntas Teknion Studio",
            "description": "Mesa de juntas para 12 personas con sistema de conectividad integrado",
            "asset_type": AssetType.FURNITURE,
            "brand": "Teknion",
            "model": "Studio Conference Table",
            "serial_number": "TKSTUDIO-001-SV",
            "status": AssetStatus.AVAILABLE,
            "location": "Sala de Juntas Principal",
            "purchase_price": 85000.00,
            "purchase_date": datetime.now() - timedelta(days=180),
            "supplier": "Teknion México"
        },
        
        # VEHÍCULOS EMPRESARIALES
        {
            "asset_code": "SV-CAM-001",
            "name": "Camioneta Ford F-150 Crew Cab",
            "description": "Camioneta pickup doble cabina para transporte de personal y materiales",
            "asset_type": AssetType.VEHICLE,
            "brand": "Ford",
            "model": "F-150 Crew Cab XLT 2024",
            "serial_number": "FRDF150CC24-001-SV",
            "status": AssetStatus.IN_USE,
            "location": "Obra Residencial Valle Verde",
            "purchase_price": 750000.00,
            "purchase_date": datetime.now() - timedelta(days=90),
            "supplier": "Ford México"
        },
        {
            "asset_code": "SV-VAN-001",
            "name": "Van de Carga Nissan NV200",
            "description": "Van comercial para transporte de herramientas y materiales pequeños",
            "asset_type": AssetType.VEHICLE,
            "brand": "Nissan",
            "model": "NV200 Cargo Van",
            "serial_number": "NSNV200CV-001-SV",
            "status": AssetStatus.AVAILABLE,
            "location": "Estacionamiento Corporativo - Espacio 15",
            "purchase_price": 425000.00,
            "purchase_date": datetime.now() - timedelta(days=200),
            "supplier": "Nissan Comercial México"
        },
        {
            "asset_code": "SV-SED-001",
            "name": "Automóvil Toyota Camry Hybrid",
            "description": "Sedán ejecutivo híbrido para viajes de negocios y representación",
            "asset_type": AssetType.VEHICLE,
            "brand": "Toyota",
            "model": "Camry Hybrid XLE 2024",
            "serial_number": "TYTCAMHYB24-001-SV",
            "status": AssetStatus.IN_USE,
            "location": "Asignado a Gerencia Comercial",
            "purchase_price": 680000.00,
            "purchase_date": datetime.now() - timedelta(days=30),
            "supplier": "Toyota México"
        }
    ]
    
    assets_created = []
    
    for asset_data in assets_data:
        asset = Asset(
            asset_code=asset_data["asset_code"],
            name=asset_data["name"],
            description=asset_data["description"],
            asset_type=asset_data["asset_type"],
            brand=asset_data.get("brand"),
            model=asset_data.get("model"),
            serial_number=asset_data.get("serial_number"),
            status=asset_data["status"],
            location=asset_data["location"],
            purchase_price=asset_data["purchase_price"],
            purchase_date=asset_data["purchase_date"],
            supplier=asset_data.get("supplier")
        )
        
        await asset.save()
        assets_created.append(asset)
        print(f"   ✅ {asset.asset_code} - {asset.name}")
    
    print(f"\n📊 Resumen:")
    print(f"   📦 Total activos creados: {len(assets_created)}")
    
    # Contar por tipo
    by_type = {}
    for asset in assets_created:
        asset_type = asset.asset_type.value if hasattr(asset.asset_type, 'value') else str(asset.asset_type)
        by_type[asset_type] = by_type.get(asset_type, 0) + 1
    
    print(f"   📋 Por tipo:")
    for tipo, cantidad in by_type.items():
        print(f"      {tipo}: {cantidad}")
    
    # Contar por estado
    by_status = {}
    for asset in assets_created:
        status = asset.status.value if hasattr(asset.status, 'value') else str(asset.status)
        by_status[status] = by_status.get(status, 0) + 1
    
    print(f"   📋 Por estado:")
    for estado, cantidad in by_status.items():
        print(f"      {estado}: {cantidad}")

async def main():
    # Crear usuario admin primero
    await create_admin_user()
    
    # Crear activos de prueba
    await create_sample_assets()

if __name__ == "__main__":
    print("🚀 Creador de Activos de Prueba - SIVA ERP")
    print("=" * 50)
    asyncio.run(main())
    print("=" * 50)
    print("✅ Activos de prueba creados exitosamente!")
