#!/usr/bin/env python3
"""
🛡️ CREADOR DE PÓLIZAS DE SEGURO SIMPLE
Script para crear datos de prueba de seguros de logística
"""

import asyncio
import sys
import os
from datetime import datetime, timedelta, timezone
import random

# Agregar el directorio de la aplicación al path
sys.path.append(os.path.join(os.path.dirname(__file__), '.'))

from app.db.database import database
from beanie import init_beanie
from app.models.logistics_asset import (
    InsurancePolicy, 
    InsuranceType, 
    InsuranceStatus,
    LogisticsAsset
)

async def create_insurance_policies():
    """Crear pólizas de seguro para los activos existentes"""
    
    print("🛡️ Creando pólizas de seguro...")
    
    # Inicializar Beanie
    await init_beanie(database=database, document_models=[InsurancePolicy, LogisticsAsset])
    
    # Obtener activos existentes
    assets = await LogisticsAsset.find_all().to_list()
    
    if not assets:
        print("❌ No hay activos disponibles. Primero ejecuta create_logistics_test_data.py")
        return
    
    # Compañías de seguros
    companies = [
        "Qualitas Seguros",
        "AXA Seguros",
        "HDI Seguros",
        "Seguros Monterrey",
        "BBVA Seguros",
        "GNP Seguros"
    ]
    
    # Coberturas comunes
    coverages = [
        ["Daños materiales", "Robo total", "Responsabilidad civil"],
        ["Todo riesgo", "Fenómenos naturales", "Vandalismo"],
        ["Responsabilidad civil", "Daños a terceros", "Asistencia vial"],
        ["Robo parcial", "Cristales", "Gastos médicos"],
        ["Incendio", "Explosion", "Terremoto"],
    ]
    
    policies_created = 0
    
    for asset in assets[:10]:  # Crear seguros para los primeros 10 activos
        try:
            # Determinar tipo de seguro basado en el tipo de activo
            insurance_type = InsuranceType.VEHICLE
            if "embarcacion" in asset.name.lower() or "lancha" in asset.name.lower():
                insurance_type = InsuranceType.VESSEL
            elif "generador" in asset.name.lower() or "compresor" in asset.name.lower():
                insurance_type = InsuranceType.EQUIPMENT
            
            # Calcular fechas
            start_date = datetime.now(timezone.utc) - timedelta(days=random.randint(30, 365))
            end_date = start_date + timedelta(days=365)
            
            # Calcular montos basados en el valor del activo
            coverage_amount = asset.purchase_price or random.uniform(100000, 500000)
            premium_amount = coverage_amount * random.uniform(0.02, 0.05)  # 2-5% del valor
            deductible = coverage_amount * random.uniform(0.01, 0.03)  # 1-3% del valor
            
            policy_data = {
                "policy_number": f"POL-{asset.asset_code}-{random.randint(1000, 9999)}",
                "policy_name": f"Seguro {asset.name}",
                "insurance_company": random.choice(companies),
                "insurance_type": insurance_type,
                "status": InsuranceStatus.ACTIVE,
                "asset_id": str(asset.id),
                "asset_code": asset.asset_code,
                "asset_name": asset.name,
                "start_date": start_date,
                "end_date": end_date,
                "premium_amount": round(premium_amount, 2),
                "coverage_amount": round(coverage_amount, 2),
                "deductible": round(deductible, 2),
                "coverages": random.choice(coverages),
                "agent_name": f"Agente {random.choice(['Carlos', 'María', 'Juan', 'Ana', 'Luis'])} {random.choice(['González', 'Rodríguez', 'López', 'Martínez', 'Hernández'])}",
                "agent_phone": f"55-{random.randint(1000, 9999)}-{random.randint(1000, 9999)}",
                "agent_email": f"agente{random.randint(1, 100)}@seguros.com",
                "notes": f"Póliza de seguro para {asset.name} - Renovación automática"
            }
            
            policy = InsurancePolicy(**policy_data)
            await policy.insert()
            
            policies_created += 1
            print(f"  ✅ {policy.policy_number} - {policy.insurance_company} (${policy.premium_amount:,.2f})")
            
        except Exception as e:
            print(f"  ❌ Error creando póliza para {asset.name}: {e}")
    
    # Crear una póliza de responsabilidad civil general
    try:
        general_policy_data = {
            "policy_number": f"POL-RC-GENERAL-{random.randint(1000, 9999)}",
            "policy_name": "Responsabilidad Civil General",
            "insurance_company": random.choice(companies),
            "insurance_type": InsuranceType.LIABILITY,
            "status": InsuranceStatus.ACTIVE,
            "start_date": datetime.now(timezone.utc) - timedelta(days=30),
            "end_date": datetime.now(timezone.utc) + timedelta(days=335),
            "premium_amount": round(random.uniform(50000, 100000), 2),
            "coverage_amount": round(random.uniform(5000000, 10000000), 2),
            "deductible": round(random.uniform(10000, 25000), 2),
            "coverages": ["Responsabilidad civil general", "Daños a terceros", "Gastos legales"],
            "agent_name": "Agente Corporativo",
            "agent_phone": "55-1234-5678",
            "agent_email": "corporativo@seguros.com",
            "notes": "Póliza de responsabilidad civil general de la empresa"
        }
        
        general_policy = InsurancePolicy(**general_policy_data)
        await general_policy.insert()
        policies_created += 1
        print(f"  ✅ {general_policy.policy_number} - {general_policy.insurance_company}")
        
    except Exception as e:
        print(f"  ❌ Error creando póliza general: {e}")
    
    print(f"\n✅ {policies_created} pólizas de seguro creadas exitosamente!")
    
    # Verificar creación
    total_policies = await InsurancePolicy.count()
    print(f"📊 Total de pólizas en la base de datos: {total_policies}")

async def main():
    """Función principal"""
    print("🚀 Iniciando creación de pólizas de seguro...")
    print("=" * 60)
    
    try:
        await create_insurance_policies()
        print("\n🎉 ¡Pólizas de seguro creadas exitosamente!")
        
    except Exception as e:
        print(f"\n❌ Error: {e}")
        import traceback
        traceback.print_exc()

if __name__ == "__main__":
    asyncio.run(main())
