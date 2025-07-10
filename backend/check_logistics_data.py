"""
Script para verificar directamente en MongoDB si los datos existen
"""
import asyncio
from motor.motor_asyncio import AsyncIOMotorClient
from beanie import init_beanie

# Importar los modelos
from app.models.logistics_asset import LogisticsAsset, MaintenanceRecord, FuelRecord, TireRecord, LogisticsDocument
from app.models.user import User

# Configuración de la base de datos
DATABASE_URL = "mongodb://localhost:27017"
DATABASE_NAME = "erp_db"

async def check_database():
    """Verificar qué datos existen en la base de datos"""
    print("🔍 Verificando datos en MongoDB...")
    
    client = AsyncIOMotorClient(DATABASE_URL)
    database = client[DATABASE_NAME]
    
    await init_beanie(
        database=database,
        document_models=[
            LogisticsAsset, MaintenanceRecord, FuelRecord, TireRecord, LogisticsDocument, User
        ]
    )
    
    # Verificar activos de logística
    print("\n📋 Verificando LogisticsAsset...")
    assets = await LogisticsAsset.find_all().to_list()
    print(f"   Activos encontrados: {len(assets)}")
    for asset in assets:
        print(f"   - {asset.asset_code}: {asset.name} ({asset.asset_type})")
    
    # Verificar mantenimientos
    print("\n🔧 Verificando MaintenanceRecord...")
    maintenance_records = await MaintenanceRecord.find_all().to_list()
    print(f"   Registros de mantenimiento: {len(maintenance_records)}")
    
    # Verificar combustible
    print("\n⛽ Verificando FuelRecord...")
    fuel_records = await FuelRecord.find_all().to_list()
    print(f"   Registros de combustible: {len(fuel_records)}")
    
    # Verificar llantas
    print("\n🛞 Verificando TireRecord...")
    tire_records = await TireRecord.find_all().to_list()
    print(f"   Registros de llantas: {len(tire_records)}")
    
    # Verificar documentos
    print("\n📄 Verificando LogisticsDocument...")
    documents = await LogisticsDocument.find_all().to_list()
    print(f"   Documentos: {len(documents)}")
    
    # Verificar usuarios
    print("\n👤 Verificando User...")
    users = await User.find_all().to_list()
    print(f"   Usuarios: {len(users)}")
    for user in users:
        print(f"   - {user.email}: {user.full_name}")
    
    # Verificar colecciones en la base de datos
    print("\n📂 Verificando colecciones en la base de datos...")
    collections = await database.list_collection_names()
    print(f"   Colecciones encontradas: {collections}")
    
    # Verificar conteos directos en MongoDB
    print("\n🔢 Conteos directos en MongoDB...")
    for collection_name in collections:
        if collection_name.startswith('logistics') or collection_name in ['LogisticsAsset', 'MaintenanceRecord', 'FuelRecord', 'TireRecord', 'LogisticsDocument']:
            count = await database[collection_name].count_documents({})
            print(f"   - {collection_name}: {count} documentos")

async def main():
    try:
        await check_database()
    except Exception as e:
        print(f"❌ Error: {e}")
        import traceback
        traceback.print_exc()

if __name__ == "__main__":
    asyncio.run(main())
