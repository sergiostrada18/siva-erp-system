#!/usr/bin/env python3
"""
Script para verificar las bases de datos disponibles y sus datos
"""
import asyncio
import sys
from pathlib import Path

# Add the backend directory to the path
sys.path.append(str(Path(__file__).parent))

import motor.motor_asyncio
from beanie import init_beanie

# Configuraciones de base de datos
DB_CONFIGS = {
    "LOCAL": {
        "url": "mongodb://localhost:27017",
        "name": "erp_db",
        "description": "Base de datos local (desde .env)"
    },
    "CLOUD": {
        "url": "mongodb+srv://sergiostrada18:7HaqV8DUp0m9obyd@employee-cluster.9f9vbgs.mongodb.net/?retryWrites=true&w=majority&appName=employee-cluster",
        "name": "siva_erp_db", 
        "description": "Base de datos en la nube (desde config.py)"
    }
}

async def check_database(config_name, config):
    """Verificar una base de datos específica"""
    print(f"\n🔍 VERIFICANDO: {config_name}")
    print(f"📍 Descripción: {config['description']}")
    print(f"🌐 URL: {config['url']}")
    print(f"🏢 Database: {config['name']}")
    
    try:
        # Conectar a la base de datos
        client = motor.motor_asyncio.AsyncIOMotorClient(config['url'])
        database = client[config['name']]
        
        # Verificar conexión
        await client.admin.command('ping')
        print("✅ Conexión exitosa")
        
        # Listar colecciones
        collections = await database.list_collection_names()
        print(f"📊 Colecciones encontradas: {len(collections)}")
        
        if collections:
            print("📋 Lista de colecciones:")
            for collection in sorted(collections):
                try:
                    count = await database[collection].count_documents({})
                    print(f"   • {collection}: {count} documentos")
                except Exception as e:
                    print(f"   • {collection}: Error al contar - {e}")
        else:
            print("   📭 No hay colecciones")
            
        # Verificar usuarios específicamente
        if 'users' in collections:
            users_count = await database.users.count_documents({})
            print(f"👥 Usuarios encontrados: {users_count}")
            
            if users_count > 0:
                sample_user = await database.users.find_one({})
                print(f"👤 Usuario ejemplo: {sample_user.get('email', 'N/A') if sample_user else 'N/A'}")
        
        # Verificar empleados
        if 'employees' in collections:
            employees_count = await database.employees.count_documents({})
            print(f"👷 Empleados encontrados: {employees_count}")
            
        # Verificar activos
        if 'assets' in collections:
            assets_count = await database.assets.count_documents({})
            print(f"🏭 Activos encontrados: {assets_count}")
            
        # Verificar activos de logística
        if 'logistics_assets' in collections:
            logistics_count = await database.logistics_assets.count_documents({})
            print(f"🚛 Activos de logística: {logistics_count}")
            
        await client.close()
        return True
        
    except Exception as e:
        print(f"❌ Error de conexión: {e}")
        return False

async def main():
    """Función principal"""
    print("🔍 VERIFICADOR DE BASES DE DATOS - SIVA ERP")
    print("=" * 50)
    
    results = {}
    for config_name, config in DB_CONFIGS.items():
        results[config_name] = await check_database(config_name, config)
        print("-" * 50)
    
    print("\n📊 RESUMEN:")
    print("=" * 30)
    for config_name, success in results.items():
        status = "✅ CONECTADA" if success else "❌ ERROR"
        print(f"{config_name}: {status}")
    
    print("\n💡 RECOMENDACIÓN:")
    if results.get("LOCAL") and results.get("CLOUD"):
        print("Ambas bases de datos están disponibles.")
        print("Verifica cuál tiene los datos que necesitas.")
    elif results.get("LOCAL"):
        print("Solo la base de datos LOCAL está disponible.")
        print("Asegúrate de que MongoDB esté corriendo localmente.")
    elif results.get("CLOUD"):
        print("Solo la base de datos CLOUD está disponible.")
        print("Considera eliminar el archivo .env para usar la configuración de la nube.")
    else:
        print("No se pudo conectar a ninguna base de datos.")

if __name__ == "__main__":
    asyncio.run(main())
