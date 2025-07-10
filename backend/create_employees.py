# -*- coding: utf-8 -*-
"""
Script para generar empleados de prueba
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

async def create_employees():
    """Crear empleados de prueba"""
    try:
        print("============================================================")
        print("GENERANDO EMPLEADOS DE PRUEBA")
        print("============================================================")
        
        # Inicializar base de datos
        DATABASE_URL = "mongodb://localhost:27017"
        DATABASE_NAME = "erp_db"
        client = AsyncIOMotorClient(DATABASE_URL)
        
        await init_beanie(
            database=client[DATABASE_NAME],
            document_models=[Employee]
        )
        
        # Crear empleados si no existen
        existing_count = await Employee.count()
        print(f"Empleados existentes: {existing_count}")
        
        if existing_count < 10:
            departments = ["IT", "HR", "Finance", "Operations", "Logistics", "Sales"]
            positions = ["Analyst", "Manager", "Specialist", "Coordinator", "Assistant"]
            
            for i in range(existing_count + 1, 21):  # Crear hasta 20 empleados
                employee = Employee(
                    employee_id=f"EMP{i:03d}",
                    full_name=f"Empleado{i} Apellido{i}",
                    email=f"empleado{i:03d}@empresa.com",
                    phone=f"555-{i:04d}",
                    department=random.choice(departments),
                    position=random.choice(positions),
                    hire_date=datetime.now() - timedelta(days=i*30),
                    salary=30000 + (i * 2000),
                    payment_method=random.choice([PaymentMethod.BANK_TRANSFER, PaymentMethod.CASH]),
                    status=EmployeeStatus.ACTIVE
                )
                await employee.insert()
                print(f"Empleado creado: {employee.employee_id} - {employee.full_name}")
        
        total_employees = await Employee.count()
        print(f"Total de empleados en la base de datos: {total_employees}")
        
    except Exception as e:
        print(f"Error: {e}")
        import traceback
        traceback.print_exc()

if __name__ == "__main__":
    asyncio.run(create_employees())
