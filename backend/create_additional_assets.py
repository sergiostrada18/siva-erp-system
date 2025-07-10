#!/usr/bin/env python3
"""
Script para agregar activos adicionales disponibles a la base de datos
"""
import asyncio
import sys
import os
from datetime import datetime

# Agregar el directorio padre al path para importar los módulos
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.db.database import init_database
from app.models.asset import Asset

async def create_additional_assets():
    """Crear activos adicionales disponibles para pruebas de resguardo"""
    
    # Inicializar la base de datos
    await init_database()
    
    # Lista de activos adicionales para crear
    additional_assets = [
        {
            "asset_code": "HER-001",
            "name": "Taladro Inalámbrico Dewalt",
            "description": "Taladro inalámbrico 20V con batería de litio",
            "asset_type": "herramienta",
            "category": "Herramientas Eléctricas",
            "brand": "Dewalt",
            "model": "DCD771C2",
            "serial_number": "DW20241001",
            "purchase_date": "2024-01-15",
            "purchase_price": 3500.0,
            "supplier": "Ferretería Industrial",
            "location": "Almacén Principal",
            "status": "disponible"
        },
        {
            "asset_code": "HER-002", 
            "name": "Sierra Circular Makita",
            "description": "Sierra circular 7-1/4 pulgadas",
            "asset_type": "herramienta",
            "category": "Herramientas Eléctricas",
            "brand": "Makita",
            "model": "5007MG",
            "serial_number": "MK20241002",
            "purchase_date": "2024-02-10",
            "purchase_price": 4200.0,
            "supplier": "Ferretería Industrial",
            "location": "Almacén Principal",
            "status": "disponible"
        },
        {
            "asset_code": "HER-003",
            "name": "Multímetro Digital Fluke",
            "description": "Multímetro digital de precisión",
            "asset_type": "herramienta",
            "category": "Instrumentos de Medición",
            "brand": "Fluke",
            "model": "117",
            "serial_number": "FL20241003",
            "purchase_date": "2024-01-20",
            "purchase_price": 2800.0,
            "supplier": "Equipos Eléctricos SA",
            "location": "Almacén Principal",
            "status": "disponible"
        },
        {
            "asset_code": "EQU-006",
            "name": "Soldadora Inverter Miller",
            "description": "Soldadora inverter 200A con accesorios",
            "asset_type": "equipo",
            "category": "Equipos de Soldadura",
            "brand": "Miller",
            "model": "Maxstar 200",
            "serial_number": "MI20241004",
            "purchase_date": "2024-03-05",
            "purchase_price": 15000.0,
            "supplier": "Soldaduras Industriales",
            "location": "Taller de Soldadura",
            "status": "disponible"
        },
        {
            "asset_code": "COM-006",
            "name": "Laptop Dell Latitude",
            "description": "Laptop Dell Latitude 5520 i7 16GB RAM",
            "asset_type": "equipo_computo",
            "category": "Computadoras Portátiles",
            "brand": "Dell",
            "model": "Latitude 5520",
            "serial_number": "DL20241005",
            "purchase_date": "2024-02-28",
            "purchase_price": 25000.0,
            "supplier": "Tecnología Empresarial",
            "location": "Almacén TI",
            "status": "disponible"
        },
        {
            "asset_code": "COM-007",
            "name": "Monitor Samsung 27 pulgadas",
            "description": "Monitor Samsung 27 pulgadas 4K UHD",
            "asset_type": "equipo_computo",
            "category": "Monitores",
            "brand": "Samsung",
            "model": "UR55",
            "serial_number": "SM20241006",
            "purchase_date": "2024-03-10",
            "purchase_price": 8500.0,
            "supplier": "Tecnología Empresarial",
            "location": "Almacén TI",
            "status": "disponible"
        },
        {
            "asset_code": "MOB-006",
            "name": "Escritorio Ejecutivo",
            "description": "Escritorio ejecutivo de madera con cajones",
            "asset_type": "mobiliario",
            "category": "Mobiliario de Oficina",
            "brand": "Muebles Modernos",
            "model": "EJ-120",
            "serial_number": "MM20241007",
            "purchase_date": "2024-01-25",
            "purchase_price": 12000.0,
            "supplier": "Muebles y Oficinas SA",
            "location": "Almacén General",
            "status": "disponible"
        },
        {
            "asset_code": "VEH-003",
            "name": "Montacargas Toyota",
            "description": "Montacargas Toyota 2.5 toneladas gas LP",
            "asset_type": "vehiculo",
            "category": "Equipo de Manejo de Materiales",
            "brand": "Toyota",
            "model": "8FGU25",
            "serial_number": "TY20241008",
            "purchase_date": "2024-04-15",
            "purchase_price": 350000.0,
            "supplier": "Equipos Industriales México",
            "location": "Almacén Principal",
            "status": "disponible"
        },
        {
            "asset_code": "HER-004",
            "name": "Juego de Llaves Combinadas",
            "description": "Juego de llaves combinadas métricas 8-24mm",
            "asset_type": "herramienta",
            "category": "Herramientas Manuales",
            "brand": "Truper",
            "model": "JLC-M15",
            "serial_number": "TR20241009",
            "purchase_date": "2024-02-05",
            "purchase_price": 850.0,
            "supplier": "Ferretería Industrial",
            "location": "Almacén Principal",
            "status": "disponible"
        },
        {
            "asset_code": "HER-005",
            "name": "Compresor de Aire",
            "description": "Compresor de aire 50L 2HP monofásico",
            "asset_type": "equipo",
            "category": "Equipos Neumáticos",
            "brand": "Campbell Hausfeld",
            "model": "VT6271",
            "serial_number": "CH20241010",
            "purchase_date": "2024-03-20",
            "purchase_price": 8900.0,
            "supplier": "Equipos Neumáticos SA",
            "location": "Taller Mecánico",
            "status": "disponible"
        }
    ]
    
    created_count = 0
    
    for asset_data in additional_assets:
        try:
            # Verificar si el activo ya existe
            existing_asset = await Asset.find_one(Asset.asset_code == asset_data["asset_code"])
            if existing_asset:
                print(f"❌ Activo {asset_data['asset_code']} ya existe, saltando...")
                continue
            
            # Crear el nuevo activo
            asset = Asset(
                asset_code=asset_data["asset_code"],
                name=asset_data["name"],
                description=asset_data["description"],
                asset_type=asset_data["asset_type"],
                category=asset_data["category"],
                brand=asset_data["brand"],
                model=asset_data["model"],
                serial_number=asset_data["serial_number"],
                purchase_date=datetime.strptime(asset_data["purchase_date"], "%Y-%m-%d"),
                purchase_price=asset_data["purchase_price"],
                supplier=asset_data["supplier"],
                location=asset_data["location"],
                status=asset_data["status"],
                condition="excelente",
                warranty_expiry=None,
                assigned_to=None,
                notes="Activo agregado para pruebas de resguardo",
                created_at=datetime.utcnow(),
                updated_at=datetime.utcnow()
            )
            
            await asset.insert()
            created_count += 1
            print(f"✅ Creado activo: {asset_data['asset_code']} - {asset_data['name']}")
            
        except Exception as e:
            print(f"❌ Error creando activo {asset_data['asset_code']}: {str(e)}")
    
    print(f"\n🎉 Proceso completado: {created_count} activos creados exitosamente")
    
    # Mostrar resumen de activos disponibles
    available_assets = await Asset.find(Asset.status == "disponible").to_list()
    print(f"\n📊 Total de activos disponibles: {len(available_assets)}")
    
    print("\n🔧 Activos disponibles por tipo:")
    types_count = {}
    for asset in available_assets:
        asset_type = asset.asset_type
        types_count[asset_type] = types_count.get(asset_type, 0) + 1
    
    for asset_type, count in types_count.items():
        print(f"   • {asset_type}: {count}")

if __name__ == "__main__":
    print("🚀 Iniciando creación de activos adicionales...")
    asyncio.run(create_additional_assets())
    print("✨ Proceso terminado!")
