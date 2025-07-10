"""
Script para generar datos de prueba para el modelo LogisticsAsset
"""
import asyncio
import sys
from pathlib import Path
sys.path.append(str(Path(__file__).parent))

from app.models.logistics_asset import LogisticsAsset, LogisticsAssetType, LogisticsAssetStatus, FuelType
from app.core.database import init_db
from datetime import datetime, timedelta
import random
from faker import Faker

fake = Faker(['es_ES'])

ASSET_NAMES = {
    LogisticsAssetType.VEHICLE: ["Camión", "Camioneta", "Automóvil", "Motocicleta", "Autobús"],
    LogisticsAssetType.VESSEL: ["Lancha", "Bote", "Yate", "Embarcación menor"],
    LogisticsAssetType.AIR_CONDITIONER: ["Aire Acondicionado Central", "Minisplit", "Aire Portátil"],
    LogisticsAssetType.WELDING_MACHINE: ["Soldadora Eléctrica", "Soldadora MIG", "Soldadora TIG"],
    LogisticsAssetType.GENERATOR: ["Generador Diésel", "Generador Gasolina", "Generador Eléctrico"],
    LogisticsAssetType.COMPRESSOR: ["Compresor de Aire", "Compresor Industrial", "Compresor Portátil"],
    LogisticsAssetType.CRANE: ["Grúa Móvil", "Grúa Torre", "Grúa Telescópica"],
    LogisticsAssetType.FORKLIFT: ["Montacargas Eléctrico", "Montacargas Diésel", "Montacargas Manual"],
    LogisticsAssetType.CONSTRUCTION_EQUIPMENT: ["Excavadora", "Bulldozer", "Retroexcavadora"],
    LogisticsAssetType.TOOL: ["Herramienta Especializada", "Equipo de Medición", "Herramienta Eléctrica"],
    LogisticsAssetType.OTHER: ["Equipo Especial", "Dispositivo", "Accesorio"]
}

BRANDS = ["Caterpillar", "Komatsu", "Volvo", "Toyota", "Ford", "Chevrolet", "John Deere", "Hitachi", "Liebherr", "JCB"]
LOCATIONS = ["Almacén Central", "Taller Mecánico", "Patio Principal", "Bodega Norte", "Bodega Sur", "Área de Servicios", "Zona Industrial"]

