"""
Script para generar datos de prueba para el modelo Asset
"""
import asyncio
import sys
from pathlib import Path
sys.path.append(str(Path(__file__).parent))

from app.models.asset import Asset, AssetType, AssetStatus
from app.core.database import init_db
from datetime import datetime, timedelta
import random
from faker import Faker

fake = Faker(['es_ES'])

ASSET_NAMES = {
    AssetType.TOOL: ["Taladro", "Martillo", "Destornillador", "Llave inglesa", "Sierra"],
    AssetType.EQUIPMENT: ["Compresor", "Soldadora", "Generador", "Bomba", "Motor"],
    AssetType.VEHICLE: ["Camión", "Camioneta", "Montacargas", "Motocicleta", "Automóvil"],
    AssetType.FURNITURE: ["Escritorio", "Silla", "Archivero", "Mesa", "Estantería"],
    AssetType.COMPUTER: ["Laptop", "Desktop", "Monitor", "Impresora", "Servidor"],
    AssetType.OTHER: ["Herramienta especial", "Equipo de medición", "Dispositivo", "Accesorio"]
}

BRANDS = ["HP", "Dell", "Lenovo", "Caterpillar", "Bosch", "Makita", "Toyota", "Ford", "Samsung", "Canon"]
LOCATIONS = ["Almacén A", "Almacén B", "Oficina Principal", "Taller", "Planta", "Bodega", "Sucursal Norte", "Sucursal Sur"]

async def create_assets_data():
    """Crear activos de prueba"""
    try:
        print("🔄 Iniciando creación de activos de prueba...")
        
        created_count = 0
        
        # Crear activos para cada tipo
        for asset_type in AssetType:
            for i in range(5):  # 5 activos por tipo
                asset_code = f"{asset_type.value.upper()[:3]}{str(i + 1).zfill(3)}"
                
                existing = await Asset.find_one(Asset.asset_code == asset_code)
                if not existing:
                    asset = Asset(
                        asset_code=asset_code,
                        name=f"{random.choice(ASSET_NAMES[asset_type])} {i + 1}",
                        description=fake.text(max_nb_chars=200),
                        asset_type=asset_type,
                        brand=random.choice(BRANDS),
                        model=f"Model-{random.randint(1000, 9999)}",
                        serial_number=fake.bothify(text="??-####-??"),
                        status=random.choice(list(AssetStatus)),
                        location=random.choice(LOCATIONS),
                        assigned_to=None,  # Se asignará después si es necesario
                        purchase_price=random.uniform(500, 50000),
                        purchase_date=datetime.utcnow() - timedelta(days=random.randint(30, 730)),
                        supplier=fake.company(),
                        last_maintenance=datetime.utcnow() - timedelta(days=random.randint(1, 90)) if random.choice([True, False]) else None,
                        next_maintenance=datetime.utcnow() + timedelta(days=random.randint(30, 180)) if random.choice([True, False]) else None,
                        created_at=datetime.utcnow() - timedelta(days=random.randint(1, 30))
                    )
                    await asset.insert()
                    created_count += 1
                    print(f"✅ Activo {asset_code} creado")
                else:
                    print(f"ℹ️  Activo {asset_code} ya existe")
        
        # Crear activos adicionales aleatorios
        for i in range(20):
            asset_code = f"GEN{str(i + 100).zfill(3)}"
            existing = await Asset.find_one(Asset.asset_code == asset_code)
            if not existing:
                asset_type = random.choice(list(AssetType))
                asset = Asset(
                    asset_code=asset_code,
                    name=f"{random.choice(ASSET_NAMES[asset_type])} {fake.word()}",
                    description=fake.text(max_nb_chars=200),
                    asset_type=asset_type,
                    brand=random.choice(BRANDS),
                    model=f"Model-{random.randint(1000, 9999)}",
                    serial_number=fake.bothify(text="??-####-??"),
                    status=random.choice(list(AssetStatus)),
                    location=random.choice(LOCATIONS),
                    assigned_to=None,
                    purchase_price=random.uniform(100, 100000),
                    purchase_date=datetime.utcnow() - timedelta(days=random.randint(30, 1095)),
                    supplier=fake.company(),
                    last_maintenance=datetime.utcnow() - timedelta(days=random.randint(1, 180)) if random.choice([True, False]) else None,
                    next_maintenance=datetime.utcnow() + timedelta(days=random.randint(30, 365)) if random.choice([True, False]) else None,
                    created_at=datetime.utcnow() - timedelta(days=random.randint(1, 60))
                )
                await asset.insert()
                created_count += 1
        
        print(f"✅ {created_count} activos nuevos creados")
        print("✅ Datos de activos generados exitosamente")
        
    except Exception as e:
        print(f"❌ Error creando activos: {e}")
        import traceback
        traceback.print_exc()

async def main():
    """Función principal"""
    await init_db()
    await create_assets_data()

if __name__ == "__main__":
    asyncio.run(main())
