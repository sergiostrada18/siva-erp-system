# -*- coding: utf-8 -*-
"""
Script para generar empleados de prueba realistas para SIVA ERP
"""
import asyncio
import sys
from pathlib import Path
sys.path.append(str(Path(__file__).parent))

from app.models.employee import Employee, EmployeeStatus, PaymentMethod
from beanie import init_beanie
from motor.motor_asyncio import AsyncIOMotorClient
from datetime import datetime, timedelta
import random

async def create_realistic_employees():
    """Crear empleados de prueba más realistas"""
    try:
        print("============================================================")
        print("🏢 GENERANDO EMPLEADOS REALISTAS - SIVA ERP")
        print("============================================================")
        
        # Inicializar base de datos
        DATABASE_URL = "mongodb://localhost:27017"
        DATABASE_NAME = "erp_db"
        client = AsyncIOMotorClient(DATABASE_URL)
        
        await init_beanie(
            database=client[DATABASE_NAME],
            document_models=[Employee]
        )
        
        # Limpiar empleados existentes
        await Employee.delete_all()
        print("🗑️ Empleados anteriores eliminados")
        
        # Datos realistas para empleados mexicanos
        empleados_data = [
            {
                "employee_id": "DIR001",
                "full_name": "María Elena Rodríguez Hernández",
                "email": "maria.rodriguez@sivaerp.com",
                "phone": "+52 55 1234-5601",
                "department": "Dirección General",
                "position": "Directora General",
                "hire_date": datetime(2020, 1, 15),
                "salary": 150000.00,
                "payment_method": PaymentMethod.BANK_TRANSFER,
                "status": EmployeeStatus.ACTIVE
            },
            {
                "employee_id": "GER001",
                "full_name": "Carlos Alberto Mendoza Ruiz",
                "email": "carlos.mendoza@sivaerp.com",
                "phone": "+52 55 1234-5602",
                "department": "Gerencia de Operaciones",
                "position": "Gerente de Operaciones",
                "hire_date": datetime(2020, 3, 20),
                "salary": 95000.00,
                "payment_method": PaymentMethod.BANK_TRANSFER,
                "status": EmployeeStatus.ACTIVE
            },
            {
                "employee_id": "IT001",
                "full_name": "Ana Sofía García López",
                "email": "ana.garcia@sivaerp.com",
                "phone": "+52 55 1234-5603",
                "department": "Tecnologías de la Información",
                "position": "Jefa de IT",
                "hire_date": datetime(2021, 5, 10),
                "salary": 75000.00,
                "payment_method": PaymentMethod.BANK_TRANSFER,
                "status": EmployeeStatus.ACTIVE
            },
            {
                "employee_id": "IT002",
                "full_name": "Luis Fernando Castillo Vega",
                "email": "luis.castillo@sivaerp.com",
                "phone": "+52 55 1234-5604",
                "department": "Tecnologías de la Información",
                "position": "Desarrollador Senior",
                "hire_date": datetime(2021, 8, 15),
                "salary": 55000.00,
                "payment_method": PaymentMethod.BANK_TRANSFER,
                "status": EmployeeStatus.ACTIVE
            },
            {
                "employee_id": "RH001",
                "full_name": "Patricia Isabel Morales Jiménez",
                "email": "patricia.morales@sivaerp.com",
                "phone": "+52 55 1234-5605",
                "department": "Recursos Humanos",
                "position": "Gerente de RH",
                "hire_date": datetime(2020, 6, 8),
                "salary": 68000.00,
                "payment_method": PaymentMethod.BANK_TRANSFER,
                "status": EmployeeStatus.ACTIVE
            },
            {
                "employee_id": "FIN001",
                "full_name": "Roberto Carlos Sánchez Torres",
                "email": "roberto.sanchez@sivaerp.com",
                "phone": "+52 55 1234-5606",
                "department": "Finanzas",
                "position": "Contador General",
                "hire_date": datetime(2021, 1, 12),
                "salary": 62000.00,
                "payment_method": PaymentMethod.BANK_TRANSFER,
                "status": EmployeeStatus.ACTIVE
            },
            {
                "employee_id": "LOG001",
                "full_name": "Diana Alejandra Ramírez Flores",
                "email": "diana.ramirez@sivaerp.com",
                "phone": "+52 55 1234-5607",
                "department": "Logística",
                "position": "Coordinadora de Logística",
                "hire_date": datetime(2021, 9, 20),
                "salary": 45000.00,
                "payment_method": PaymentMethod.BANK_TRANSFER,
                "status": EmployeeStatus.ACTIVE
            },
            {
                "employee_id": "LOG002",
                "full_name": "José Manuel Guerrero Peña",
                "email": "jose.guerrero@sivaerp.com",
                "phone": "+52 55 1234-5608",
                "department": "Logística",
                "position": "Chofer Especializado",
                "hire_date": datetime(2022, 2, 1),
                "salary": 32000.00,
                "payment_method": PaymentMethod.BANK_TRANSFER,
                "status": EmployeeStatus.ACTIVE
            },
            {
                "employee_id": "VEN001",
                "full_name": "Gabriela Estela Cruz Martínez",
                "email": "gabriela.cruz@sivaerp.com",
                "phone": "+52 55 1234-5609",
                "department": "Ventas",
                "position": "Ejecutiva de Ventas",
                "hire_date": datetime(2022, 4, 15),
                "salary": 38000.00,
                "payment_method": PaymentMethod.BANK_TRANSFER,
                "status": EmployeeStatus.ACTIVE
            },
            {
                "employee_id": "MAN001",
                "full_name": "Miguel Ángel Herrera Domínguez",
                "email": "miguel.herrera@sivaerp.com",
                "phone": "+52 55 1234-5610",
                "department": "Mantenimiento",
                "position": "Técnico en Mantenimiento",
                "hire_date": datetime(2022, 6, 10),
                "salary": 28000.00,
                "payment_method": PaymentMethod.BANK_TRANSFER,
                "status": EmployeeStatus.ACTIVE
            },
            {
                "employee_id": "ADM001",
                "full_name": "Laura Beatriz Ortega Silva",
                "email": "laura.ortega@sivaerp.com",
                "phone": "+52 55 1234-5611",
                "department": "Administración",
                "position": "Asistente Administrativa",
                "hire_date": datetime(2022, 8, 22),
                "salary": 25000.00,
                "payment_method": PaymentMethod.BANK_TRANSFER,
                "status": EmployeeStatus.ACTIVE
            },
            {
                "employee_id": "SEG001",
                "full_name": "Alejandro Javier Moreno Vargas",
                "email": "alejandro.moreno@sivaerp.com",
                "phone": "+52 55 1234-5612",
                "department": "Seguridad",
                "position": "Coordinador de Seguridad",
                "hire_date": datetime(2022, 10, 5),
                "salary": 35000.00,
                "payment_method": PaymentMethod.BANK_TRANSFER,
                "status": EmployeeStatus.ACTIVE
            },
            {
                "employee_id": "COM001",
                "full_name": "Claudia Mercedes Aguilar Reyes",
                "email": "claudia.aguilar@sivaerp.com",
                "phone": "+52 55 1234-5613",
                "department": "Compras",
                "position": "Analista de Compras",
                "hire_date": datetime(2023, 1, 18),
                "salary": 42000.00,
                "payment_method": PaymentMethod.BANK_TRANSFER,
                "status": EmployeeStatus.ACTIVE
            },
            {
                "employee_id": "PRO001",
                "full_name": "Fernando Andrés Valle Medina",
                "email": "fernando.valle@sivaerp.com",
                "phone": "+52 55 1234-5614",
                "department": "Producción",
                "position": "Supervisor de Producción",
                "hire_date": datetime(2023, 3, 8),
                "salary": 48000.00,
                "payment_method": PaymentMethod.BANK_TRANSFER,
                "status": EmployeeStatus.ACTIVE
            },
            {
                "employee_id": "CAL001",
                "full_name": "Rosa María Delgado Campos",
                "email": "rosa.delgado@sivaerp.com",
                "phone": "+52 55 1234-5615",
                "department": "Calidad",
                "position": "Inspectora de Calidad",
                "hire_date": datetime(2023, 5, 25),
                "salary": 40000.00,
                "payment_method": PaymentMethod.BANK_TRANSFER,
                "status": EmployeeStatus.ACTIVE
            }
        ]
        
        empleados_creados = []
        
        for emp_data in empleados_data:
            empleado = Employee(
                employee_id=emp_data["employee_id"],
                full_name=emp_data["full_name"],
                email=emp_data["email"],
                phone=emp_data["phone"],
                department=emp_data["department"],
                position=emp_data["position"],
                hire_date=emp_data["hire_date"],
                salary=emp_data["salary"],
                payment_method=emp_data["payment_method"],
                status=emp_data["status"]
            )
            
            await empleado.insert()
            empleados_creados.append(empleado)
            print(f"✅ {empleado.employee_id} - {empleado.full_name} ({empleado.department})")
        
        print(f"\n📊 RESUMEN:")
        print(f"👥 Total empleados creados: {len(empleados_creados)}")
        
        # Contar por departamento
        por_departamento = {}
        for emp in empleados_creados:
            dept = emp.department
            por_departamento[dept] = por_departamento.get(dept, 0) + 1
        
        print(f"\n🏢 Por Departamento:")
        for dept, cantidad in por_departamento.items():
            print(f"   {dept}: {cantidad}")
        
        # Mostrar rango salarial
        salarios = [emp.salary for emp in empleados_creados]
        print(f"\n💰 Información Salarial:")
        print(f"   Salario mínimo: ${min(salarios):,.2f}")
        print(f"   Salario máximo: ${max(salarios):,.2f}")
        print(f"   Promedio: ${sum(salarios)/len(salarios):,.2f}")
        
        print("============================================================")
        
    except Exception as e:
        print(f"❌ Error: {e}")
        import traceback
        traceback.print_exc()

if __name__ == "__main__":
    asyncio.run(create_realistic_employees())
