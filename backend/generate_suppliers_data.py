"""
📋 REF: API_INTEGRATION_GUIDE.md - Suppliers Module Test Data Generation
⚠️  CRÍTICO: Script para generar datos de prueba del módulo de proveedores
"""
import asyncio
from datetime import datetime, timedelta
from beanie import init_beanie
from motor.motor_asyncio import AsyncIOMotorClient
import random

# Importar los modelos
from app.models.supplier import Supplier, SupplierStatus, BankAccount, ContactInfo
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
        document_models=[Supplier, User]
    )

async def create_suppliers_test_data():
    """Crear datos de prueba para el módulo de proveedores"""
    
    print("🚀 Creando datos de prueba para Proveedores...")
    
    # Limpiar datos existentes
    await Supplier.delete_all()
    print("✅ Datos de proveedores existentes eliminados")
    
    # Datos de proveedores específicos
    suppliers_data = [
        {
            "company_name": "TechCorp Solutions S.A. de C.V.",
            "business_name": "TechCorp Solutions",
            "rfc": "TCS123456789",
            "category": "Technology",
            "email": "contacto@techcorp.com",
            "phone": "+52 555 1111111",
            "address": "Av. Tecnología 123, Ciudad de México",
            "contact_person": "Carlos Mendoza",
            "rating": 4.5
        },
        {
            "company_name": "Suministros Oficina Plus S.A. de C.V.",
            "business_name": "Oficina Plus",
            "rfc": "SOP987654321",
            "category": "Office Supplies",
            "email": "ventas@oficinaplus.com",
            "phone": "+52 555 2222222",
            "address": "Calle Oficina 456, Guadalajara",
            "contact_person": "Ana Rodríguez",
            "rating": 4.2
        },
        {
            "company_name": "Muebles Ejecutivos del Norte S.A. de C.V.",
            "business_name": "Muebles Norte",
            "rfc": "MEN456789123",
            "category": "Furniture",
            "email": "info@mueblesnorte.com",
            "phone": "+52 555 3333333",
            "address": "Blvd. Muebles 789, Monterrey",
            "contact_person": "Roberto Díaz",
            "rating": 4.8
        },
        {
            "company_name": "Autopartes Centro S.A. de C.V.",
            "business_name": "Autopartes Centro",
            "rfc": "ATC789123456",
            "category": "Vehicle Parts",
            "email": "contacto@autopartescentro.com",
            "phone": "+52 555 4444444",
            "address": "Av. Automotriz 321, Puebla",
            "contact_person": "Patricia López",
            "rating": 4.0
        },
        {
            "company_name": "Herramientas Industriales S.A. de C.V.",
            "business_name": "Herramientas Industriales",
            "rfc": "HIN321654987",
            "category": "Industrial Tools",
            "email": "ventas@herramientasindustriales.com",
            "phone": "+52 555 5555555",
            "address": "Zona Industrial 654, Tijuana",
            "contact_person": "Miguel Hernández",
            "rating": 4.6
        },
        {
            "company_name": "Electrónicos del Bajío S.A. de C.V.",
            "business_name": "Electrónicos Bajío",
            "rfc": "EDB654987321",
            "category": "Electronics",
            "email": "info@electronicosbajio.com",
            "phone": "+52 555 6666666",
            "address": "Calle Electrónica 987, León",
            "contact_person": "Laura Martínez",
            "rating": 4.3
        },
        {
            "company_name": "Servicios de Impresión Total S.A. de C.V.",
            "business_name": "Impresión Total",
            "rfc": "SIT987321654",
            "category": "Printing Services",
            "email": "servicios@impresiontotal.com",
            "phone": "+52 555 7777777",
            "address": "Av. Impresión 147, Querétaro",
            "contact_person": "Fernando Sánchez",
            "rating": 4.1
        },
        {
            "company_name": "Equipo de Seguridad Nacional S.A. de C.V.",
            "business_name": "Seguridad Nacional",
            "rfc": "ESN123789456",
            "category": "Safety Equipment",
            "email": "contacto@seguridadnacional.com",
            "phone": "+52 555 8888888",
            "address": "Blvd. Seguridad 258, Mérida",
            "contact_person": "Carmen Vásquez",
            "rating": 4.7
        },
        {
            "company_name": "Materiales de Construcción del Pacifico S.A. de C.V.",
            "business_name": "Construcción Pacifico",
            "rfc": "MCP456123789",
            "category": "Construction Materials",
            "email": "ventas@construccionpacifico.com",
            "phone": "+52 555 9999999",
            "address": "Zona Construcción 369, Acapulco",
            "contact_person": "Javier Morales",
            "rating": 4.4
        },
        {
            "company_name": "Químicos y Limpieza Total S.A. de C.V.",
            "business_name": "Limpieza Total",
            "rfc": "QLT789456123",
            "category": "Cleaning Supplies",
            "email": "info@limpiezatotal.com",
            "phone": "+52 555 0000000",
            "address": "Calle Limpieza 741, Toluca",
            "contact_person": "Gabriela Ruiz",
            "rating": 4.0
        }
    ]
    
    # Crear proveedores adicionales aleatorios
    company_types = ["S.A. de C.V.", "S.A.P.I. de C.V.", "S.R.L. de C.V.", "S.C."]
    categories = [
        "Technology", "Office Supplies", "Furniture", "Vehicle Parts", "Industrial Tools",
        "Electronics", "Printing Services", "Safety Equipment", "Construction Materials",
        "Cleaning Supplies", "Food Services", "Medical Supplies", "Marketing Materials"
    ]
    
    # Generar más proveedores aleatorios
    for i in range(11, 31):  # 20 proveedores adicionales
        category = random.choice(categories)
        company_type = random.choice(company_types)
        
        suppliers_data.append({
            "company_name": f"Empresa {i} {company_type}",
            "business_name": f"Empresa {i}",
            "rfc": f"EMP{i:012d}",
            "category": category,
            "email": f"contacto{i}@empresa{i}.com",
            "phone": f"+52 555 {i:07d}",
            "address": f"Dirección {i}, Ciudad {i}",
            "contact_person": f"Contacto {i}",
            "rating": round(random.uniform(3.5, 5.0), 1)
        })
    
    # Crear objetos Supplier
    suppliers_objects = []
    
    for i, supplier_data in enumerate(suppliers_data, 1):
        # Crear información de contacto
        contact_info = ContactInfo(
            email=supplier_data["email"],
            phone=supplier_data["phone"],
            address=supplier_data["address"],
            contact_person=supplier_data["contact_person"]
        )
        
        # Crear cuenta bancaria
        bank_account = BankAccount(
            bank_name=f"Banco {i}",
            account_number=f"ACC{i:012d}",
            account_type="checking",
            swift_code=f"SWIFT{i:04d}",
            account_holder=supplier_data["company_name"]
        )
        
        # Crear proveedor
        supplier = Supplier(
            supplier_id=f"SUP{i:03d}",
            company_name=supplier_data["company_name"],
            business_name=supplier_data["business_name"],
            rfc=supplier_data["rfc"],
            contact_info=contact_info,
            categories=[supplier_data["category"]],
            payment_terms=random.choice(["NET15", "NET30", "NET45", "COD"]),
            credit_limit=random.randint(10000, 100000),
            currency="MXN",
            status=SupplierStatus.ACTIVE,
            rating=supplier_data["rating"],
            notes=f"Proveedor {i} - Notas adicionales",
            bank_accounts=[bank_account],
            tax_id=supplier_data["rfc"],
            website=f"https://www.empresa{i}.com",
            registration_date=datetime.now() - timedelta(days=random.randint(30, 365))
        )
        
        suppliers_objects.append(supplier)
    
    # Insertar los proveedores
    await Supplier.insert_many(suppliers_objects)
    print(f"✅ {len(suppliers_objects)} proveedores creados correctamente")
    
    # Mostrar estadísticas
    total_suppliers = await Supplier.count()
    active_suppliers = await Supplier.find({"status": SupplierStatus.ACTIVE}).count()
    
    # Estadísticas por categoría
    category_stats = {}
    for category in categories:
        count = await Supplier.find({"categories": category}).count()
        if count > 0:
            category_stats[category] = count
    
    print(f"\n📊 Estadísticas de proveedores:")
    print(f"   Total: {total_suppliers}")
    print(f"   Activos: {active_suppliers}")
    print(f"   Por categoría:")
    for category, count in category_stats.items():
        print(f"     {category}: {count}")
    
    # Calcular rating promedio
    all_suppliers = await Supplier.find_all().to_list()
    avg_rating = sum(supplier.rating for supplier in all_suppliers) / len(all_suppliers)
    print(f"   Rating promedio: {avg_rating:.2f}")
    
    print("✅ Datos de prueba para Proveedores creados exitosamente")

async def main():
    """Función principal"""
    await init_database()
    await create_suppliers_test_data()

if __name__ == "__main__":
    asyncio.run(main())
