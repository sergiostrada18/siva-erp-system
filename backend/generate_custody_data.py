"""
📋 REF: API_INTEGRATION_GUIDE.md - Custody Module Test Data Generation
⚠️  CRÍTICO: Script para generar datos de prueba del módulo de resguardos
"""
import asyncio
from datetime import datetime, timedelta
from beanie import init_beanie
from motor.motor_asyncio import AsyncIOMotorClient
import random

# Importar los modelos
from app.models.asset_custody import AssetCustody, CustodyStatus, CustodyType, AssetStatus
from app.models.employee import Employee
from app.models.it_asset import ITAsset
from app.models.user import User

# Configuración de la base de datos
DATABASE_URL = "mongodb://localhost:27017"
DATABASE_NAME = "erp_db"

async def init_database():
    """Inicializar la conexión a la base de datos"""
    client = AsyncIOMotorClient(DATABASE_URL)
    database = client[DATABASE_NAME]
    
    await init_beanie(
        database=database,
        document_models=[AssetCustody, Employee, ITAsset, User]
    )

async def create_custody_test_data():
    """Crear datos de prueba para el módulo de resguardos"""
    
    print("🚀 Creando datos de prueba para Resguardos...")
    
    # Limpiar datos existentes
    await AssetCustody.delete_all()
    print("✅ Datos de resguardos existentes eliminados")
    
    # Obtener empleados existentes
    employees = await Employee.find_all().to_list()
    if not employees:
        print("❌ No se encontraron empleados. Creando empleados de prueba...")
        # Crear empleados de prueba
        for i in range(1, 11):
            employee = Employee(
                employee_id=f"EMP{i:03d}",
                first_name=f"Empleado{i}",
                last_name=f"Apellido{i}",
                full_name=f"Empleado{i} Apellido{i}",
                email=f"empleado{i:03d}@empresa.com",
                phone=f"555-{i:04d}",
                department=["IT", "HR", "Logistics", "Finance"][i % 4],
                position=["Analyst", "Manager", "Specialist", "Coordinator"][i % 4],
                hire_date=datetime.now() - timedelta(days=i*30),
                salary=30000 + (i * 2000),
                status="active"
            )
            await employee.insert()
        
        employees = await Employee.find_all().to_list()
        print(f"✅ {len(employees)} empleados creados")
    
    # Obtener activos existentes
    assets = await ITAsset.find_all().to_list()
    if not assets:
        print("❌ No se encontraron activos. Creando activos de prueba...")
        # Crear activos de prueba
        asset_types = ["laptop", "desktop", "monitor", "printer", "phone", "tablet"]
        brands = ["Dell", "HP", "Lenovo", "Apple", "Samsung", "Canon"]
        
        for i in range(1, 31):
            asset = ITAsset(
                asset_code=f"IT{i:03d}",
                name=f"Equipo IT {i}",
                category=asset_types[i % len(asset_types)],
                brand=brands[i % len(brands)],
                model=f"Model-{i}",
                serial_number=f"SN{i:010d}",
                purchase_date=datetime.now() - timedelta(days=i*10),
                purchase_price=500 + (i * 50),
                warranty_expiry=datetime.now() + timedelta(days=365),
                status="active",
                location="Office"
            )
            await asset.insert()
        
        assets = await ITAsset.find_all().to_list()
        print(f"✅ {len(assets)} activos creados")
    
    # Crear resguardos de prueba
    custody_data = []
    
    for i in range(1, 21):  # 20 resguardos
        employee = random.choice(employees)
        
        # Seleccionar 1-3 activos aleatorios para este resguardo
        num_assets = random.randint(1, 3)
        selected_assets = random.sample(assets, num_assets)
        
        # Crear detalles de activos
        assets_detail = []
        asset_codes = []
        
        for asset in selected_assets:
            # Determinar estado del activo
            if i % 10 == 0:  # 10% devuelto
                asset_status = AssetStatus.RETURNED
                returned_date = datetime.now() - timedelta(days=random.randint(1, 30))
                return_notes = f"Devuelto en buen estado - {datetime.now().strftime('%Y-%m-%d')}"
            elif i % 15 == 0:  # ~7% perdido
                asset_status = AssetStatus.LOST
                returned_date = None
                return_notes = "Reportado como perdido"
            elif i % 20 == 0:  # 5% dañado
                asset_status = AssetStatus.DAMAGED
                returned_date = None
                return_notes = "Reportado como dañado"
            else:
                asset_status = AssetStatus.ACTIVE
                returned_date = None
                return_notes = None
            
            asset_detail = {
                "asset_code": asset.asset_code,
                "asset_name": asset.name,
                "asset_type": asset.category,
                "asset_description": f"{asset.brand} {asset.model}",
                "status": asset_status,
                "returned_date": returned_date,
                "return_notes": return_notes
            }
            assets_detail.append(asset_detail)
            
            # Solo agregar a asset_codes si está activo
            if asset_status == AssetStatus.ACTIVE:
                asset_codes.append(asset.asset_code)
        
        # Determinar estado del resguardo
        if not asset_codes:  # No hay activos activos
            custody_status = CustodyStatus.RETURNED
        else:
            custody_status = CustodyStatus.ACTIVE
        
        # Crear el resguardo
        custody = AssetCustody(
            custody_id=f"CUS{i:06d}",
            employee_id=employee.employee_id,
            asset_codes=asset_codes,
            assets_detail=assets_detail,
            custody_type=random.choice(list(CustodyType)),
            status=custody_status,
            assignment_date=datetime.now() - timedelta(days=random.randint(1, 365)),
            created_by="admin",
            notes=f"Resguardo {i} - Notas adicionales sobre la asignación",
            location="Office Main Floor"
        )
        
        custody_data.append(custody)
    
    # Insertar los resguardos
    await AssetCustody.insert_many(custody_data)
    print(f"✅ {len(custody_data)} resguardos creados correctamente")
    
    # Mostrar estadísticas
    total_custody = await AssetCustody.count()
    active_custody = await AssetCustody.find({"status": CustodyStatus.ACTIVE}).count()
    returned_custody = await AssetCustody.find({"status": CustodyStatus.RETURNED}).count()
    
    print(f"\n📊 Estadísticas de resguardos:")
    print(f"   Total: {total_custody}")
    print(f"   Activos: {active_custody}")
    print(f"   Devueltos: {returned_custody}")
    
    print("✅ Datos de prueba para Resguardos creados exitosamente")

async def main():
    """Función principal"""
    await init_database()
    await create_custody_test_data()

if __name__ == "__main__":
    asyncio.run(main())