async def create_logistics_assets_data():
    """Crear activos de logística de prueba"""
    try:
        print("🔄 Iniciando creación de activos de logística de prueba...")
        
        created_count = 0
        
        # Crear activos para cada tipo
        for asset_type in LogisticsAssetType:
            for i in range(3):  # 3 activos por tipo
                asset_code = f"LOG-{asset_type.value.upper()[:3]}-{str(i + 1).zfill(3)}"
                
                existing = await LogisticsAsset.find_one(LogisticsAsset.asset_code == asset_code)
                if not existing:
                    # Crear especificaciones según el tipo
                    specs = {}
                    if asset_type == LogisticsAssetType.VEHICLE:
                        specs = {
                            "engine_type": random.choice(["Gasolina", "Diésel", "Híbrido"]),
                            "capacity": f"{random.randint(1, 5)} toneladas",
                            "year": random.randint(2015, 2024),
                            "license_plate": fake.license_plate()
                        }
                    elif asset_type == LogisticsAssetType.GENERATOR:
                        specs = {
                            "power": f"{random.randint(5, 100)} KW",
                            "fuel_type": random.choice(["Diésel", "Gasolina", "Gas"]),
                            "voltage": random.choice(["110V", "220V", "440V"])
                        }
                    elif asset_type == LogisticsAssetType.COMPRESSOR:
                        specs = {
                            "pressure": f"{random.randint(100, 300)} PSI",
                            "tank_capacity": f"{random.randint(20, 100)} galones",
                            "power": f"{random.randint(1, 10)} HP"
                        }
                    
                    asset = LogisticsAsset(
                        asset_code=asset_code,
                        name=f"{random.choice(ASSET_NAMES[asset_type])} {i + 1}",
                        description=fake.text(max_nb_chars=200),
                        asset_type=asset_type,
                        brand=random.choice(BRANDS),
                        model=f"Model-{random.randint(1000, 9999)}",
                        serial_number=fake.bothify(text="??-####-??"),
                        status=random.choice(list(LogisticsAssetStatus)),
                        location=random.choice(LOCATIONS),
                        assigned_to=None,
                        purchase_price=random.uniform(10000, 500000),
                        purchase_date=datetime.utcnow() - timedelta(days=random.randint(30, 1095)),
                        warranty_expiry=datetime.utcnow() + timedelta(days=random.randint(30, 1095)),
                        fuel_type=random.choice(list(FuelType)),
                        fuel_capacity=random.uniform(20, 200),
                        current_fuel_level=random.uniform(0, 100),
                        mileage=random.randint(0, 100000),
                        last_service_date=datetime.utcnow() - timedelta(days=random.randint(1, 90)),
                        next_service_date=datetime.utcnow() + timedelta(days=random.randint(30, 180)),
                        insurance_policy=fake.bothify(text="POL-####-??"),
                        insurance_expiry=datetime.utcnow() + timedelta(days=random.randint(30, 365)),
                        specs=specs,
                        maintenance_history=[],
                        fuel_history=[],
                        created_at=datetime.utcnow() - timedelta(days=random.randint(1, 30))
                    )
                    await asset.insert()
                    created_count += 1
                    print(f"✅ Activo logística {asset_code} creado")
                else:
                    print(f"ℹ️  Activo logística {asset_code} ya existe")
        
        # Crear activos adicionales aleatorios
        for i in range(20):
            asset_code = f"LOG-GEN-{str(i + 100).zfill(3)}"
            existing = await LogisticsAsset.find_one(LogisticsAsset.asset_code == asset_code)
            if not existing:
                asset_type = random.choice(list(LogisticsAssetType))
                asset = LogisticsAsset(
                    asset_code=asset_code,
                    name=f"{random.choice(ASSET_NAMES[asset_type])} {fake.word()}",
                    description=fake.text(max_nb_chars=200),
                    asset_type=asset_type,
                    brand=random.choice(BRANDS),
                    model=f"Model-{random.randint(1000, 9999)}",
                    serial_number=fake.bothify(text="??-####-??"),
                    status=random.choice(list(LogisticsAssetStatus)),
                    location=random.choice(LOCATIONS),
                    assigned_to=None,
                    purchase_price=random.uniform(5000, 1000000),
                    purchase_date=datetime.utcnow() - timedelta(days=random.randint(30, 1825)),
                    warranty_expiry=datetime.utcnow() + timedelta(days=random.randint(30, 1095)),
                    fuel_type=random.choice(list(FuelType)),
                    fuel_capacity=random.uniform(10, 300),
                    current_fuel_level=random.uniform(0, 100),
                    mileage=random.randint(0, 200000),
                    last_service_date=datetime.utcnow() - timedelta(days=random.randint(1, 180)),
                    next_service_date=datetime.utcnow() + timedelta(days=random.randint(30, 365)),
                    insurance_policy=fake.bothify(text="POL-####-??"),
                    insurance_expiry=datetime.utcnow() + timedelta(days=random.randint(30, 730)),
                    specs={},
                    maintenance_history=[],
                    fuel_history=[],
                    created_at=datetime.utcnow() - timedelta(days=random.randint(1, 90))
                )
                await asset.insert()
                created_count += 1
        
        print(f"✅ {created_count} activos de logística nuevos creados")
        print("✅ Datos de activos de logística generados exitosamente")
        
    except Exception as e:
        print(f"❌ Error creando activos de logística: {e}")
        import traceback
        traceback.print_exc()

async def main():
    """Función principal"""
    await init_db()
    await create_logistics_assets_data()

if __name__ == "__main__":
    asyncio.run(main())
