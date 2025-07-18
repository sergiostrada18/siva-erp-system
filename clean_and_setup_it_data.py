#!/usr/bin/env python3
"""
Script para limpiar datos existentes del módulo IT y crear nuevos datos de prueba
que coincidan con el nuevo modelo actualizado.
"""
import asyncio
from motor.motor_asyncio import AsyncIOMotorClient
from beanie import init_beanie
from datetime import datetime, timedelta
import random

# Importar configuración y modelos
import sys
import os
sys.path.append(os.path.join(os.path.dirname(__file__), 'backend'))

from app.core.config import settings
from app.models.it_asset import ITAsset, AssetType, AssetStatus
from app.models.user import User
from app.core.security import get_password_hash

async def clean_and_setup_it_test_data():
    """Limpiar y crear datos de prueba para el módulo IT"""
    try:
        print("🔍 Conectando a MongoDB...")
        print(f"📡 URL: {settings.MONGODB_URL}")
        print(f"🏛️ Base de datos: {settings.DATABASE_NAME}")
        
        # Conectar a MongoDB
        client = AsyncIOMotorClient(settings.MONGODB_URL)
        database = client[settings.DATABASE_NAME]
        
        # Inicializar Beanie
        await init_beanie(database=database, document_models=[ITAsset, User])
        
        print("🗑️ Limpiando datos existentes del módulo IT...")
        
        # Eliminar todos los activos IT existentes
        deleted_count = await ITAsset.delete_all()
        print(f"   ✅ Eliminados {deleted_count} activos IT existentes")
        
        # Verificar que existe un usuario admin
        admin_user = await User.find_one(User.email == "admin@erp.com")
        if not admin_user:
            print("👤 Creando usuario admin...")
            admin_user = User(
                email="admin@erp.com",
                full_name="Administrador",
                hashed_password=get_password_hash("admin123"),
                is_active=True,
                is_superuser=True,
                department="Administración",
                position="Administrador del Sistema"
            )
            await admin_user.create()
            print("   ✅ Usuario admin creado")
        else:
            print("   ✅ Usuario admin ya existe")
        
        print("🏗️ Creando nuevos datos de prueba...")
        
        # Datos de prueba para activos IT
        test_assets = [
            # Computadoras
            {
                "asset_code": "CPU-001",
                "name": "Computadora de Escritorio - Oficina Principal",
                "asset_type": AssetType.COMPUTER,
                "status": AssetStatus.ACTIVE,
                "brand": "Dell",
                "model": "OptiPlex 7090",
                "serial_number": "DL123456789",
                "description": "Computadora de escritorio para trabajo de oficina",
                "location": "Oficina Principal - Piso 1",
                "department": "Administración",
                "purchase_date": datetime.now() - timedelta(days=365),
                "warranty_expiration": datetime.now() + timedelta(days=730),
                "purchase_price": 800.00,
                "supplier": "Dell Technologies",
                "invoice_number": "INV-2024-001",
                "specifications": {
                    "processor": "Intel Core i5-11500",
                    "ram": "16GB DDR4",
                    "storage": "512GB SSD",
                    "graphics": "Intel UHD Graphics"
                },
                "ip_address": "192.168.1.100",
                "mac_address": "00:1B:44:11:3A:B7",
                "is_protected_by_ups": True,
                "is_protected_by_regulator": True,
                "created_by": "admin@erp.com",
                "created_at": datetime.now(),
                "updated_at": datetime.now()
            },
            # Laptops
            {
                "asset_code": "LAP-001",
                "name": "Laptop Ejecutiva - Gerencia",
                "asset_type": AssetType.LAPTOP,
                "status": AssetStatus.ASSIGNED,
                "brand": "Lenovo",
                "model": "ThinkPad X1 Carbon",
                "serial_number": "LN987654321",
                "description": "Laptop para uso ejecutivo y reuniones",
                "location": "Oficina Gerencia",
                "department": "Gerencia",
                "purchase_date": datetime.now() - timedelta(days=180),
                "warranty_expiration": datetime.now() + timedelta(days=1095),
                "purchase_price": 1500.00,
                "supplier": "Lenovo",
                "invoice_number": "INV-2024-015",
                "specifications": {
                    "processor": "Intel Core i7-11850H",
                    "ram": "32GB DDR4",
                    "storage": "1TB SSD",
                    "screen": "14 pulgadas FHD"
                },
                "ip_address": "192.168.1.101",
                "mac_address": "00:1B:44:11:3A:B8",
                "is_protected_by_ups": False,
                "is_protected_by_regulator": False,
                "created_by": "admin@erp.com",
                "created_at": datetime.now(),
                "updated_at": datetime.now()
            },
            # Impresoras
            {
                "asset_code": "PRT-001",
                "name": "Impresora Multifuncional - Recepción",
                "asset_type": AssetType.PRINTER,
                "status": AssetStatus.ACTIVE,
                "brand": "HP",
                "model": "LaserJet Pro MFP M428",
                "serial_number": "HP445566778",
                "description": "Impresora multifuncional para uso general",
                "location": "Recepción - Planta Baja",
                "department": "Administración",
                "purchase_date": datetime.now() - timedelta(days=90),
                "warranty_expiration": datetime.now() + timedelta(days=1095),
                "purchase_price": 350.00,
                "supplier": "HP Inc.",
                "invoice_number": "INV-2024-025",
                "specifications": {
                    "type": "Láser Monocromático",
                    "functions": ["Imprimir", "Copiar", "Escanear"],
                    "speed": "38 ppm",
                    "connectivity": "USB, Ethernet, WiFi"
                },
                "ip_address": "192.168.1.150",
                "mac_address": "00:1B:44:11:3A:C5",
                "is_protected_by_ups": True,
                "is_protected_by_regulator": True,
                "created_by": "admin@erp.com",
                "created_at": datetime.now(),
                "updated_at": datetime.now()
            },
            # Cámaras de Seguridad
            {
                "asset_code": "CAM-001",
                "name": "Cámara de Seguridad - Entrada Principal",
                "asset_type": AssetType.CAMERA,
                "status": AssetStatus.ACTIVE,
                "brand": "Hikvision",
                "model": "DS-2CD2185FWD-I",
                "serial_number": "HK556677889",
                "description": "Cámara IP de seguridad para entrada principal",
                "location": "Entrada Principal - Exterior",
                "department": "Seguridad",
                "purchase_date": datetime.now() - timedelta(days=200),
                "warranty_expiration": datetime.now() + timedelta(days=1460),
                "purchase_price": 280.00,
                "supplier": "Hikvision",
                "invoice_number": "INV-2024-030",
                "specifications": {
                    "resolution": "8MP (4K)",
                    "type": "IP Dome",
                    "night_vision": "Sí - IR 30m",
                    "weatherproof": "IP67"
                },
                "ip_address": "192.168.1.200",
                "mac_address": "00:1B:44:11:3A:D1",
                "camera_settings": {
                    "recording_quality": "4K",
                    "motion_detection": True,
                    "night_mode": "Auto",
                    "recording_schedule": "24/7"
                },
                "camera_preview_url": "http://192.168.1.200/live",
                "is_protected_by_ups": True,
                "is_protected_by_regulator": True,
                "created_by": "admin@erp.com",
                "created_at": datetime.now(),
                "updated_at": datetime.now()
            },
            # Equipos de Red
            {
                "asset_code": "NET-001",
                "name": "Switch Principal - Rack de Comunicaciones",
                "asset_type": AssetType.NETWORK,
                "status": AssetStatus.ACTIVE,
                "brand": "Cisco",
                "model": "Catalyst 2960-X",
                "serial_number": "CS789123456",
                "description": "Switch principal para red corporativa",
                "location": "Cuarto de Comunicaciones",
                "department": "IT",
                "purchase_date": datetime.now() - timedelta(days=300),
                "warranty_expiration": datetime.now() + timedelta(days=1825),
                "purchase_price": 1200.00,
                "supplier": "Cisco Systems",
                "invoice_number": "INV-2024-008",
                "specifications": {
                    "ports": "48 puertos Gigabit",
                    "uplink": "4 puertos SFP+",
                    "poe": "PoE+ 740W",
                    "management": "Web, CLI, SNMP"
                },
                "ip_address": "192.168.1.1",
                "mac_address": "00:1B:44:11:3A:E5",
                "network_topology_position": "Core Switch",
                "is_protected_by_ups": True,
                "is_protected_by_regulator": True,
                "created_by": "admin@erp.com",
                "created_at": datetime.now(),
                "updated_at": datetime.now()
            },
            # Monitores
            {
                "asset_code": "MON-001",
                "name": "Monitor LED - Estación de Trabajo",
                "asset_type": AssetType.MONITOR,
                "status": AssetStatus.AVAILABLE,
                "brand": "Samsung",
                "model": "27'' Curved C27F390",
                "serial_number": "SM334455667",
                "description": "Monitor curvo para estación de trabajo",
                "location": "Almacén IT",
                "department": "IT",
                "purchase_date": datetime.now() - timedelta(days=60),
                "warranty_expiration": datetime.now() + timedelta(days=1095),
                "purchase_price": 220.00,
                "supplier": "Samsung",
                "invoice_number": "INV-2024-040",
                "specifications": {
                    "size": "27 pulgadas",
                    "resolution": "1920x1080 Full HD",
                    "panel": "VA Curvo",
                    "connections": "HDMI, VGA"
                },
                "is_protected_by_ups": False,
                "is_protected_by_regulator": True,
                "created_by": "admin@erp.com",
                "created_at": datetime.now(),
                "updated_at": datetime.now()
            },
            # UPS
            {
                "asset_code": "UPS-001",
                "name": "UPS Principal - Cuarto de Servidores",
                "asset_type": AssetType.UPS,
                "status": AssetStatus.ACTIVE,
                "brand": "APC",
                "model": "Smart-UPS 3000VA",
                "serial_number": "APC445566778",
                "description": "UPS para protección de equipos críticos",
                "location": "Cuarto de Servidores",
                "department": "IT",
                "purchase_date": datetime.now() - timedelta(days=400),
                "warranty_expiration": datetime.now() + timedelta(days=1460),
                "purchase_price": 800.00,
                "supplier": "APC by Schneider Electric",
                "invoice_number": "INV-2024-005",
                "specifications": {
                    "capacity": "3000VA/2700W",
                    "battery_backup": "Hasta 45 minutos",
                    "outlets": "8 IEC outlets",
                    "management": "SmartConnect Port"
                },
                "ip_address": "192.168.1.10",
                "mac_address": "00:1B:44:11:3A:F2",
                "is_protected_by_ups": False,  # El UPS se protege a sí mismo
                "is_protected_by_regulator": True,
                "created_by": "admin@erp.com",
                "created_at": datetime.now(),
                "updated_at": datetime.now()
            },
            # Tablet
            {
                "asset_code": "TAB-001",
                "name": "Tablet para Presentaciones - Ventas",
                "asset_type": AssetType.TABLET,
                "status": AssetStatus.ASSIGNED,
                "brand": "iPad",
                "model": "iPad Pro 12.9''",
                "serial_number": "IP998877665",
                "description": "Tablet para presentaciones y demostraciones",
                "location": "Departamento de Ventas",
                "department": "Ventas",
                "purchase_date": datetime.now() - timedelta(days=120),
                "warranty_expiration": datetime.now() + timedelta(days=365),
                "purchase_price": 1100.00,
                "supplier": "Apple",
                "invoice_number": "INV-2024-035",
                "specifications": {
                    "screen": "12.9 pulgadas Liquid Retina",
                    "storage": "256GB",
                    "connectivity": "WiFi + Cellular",
                    "accessories": "Apple Pencil, Smart Keyboard"
                },
                "is_protected_by_ups": False,
                "is_protected_by_regulator": False,
                "created_by": "admin@erp.com",
                "created_at": datetime.now(),
                "updated_at": datetime.now()
            }
        ]
        
        # Crear los activos de prueba
        created_count = 0
        for asset_data in test_assets:
            try:
                asset = ITAsset(**asset_data)
                await asset.create()
                created_count += 1
                print(f"   ✅ Creado: {asset.asset_code} - {asset.name}")
            except Exception as e:
                print(f"   ❌ Error creando {asset_data['asset_code']}: {e}")
        
        print(f"\n🎉 ¡Datos de prueba creados exitosamente!")
        print(f"   📊 Total de activos IT creados: {created_count}")
        print(f"   🔧 Tipos de activos: Computer, Laptop, Printer, Camera, Network, Monitor, UPS, Tablet")
        print(f"   📋 Estados: Active, Assigned, Available")
        
        # Estadísticas finales
        total_assets = await ITAsset.count()
        print(f"\n📈 Estadísticas finales:")
        print(f"   📦 Total de activos en la base de datos: {total_assets}")
        
        for asset_type in AssetType:
            count = await ITAsset.find(ITAsset.asset_type == asset_type).count()
            if count > 0:
                print(f"   📱 {asset_type.value.title()}: {count}")
        
        print(f"\n✅ ¡Listo! Ahora puedes ejecutar el test de integración.")
        
    except Exception as e:
        print(f"❌ Error en el proceso: {e}")
        raise

async def main():
    """Función principal"""
    await clean_and_setup_it_test_data()

if __name__ == "__main__":
    asyncio.run(main())
