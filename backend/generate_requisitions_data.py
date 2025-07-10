"""
📋 REF: API_INTEGRATION_GUIDE.md - Requisitions Module Test Data Generation
⚠️  CRÍTICO: Script para generar datos de prueba del módulo de requisiciones
"""
import asyncio
from datetime import datetime, timedelta
from beanie import init_beanie
from motor.motor_asyncio import AsyncIOMotorClient
import random

# Importar los modelos
from app.models.requisition import Requisition, RequisitionStatus, Priority, RequisitionItem
from app.models.employee import Employee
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
        document_models=[Requisition, Employee, User]
    )

async def create_requisitions_test_data():
    """Crear datos de prueba para el módulo de requisiciones"""
    
    print("🚀 Creando datos de prueba para Requisiciones...")
    
    # Limpiar datos existentes
    await Requisition.delete_all()
    print("✅ Datos de requisiciones existentes eliminados")
    
    # Obtener empleados existentes
    employees = await Employee.find_all().to_list()
    if not employees:
        print("❌ No se encontraron empleados. Ejecutar primero el script de empleados.")
        return
    
    # Datos de ejemplo para items
    sample_items = [
        {"name": "Laptop Dell Inspiron", "category": "IT", "price_range": (800, 1200)},
        {"name": "Monitor Samsung 24\"", "category": "IT", "price_range": (200, 400)},
        {"name": "Teclado mecánico", "category": "IT", "price_range": (50, 150)},
        {"name": "Mouse óptico", "category": "IT", "price_range": (20, 80)},
        {"name": "Impresora HP LaserJet", "category": "IT", "price_range": (300, 600)},
        {"name": "Papel bond A4", "category": "Office", "price_range": (5, 15)},
        {"name": "Folders manila", "category": "Office", "price_range": (2, 8)},
        {"name": "Bolígrafos", "category": "Office", "price_range": (10, 30)},
        {"name": "Sillas ergonómicas", "category": "Furniture", "price_range": (150, 300)},
        {"name": "Escritorio", "category": "Furniture", "price_range": (200, 500)},
        {"name": "Lámpara de escritorio", "category": "Furniture", "price_range": (30, 80)},
        {"name": "Repuestos vehículo", "category": "Vehicle", "price_range": (100, 500)},
        {"name": "Aceite motor", "category": "Vehicle", "price_range": (25, 60)},
        {"name": "Llantas", "category": "Vehicle", "price_range": (80, 200)},
        {"name": "Herramientas", "category": "Tools", "price_range": (50, 300)}
    ]
    
    departments = ["IT", "HR", "Finance", "Operations", "Logistics", "Procurement", "Maintenance"]
    
    # Crear requisiciones de prueba
    requisitions_data = []
    
    for i in range(1, 41):  # 40 requisiciones
        employee = random.choice(employees)
        department = random.choice(departments)
        
        # Seleccionar 1-5 items aleatorios
        num_items = random.randint(1, 5)
        selected_items = random.sample(sample_items, num_items)
        
        # Crear items de la requisición
        items = []
        total_estimated_cost = 0
        
        for item_data in selected_items:
            quantity = random.randint(1, 10)
            unit_price = random.randint(item_data["price_range"][0], item_data["price_range"][1])
            total_price = quantity * unit_price
            
            item = RequisitionItem(
                description=item_data["name"],
                quantity=quantity,
                unit_price=unit_price,
                total_price=total_price,
                specifications=f"Especificaciones para {item_data['name']}",
                category=item_data["category"]
            )
            items.append(item)
            total_estimated_cost += total_price
        
        # Determinar estado y fechas
        req_date = datetime.now() - timedelta(days=random.randint(1, 90))
        required_date = req_date + timedelta(days=random.randint(7, 30))
        
        # Determinar estado basado en las fechas
        if i % 10 == 0:  # 10% completadas
            status = RequisitionStatus.COMPLETED
            approved_date = req_date + timedelta(days=random.randint(1, 5))
            completed_date = approved_date + timedelta(days=random.randint(1, 10))
        elif i % 8 == 0:  # ~12% aprobadas
            status = RequisitionStatus.APPROVED
            approved_date = req_date + timedelta(days=random.randint(1, 7))
            completed_date = None
        elif i % 15 == 0:  # ~7% rechazadas
            status = RequisitionStatus.REJECTED
            approved_date = None
            completed_date = None
        else:  # El resto pendientes
            status = RequisitionStatus.PENDING
            approved_date = None
            completed_date = None
        
        # Crear la requisición
        requisition = Requisition(
            requisition_number=f"REQ{i:06d}",
            requester=employee.employee_id,
            department=department,
            priority=random.choice(list(Priority)),
            title=f"Requisición {i} - {department}",
            description=f"Solicitud de materiales/equipos para {department}",
            justification=f"Necesario para operaciones de {department}",
            requested_date=req_date,
            required_date=required_date,
            status=status,
            estimated_cost=total_estimated_cost,
            actual_cost=total_estimated_cost * random.uniform(0.9, 1.1) if status == RequisitionStatus.COMPLETED else None,
            approved_date=approved_date,
            completed_date=completed_date,
            items=items,
            notes=f"Notas adicionales para requisición {i}",
            budget_code=f"BUD{department[:3].upper()}{i:03d}"
        )
        
        requisitions_data.append(requisition)
    
    # Insertar las requisiciones
    await Requisition.insert_many(requisitions_data)
    print(f"✅ {len(requisitions_data)} requisiciones creadas correctamente")
    
    # Mostrar estadísticas
    total_reqs = await Requisition.count()
    pending_reqs = await Requisition.find({"status": RequisitionStatus.PENDING}).count()
    approved_reqs = await Requisition.find({"status": RequisitionStatus.APPROVED}).count()
    completed_reqs = await Requisition.find({"status": RequisitionStatus.COMPLETED}).count()
    rejected_reqs = await Requisition.find({"status": RequisitionStatus.REJECTED}).count()
    
    print(f"\n📊 Estadísticas de requisiciones:")
    print(f"   Total: {total_reqs}")
    print(f"   Pendientes: {pending_reqs}")
    print(f"   Aprobadas: {approved_reqs}")
    print(f"   Completadas: {completed_reqs}")
    print(f"   Rechazadas: {rejected_reqs}")
    
    print("✅ Datos de prueba para Requisiciones creados exitosamente")

async def main():
    """Función principal"""
    await init_database()
    await create_requisitions_test_data()

if __name__ == "__main__":
    asyncio.run(main())
