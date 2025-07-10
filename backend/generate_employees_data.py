"""
Script para generar datos de prueba para el modelo Employee
"""
import asyncio
import sys
from pathlib import Path
sys.path.append(str(Path(__file__).parent))

from app.models.employee import Employee, EmployeeStatus, PaymentMethod
from app.core.database import init_db
from datetime import datetime, timedelta
import random
from faker import Faker

fake = Faker(['es_ES'])

DEPARTMENTS = [
    "Recursos Humanos", "Contabilidad", "Ventas", "Compras", "IT", 
    "Logística", "Mantenimiento", "Producción", "Calidad", "Seguridad"
]

POSITIONS = [
    "Gerente", "Supervisor", "Analista", "Técnico", "Auxiliar", 
    "Coordinador", "Especialista", "Jefe", "Asistente", "Operador"
]

async def create_employees_data():
    """Crear empleados de prueba"""
    try:
        print("🔄 Iniciando creación de empleados de prueba...")
        
        # Crear empleados específicos
        specific_employees = [
            {
                "employee_id": "EMP001",
                "full_name": "Juan Carlos Pérez",
                "email": "juan.perez@company.com",
                "phone": "+52 555 1234567",
                "position": "Gerente General",
                "department": "Administración",
                "salary": 50000.00
            },
            {
                "employee_id": "EMP002",
                "full_name": "María Elena García",
                "email": "maria.garcia@company.com",
                "phone": "+52 555 2345678",
                "position": "Jefe de Recursos Humanos",
                "department": "Recursos Humanos",
                "salary": 35000.00
            },
            {
                "employee_id": "EMP003",
                "full_name": "Carlos Rodríguez López",
                "email": "carlos.rodriguez@company.com",
                "phone": "+52 555 3456789",
                "position": "Técnico en IT",
                "department": "IT",
                "salary": 28000.00
            }
        ]
        
        created_count = 0
        for emp_data in specific_employees:
            existing = await Employee.find_one(Employee.employee_id == emp_data["employee_id"])
            if not existing:
                employee = Employee(
                    employee_id=emp_data["employee_id"],
                    full_name=emp_data["full_name"],
                    email=emp_data["email"],
                    phone=emp_data["phone"],
                    address=fake.address(),
                    position=emp_data["position"],
                    department=emp_data["department"],
                    hire_date=datetime.utcnow() - timedelta(days=random.randint(30, 365)),
                    salary=emp_data["salary"],
                    payment_method=random.choice(list(PaymentMethod)),
                    status=EmployeeStatus.ACTIVE,
                    emergency_contact=fake.name(),
                    emergency_phone=fake.phone_number(),
                    created_at=datetime.utcnow()
                )
                await employee.insert()
                created_count += 1
                print(f"✅ Empleado {emp_data['employee_id']} creado")
            else:
                print(f"ℹ️  Empleado {emp_data['employee_id']} ya existe")
        
        # Crear empleados aleatorios
        for i in range(25):
            employee_id = f"EMP{str(i + 100).zfill(3)}"
            existing = await Employee.find_one(Employee.employee_id == employee_id)
            if not existing:
                employee = Employee(
                    employee_id=employee_id,
                    full_name=fake.name(),
                    email=fake.email(),
                    phone=fake.phone_number(),
                    address=fake.address(),
                    position=f"{random.choice(POSITIONS)} de {random.choice(DEPARTMENTS)}",
                    department=random.choice(DEPARTMENTS),
                    hire_date=datetime.utcnow() - timedelta(days=random.randint(30, 1095)),
                    salary=random.uniform(15000, 60000),
                    payment_method=random.choice(list(PaymentMethod)),
                    status=random.choice(list(EmployeeStatus)),
                    emergency_contact=fake.name(),
                    emergency_phone=fake.phone_number(),
                    created_at=datetime.utcnow() - timedelta(days=random.randint(1, 30))
                )
                await employee.insert()
                created_count += 1
        
        print(f"✅ {created_count} empleados nuevos creados")
        print("✅ Datos de empleados generados exitosamente")
        
    except Exception as e:
        print(f"❌ Error creando empleados: {e}")
        import traceback
        traceback.print_exc()

async def main():
    """Función principal"""
    await init_db()
    await create_employees_data()

if __name__ == "__main__":
    asyncio.run(main())
