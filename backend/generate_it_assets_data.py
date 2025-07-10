"""
Script para generar datos de prueba para el modelo ITAsset
"""
import asyncio
import sys
from pathlib import Path
sys.path.append(str(Path(__file__).parent))

from app.models.it_asset import ITAsset, AssetStatus, AssetType, Priority
from app.core.database import init_db
from datetime import datetime, timedelta
import random
from faker import Faker

fake = Faker(['es_ES'])

ASSET_NAMES = {
    AssetType.CAMERA: ["Cámara IP", "Cámara Analógica", "Cámara Domo", "Cámara Bullet"],
    AssetType.PRINTER: ["Impresora Láser", "Impresora Inkjet", "Impresora Multifuncional"],
    AssetType.COMPUTER: ["PC Desktop", "Workstation", "All-in-One"],
    AssetType.LAPTOP: ["Laptop Ejecutivo", "Laptop Corporativo", "Ultrabook"],
    AssetType.IP_PHONE: ["Teléfono IP", "Teléfono VoIP", "Teléfono Cisco"],
    AssetType.ROUTER: ["Router Cisco", "Router TP-Link", "Router Ubiquiti"],
    AssetType.SWITCH: ["Switch 24 puertos", "Switch 48 puertos", "Switch Gigabit"],
    AssetType.FIREWALL: ["Firewall Fortigate", "Firewall SonicWall", "Firewall Palo Alto"],
    AssetType.ACCESS_POINT: ["Access Point Ubiquiti", "Access Point Cisco", "Access Point TP-Link"],
    AssetType.MONITOR: ["Monitor 24\"", "Monitor 27\"", "Monitor 32\""],
    AssetType.TV: ["TV 55\"", "TV 65\"", "Smart TV"],
    AssetType.KEYBOARD: ["Teclado Mecánico", "Teclado Inalámbrico", "Teclado Ergonómico"],
    AssetType.MOUSE: ["Mouse Inalámbrico", "Mouse Ergonómico", "Mouse Gaming"],
    AssetType.STORAGE: ["Disco Duro", "SSD", "USB Drive"],
    AssetType.RAM: ["RAM 8GB", "RAM 16GB", "RAM 32GB"],
    AssetType.PROCESSOR: ["Intel i5", "Intel i7", "AMD Ryzen"],
    AssetType.POWER_SUPPLY: ["Fuente 500W", "Fuente 650W", "Fuente 750W"],
    AssetType.CHARGER: ["Cargador Laptop", "Cargador Universal", "Cargador USB-C"],
    AssetType.USB_DEVICE: ["USB Hub", "USB Adapter", "USB Drive"],
    AssetType.CONSUMABLE: ["Cartucho Tinta", "Toner", "Papel"],
    AssetType.OTHER: ["Dispositivo Especial", "Accesorio", "Herramienta"]
}

BRANDS = ["HP", "Dell", "Lenovo", "Cisco", "Ubiquiti", "TP-Link", "Canon", "Epson", "Samsung", "LG"]
LOCATIONS = ["Oficina Principal", "Piso 1", "Piso 2", "Piso 3", "Datacenter", "Almacén IT", "Recepción", "Sala de Juntas"]

async def create_it_assets_data():
    """Crear activos de IT de prueba"""
    try:
        print("🔄 Iniciando creación de activos de IT de prueba...")
        
        created_count = 0
        
        # Crear activos para cada tipo
        for asset_type in AssetType:
            for i in range(3):  # 3 activos por tipo
                asset_code = f"IT-{asset_type.value.upper()[:3]}-{str(i + 1).zfill(3)}"
                
                existing = await ITAsset.find_one(ITAsset.asset_code == asset_code)
                if not existing:
                    # Crear especificaciones básicas según el tipo
                    specs = {}
                    if asset_type == AssetType.CAMERA:
                        specs = {
                            "camera_type": random.choice(["IP", "Analógica"]),
                            "ip_address": fake.ipv4() if random.choice([True, False]) else None
                        }
                    elif asset_type == AssetType.COMPUTER:
                        specs = {
                            "cpu": random.choice(["Intel i5", "Intel i7", "AMD Ryzen 5"]),
                            "ram": random.choice(["8GB", "16GB", "32GB"]),
                            "storage": random.choice(["500GB SSD", "1TB HDD", "256GB SSD"])
                        }
                    elif asset_type == AssetType.LAPTOP:
                        specs = {
                            "cpu": random.choice(["Intel i5", "Intel i7", "AMD Ryzen 7"]),
                            "ram": random.choice(["8GB", "16GB", "32GB"]),
                            "storage": random.choice(["256GB SSD", "512GB SSD", "1TB SSD"]),
                            "screen_size": random.choice(["13.3\"", "15.6\"", "17.3\""])
                        }
                    elif asset_type == AssetType.PRINTER:
                        specs = {
                            "printer_type": random.choice(["Láser", "Inkjet", "Multifuncional"]),
                            "color": random.choice([True, False]),
                            "network": random.choice([True, False])
                        }
                    
                    asset = ITAsset(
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
                        purchase_price=random.uniform(100, 10000),
                        purchase_date=datetime.utcnow() - timedelta(days=random.randint(30, 730)),
                        warranty_expiry=datetime.utcnow() + timedelta(days=random.randint(30, 730)),
                        specs=specs,
                        network_config={
                            "ip_address": fake.ipv4() if random.choice([True, False]) else None,
                            "mac_address": fake.mac_address() if random.choice([True, False]) else None,
                            "hostname": fake.hostname() if random.choice([True, False]) else None
                        },
                        software_installed=[],
                        maintenance_history=[],
                        created_at=datetime.utcnow() - timedelta(days=random.randint(1, 30))
                    )
                    await asset.insert()
                    created_count += 1
                    print(f"✅ Activo IT {asset_code} creado")
                else:
                    print(f"ℹ️  Activo IT {asset_code} ya existe")
        
        # Crear activos adicionales aleatorios
        for i in range(15):
            asset_code = f"IT-GEN-{str(i + 100).zfill(3)}"
            existing = await ITAsset.find_one(ITAsset.asset_code == asset_code)
            if not existing:
                asset_type = random.choice(list(AssetType))
                asset = ITAsset(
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
                    purchase_price=random.uniform(50, 15000),
                    purchase_date=datetime.utcnow() - timedelta(days=random.randint(30, 1095)),
                    warranty_expiry=datetime.utcnow() + timedelta(days=random.randint(30, 1095)),
                    specs={},
                    network_config={},
                    software_installed=[],
                    maintenance_history=[],
                    created_at=datetime.utcnow() - timedelta(days=random.randint(1, 60))
                )
                await asset.insert()
                created_count += 1
        
        print(f"✅ {created_count} activos de IT nuevos creados")
        print("✅ Datos de activos de IT generados exitosamente")
        
    except Exception as e:
        print(f"❌ Error creando activos de IT: {e}")
        import traceback
        traceback.print_exc()

async def main():
    """Función principal"""
    await init_db()
    await create_it_assets_data()

if __name__ == "__main__":
    asyncio.run(main())
