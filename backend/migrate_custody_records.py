#!/usr/bin/env python3
"""
Script para migrar los resguardos existentes al nuevo formato con registro detallado
"""

import asyncio
from motor.motor_asyncio import AsyncIOMotorClient
from beanie import init_beanie
from app.models.asset_custody import AssetCustody
from app.models.asset import Asset
from app.core.config import settings


async def migrate_custody_records():
    """Migrar resguardos existentes al nuevo formato"""
    
    # Conectar a la base de datos
    client = AsyncIOMotorClient(settings.MONGODB_URL)
    await init_beanie(database=client[settings.DATABASE_NAME], document_models=[AssetCustody, Asset])
    
    print("🔄 Migrando resguardos al nuevo formato...")
    
    # Obtener todos los resguardos
    custody_records = await AssetCustody.find_all().to_list()
    
    migrated_count = 0
    for custody in custody_records:
        # Verificar si ya tiene assets_detail
        if hasattr(custody, 'assets_detail') and custody.assets_detail:
            print(f"⏭️ Resguardo {custody.custody_id} ya tiene registro detallado")
            continue
        
        # Crear registro detallado basado en asset_codes
        assets_detail = []
        for asset_code in custody.asset_codes:
            asset = await Asset.find_one(Asset.asset_code == asset_code)
            if asset:
                status = "devuelto" if custody.status == "devuelto" else "activo"
                returned_date = custody.actual_return_date.isoformat() if custody.status == "devuelto" and custody.actual_return_date else None
                
                assets_detail.append({
                    "asset_code": asset.asset_code,
                    "asset_name": asset.name,
                    "asset_type": asset.asset_type,
                    "asset_description": asset.description,
                    "status": status,
                    "returned_date": returned_date,
                    "return_notes": custody.return_notes if custody.status == "devuelto" else None
                })
        
        # Actualizar el resguardo
        custody.assets_detail = assets_detail
        await custody.save()
        
        migrated_count += 1
        print(f"✅ Migrado resguardo {custody.custody_id} con {len(assets_detail)} activos")
    
    print(f"\n🎉 Migración completada! {migrated_count} resguardos migrados")


if __name__ == "__main__":
    asyncio.run(migrate_custody_records())
