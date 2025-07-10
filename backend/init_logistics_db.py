"""
Script para inicializar la base de datos con el módulo de logística
"""
import asyncio
from beanie import init_beanie
from motor.motor_asyncio import AsyncIOMotorClient

# Importar modelos
from app.models.logistics_asset import LogisticsAsset, MaintenanceRecord, FuelRecord, TireRecord, LogisticsDocument
from app.models.user import User
from app.models.asset import Asset
from app.models.it_asset import ITAsset

# Configuración de base de datos
DATABASE_URL = "mongodb://localhost:27017"
DATABASE_NAME = "erp_database"

async def init_database():
    """Inicializar la base de datos con los modelos de logística"""
    print("🔄 Inicializando base de datos con módulo de logística...")
    
    client = AsyncIOMotorClient(DATABASE_URL)
    database = client[DATABASE_NAME]
    
    # Inicializar Beanie con todos los modelos
    await init_beanie(
        database=database,
        document_models=[
            # Modelos de logística
            LogisticsAsset, 
            MaintenanceRecord, 
            FuelRecord, 
            TireRecord, 
            LogisticsDocument,
            # Modelos existentes
            User,
            Asset,
            ITAsset
        ]
    )
    
    print("✅ Base de datos inicializada correctamente")
    print("📋 Modelos registrados:")
    print("  - LogisticsAsset (activos de logística)")
    print("  - MaintenanceRecord (registros de mantenimiento)")
    print("  - FuelRecord (registros de combustible)")
    print("  - TireRecord (registros de llantas)")
    print("  - LogisticsDocument (documentos de logística)")
    
    # Verificar conexión
    try:
        # Contar documentos existentes
        assets_count = await LogisticsAsset.count()
        maintenance_count = await MaintenanceRecord.count()
        fuel_count = await FuelRecord.count()
        tire_count = await TireRecord.count()
        docs_count = await LogisticsDocument.count()
        
        print(f"\n📊 Estado actual de la base de datos:")
        print(f"  - Activos de logística: {assets_count}")
        print(f"  - Registros de mantenimiento: {maintenance_count}")
        print(f"  - Registros de combustible: {fuel_count}")
        print(f"  - Registros de llantas: {tire_count}")
        print(f"  - Documentos: {docs_count}")
        
        return True
        
    except Exception as e:
        print(f"❌ Error al verificar la base de datos: {e}")
        return False

async def main():
    """Función principal"""
    try:
        success = await init_database()
        if success:
            print("\n🎉 ¡Base de datos lista para usar el módulo de logística!")
            print("\n📝 Próximos pasos:")
            print("  1. Ejecutar: python create_logistics_test_data.py")
            print("  2. Iniciar servidor: uvicorn app.main:app --reload")
            print("  3. Probar endpoints: python test_logistics_module.py")
        else:
            print("\n❌ Error al inicializar la base de datos")
    except Exception as e:
        print(f"\n❌ Error: {e}")
        import traceback
        traceback.print_exc()

if __name__ == "__main__":
    asyncio.run(main())
