"""
📋 REF: API_INTEGRATION_GUIDE.md - Quotations Module Test Data Generation
⚠️  CRÍTICO: Script para generar datos de prueba del módulo de cotizaciones
"""
import asyncio
from datetime import datetime, timedelta
from beanie import init_beanie
from motor.motor_asyncio import AsyncIOMotorClient
import random

# Importar los modelos
from app.models.quotation import Quotation, QuotationStatus, QuotationItem
from app.models.supplier import Supplier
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
        document_models=[Quotation, Supplier, Employee, User]
    )

async def create_quotations_test_data():
    """Crear datos de prueba para el módulo de cotizaciones"""
    
    print("🚀 Creando datos de prueba para Cotizaciones...")
    
    # Limpiar datos existentes
    await Quotation.delete_all()
    print("✅ Datos de cotizaciones existentes eliminados")
    
    # Obtener proveedores existentes
    suppliers = await Supplier.find_all().to_list()
    if not suppliers:
        print("❌ No se encontraron proveedores. Creando proveedores de prueba...")
        # Crear proveedores de prueba
        supplier_data = [
            {"name": "TechCorp Solutions", "category": "IT", "rfc": "TCS123456789"},
            {"name": "Office Supplies Inc", "category": "Office", "rfc": "OSI987654321"},
            {"name": "Furniture World", "category": "Furniture", "rfc": "FW456789123"},
            {"name": "Auto Parts Center", "category": "Vehicle", "rfc": "APC789123456"},
            {"name": "Industrial Tools", "category": "Tools", "rfc": "IT321654987"},
            {"name": "Electronics Hub", "category": "IT", "rfc": "EH654987321"},
            {"name": "Printing Services", "category": "Office", "rfc": "PS987321654"},
            {"name": "Safety Equipment", "category": "Safety", "rfc": "SE123789456"}
        ]
        
        for i, supplier_info in enumerate(supplier_data, 1):
            supplier = Supplier(
                supplier_id=f"SUP{i:03d}",
                company_name=supplier_info["name"],
                rfc=supplier_info["rfc"],
                contact_info={
                    "email": f"contacto@{supplier_info['name'].lower().replace(' ', '')}.com",
                    "phone": f"555-{i:04d}",
                    "address": f"Direccion {i}, Ciudad",
                    "contact_person": f"Contacto {i}"
                },
                categories=[supplier_info["category"]],
                payment_terms="NET30",
                status="active",
                rating=4.0 + (i % 2) * 0.5
            )
            await supplier.insert()
        
        suppliers = await Supplier.find_all().to_list()
        print(f"✅ {len(suppliers)} proveedores creados")
    
    # Obtener empleados existentes
    employees = await Employee.find_all().to_list()
    if not employees:
        print("❌ No se encontraron empleados. Ejecutar primero el script de empleados.")
        return
    
    # Datos de ejemplo para items
    sample_items = [
        {"name": "Laptop Dell Inspiron 15", "category": "IT", "price_range": (800, 1200)},
        {"name": "Monitor Samsung 24\" LED", "category": "IT", "price_range": (200, 400)},
        {"name": "Teclado mecánico RGB", "category": "IT", "price_range": (50, 150)},
        {"name": "Mouse óptico inalámbrico", "category": "IT", "price_range": (20, 80)},
        {"name": "Impresora HP LaserJet Pro", "category": "IT", "price_range": (300, 600)},
        {"name": "Papel bond A4 75g", "category": "Office", "price_range": (5, 15)},
        {"name": "Folders manila tamaño carta", "category": "Office", "price_range": (2, 8)},
        {"name": "Bolígrafos BIC azul", "category": "Office", "price_range": (10, 30)},
        {"name": "Sillas ergonómicas ejecutivas", "category": "Furniture", "price_range": (150, 300)},
        {"name": "Escritorio ejecutivo", "category": "Furniture", "price_range": (200, 500)},
        {"name": "Lámpara LED escritorio", "category": "Furniture", "price_range": (30, 80)},
        {"name": "Repuestos filtro aire", "category": "Vehicle", "price_range": (100, 500)},
        {"name": "Aceite motor sintético", "category": "Vehicle", "price_range": (25, 60)},
        {"name": "Llantas 185/65R15", "category": "Vehicle", "price_range": (80, 200)},
        {"name": "Herramientas manuales", "category": "Tools", "price_range": (50, 300)}
    ]
    
    # Crear cotizaciones de prueba
    quotations_data = []
    
    for i in range(1, 31):  # 30 cotizaciones
        supplier = random.choice(suppliers)
        employee = random.choice(employees)
        
        # Seleccionar 1-4 items aleatorios
        num_items = random.randint(1, 4)
        selected_items = random.sample(sample_items, num_items)
        
        # Crear items de la cotización
        items = []
        total_amount = 0
        
        for item_data in selected_items:
            quantity = random.randint(1, 20)
            unit_price = random.randint(item_data["price_range"][0], item_data["price_range"][1])
            total_price = quantity * unit_price
            
            item = QuotationItem(
                description=item_data["name"],
                quantity=quantity,
                unit_price=unit_price,
                total_price=total_price,
                specifications=f"Especificaciones técnicas para {item_data['name']}",
                delivery_time=random.randint(7, 30),
                warranty_period=random.randint(90, 365)
            )
            items.append(item)
            total_amount += total_price
        
        # Determinar fechas
        quote_date = datetime.now() - timedelta(days=random.randint(1, 60))
        valid_until = quote_date + timedelta(days=random.randint(15, 45))
        
        # Determinar estado basado en las fechas
        if i % 10 == 0:  # 10% aceptadas
            status = QuotationStatus.ACCEPTED
            response_date = quote_date + timedelta(days=random.randint(1, 5))
        elif i % 8 == 0:  # ~12% rechazadas
            status = QuotationStatus.REJECTED
            response_date = quote_date + timedelta(days=random.randint(1, 7))
        elif datetime.now() > valid_until:  # Expiradas
            status = QuotationStatus.EXPIRED
            response_date = None
        else:  # El resto pendientes
            status = QuotationStatus.PENDING
            response_date = None
        
        # Crear la cotización
        quotation = Quotation(
            quotation_number=f"QUO{i:06d}",
            supplier_id=supplier.supplier_id,
            requested_by=employee.employee_id,
            quotation_date=quote_date,
            valid_until=valid_until,
            status=status,
            total_amount=total_amount,
            subtotal=total_amount / 1.16,  # Asumiendo 16% IVA
            tax_amount=total_amount - (total_amount / 1.16),
            currency="MXN",
            response_date=response_date,
            delivery_time=random.randint(7, 30),
            payment_terms=random.choice(["NET15", "NET30", "NET45", "COD"]),
            warranty_terms=f"{random.randint(90, 365)} días",
            notes=f"Cotización {i} - Términos y condiciones especiales",
            items=items
        )
        
        quotations_data.append(quotation)
    
    # Insertar las cotizaciones
    await Quotation.insert_many(quotations_data)
    print(f"✅ {len(quotations_data)} cotizaciones creadas correctamente")
    
    # Mostrar estadísticas
    total_quotes = await Quotation.count()
    pending_quotes = await Quotation.find({"status": QuotationStatus.PENDING}).count()
    accepted_quotes = await Quotation.find({"status": QuotationStatus.ACCEPTED}).count()
    rejected_quotes = await Quotation.find({"status": QuotationStatus.REJECTED}).count()
    expired_quotes = await Quotation.find({"status": QuotationStatus.EXPIRED}).count()
    
    print(f"\n📊 Estadísticas de cotizaciones:")
    print(f"   Total: {total_quotes}")
    print(f"   Pendientes: {pending_quotes}")
    print(f"   Aceptadas: {accepted_quotes}")
    print(f"   Rechazadas: {rejected_quotes}")
    print(f"   Expiradas: {expired_quotes}")
    
    print("✅ Datos de prueba para Cotizaciones creados exitosamente")

async def main():
    """Función principal"""
    await init_database()
    await create_quotations_test_data()

if __name__ == "__main__":
    asyncio.run(main())
