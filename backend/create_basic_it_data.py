#!/usr/bin/env python3
"""
Script simple para crear usuario admin y datos básicos para probar el dashboard
"""
import asyncio
import sys
import os
from datetime import datetime

# Agregar el directorio raíz al path
sys.path.append(os.path.dirname(os.path.abspath(__file__)))

from app.models.user import User
from app.models.it_asset import ITAsset, AssetType, AssetStatus
from app.models.it_ticket import ITTicket, TicketStatus, TicketPriority, TicketType, TicketCategory
from app.models.it_consumable import ITConsumable
from app.core.security import get_password_hash
from app.db.database import init_database

async def create_basic_data():
    """Crear datos básicos para el dashboard"""
    print("🚀 Creando datos básicos para el módulo de TI...")
    
    # Inicializar base de datos
    await init_database()
    
    # Crear usuario admin si no existe
    admin_user = await User.find_one({"email": "admin@example.com"})
    
    if not admin_user:
        print("📝 Creando usuario admin...")
        admin_user = User(
            email="admin@example.com",
            username="admin",
            full_name="Administrator",
            hashed_password=get_password_hash("admin123"),
            is_active=True,
            is_superuser=True
        )
        await admin_user.save()
        print("✅ Usuario admin creado")
    else:
        print("✅ Usuario admin ya existe")
    
    # Crear algunos activos básicos
    existing_assets = await ITAsset.count({})
    if existing_assets == 0:
        print("📦 Creando activos de ejemplo...")
        
        assets = [
            {
                "asset_code": "PC-001",
                "name": "PC Oficina",
                "asset_type": AssetType.COMPUTER,
                "status": AssetStatus.ACTIVE,
                "brand": "Dell",
                "model": "OptiPlex 7090",
                "location": "Oficina Principal",
                "assigned_to": "admin@example.com",
                "purchase_date": datetime(2023, 1, 15),
                "warranty_expiry": datetime(2026, 1, 15),
                "created_by": str(admin_user.id)
            },
            {
                "asset_code": "LAP-001",
                "name": "Laptop Contabilidad",
                "asset_type": AssetType.LAPTOP,
                "status": AssetStatus.ACTIVE,
                "brand": "HP",
                "model": "EliteBook 840",
                "location": "Contabilidad",
                "assigned_to": "contador@example.com",
                "purchase_date": datetime(2023, 6, 10),
                "warranty_expiry": datetime(2026, 6, 10),
                "created_by": str(admin_user.id)
            }
        ]
        
        for asset_data in assets:
            asset = ITAsset(**asset_data)
            await asset.save()
            print(f"  ✅ Creado: {asset.name} ({asset.asset_code})")
    
    # Crear algunos tickets básicos
    existing_tickets = await ITTicket.count({})
    if existing_tickets == 0:
        print("🎫 Creando tickets de ejemplo...")
        
        tickets = [
            {
                "ticket_number": "TK-001",
                "title": "Impresora no funciona",
                "description": "La impresora del área administrativa no imprime",
                "ticket_type": TicketType.INCIDENT,
                "category": TicketCategory.HARDWARE,
                "priority": TicketPriority.MEDIUM,
                "status": TicketStatus.NEW,
                "requester_id": str(admin_user.id),
                "requester_name": "Administrator",
                "requester_email": "admin@example.com",
                "requester_department": "IT",
                "created_by": str(admin_user.id)
            },
            {
                "ticket_number": "TK-002",
                "title": "Solicitud de acceso",
                "description": "Solicitud de acceso al sistema para nuevo empleado",
                "ticket_type": TicketType.REQUEST,
                "category": TicketCategory.ACCESS,
                "priority": TicketPriority.HIGH,
                "status": TicketStatus.ASSIGNED,
                "requester_id": str(admin_user.id),
                "requester_name": "Administrator",
                "requester_email": "admin@example.com",
                "requester_department": "HR",
                "assigned_to": str(admin_user.id),
                "created_by": str(admin_user.id)
            }
        ]
        
        for ticket_data in tickets:
            ticket = ITTicket(**ticket_data)
            await ticket.save()
            print(f"  ✅ Creado: {ticket.title} ({ticket.ticket_number})")
    
    # Crear algunos consumibles básicos
    existing_consumables = await ITConsumable.count({})
    if existing_consumables == 0:
        print("📋 Creando consumibles de ejemplo...")
        
        consumables = [
            {
                "name": "Tinta Impresora HP",
                "description": "Cartucho de tinta negra para impresora HP",
                "category": "Impresión",
                "current_stock": 10,
                "minimum_stock": 3,
                "unit_cost": 25.50,
                "supplier": "Proveedor TI",
                "location": "Almacén IT",
                "created_by": str(admin_user.id)
            },
            {
                "name": "Cable HDMI",
                "description": "Cable HDMI 1.8m",
                "category": "Conectividad",
                "current_stock": 5,
                "minimum_stock": 2,
                "unit_cost": 15.00,
                "supplier": "Proveedor TI",
                "location": "Almacén IT",
                "created_by": str(admin_user.id)
            }
        ]
        
        for consumable_data in consumables:
            consumable = ITConsumable(**consumable_data)
            await consumable.save()
            print(f"  ✅ Creado: {consumable.name}")
    
    print("\n🎉 ¡Datos básicos creados exitosamente!")
    print("📊 Resumen:")
    print(f"   - Activos: {await ITAsset.count({})}")
    print(f"   - Tickets: {await ITTicket.count({})}")
    print(f"   - Consumibles: {await ITConsumable.count({})}")

if __name__ == "__main__":
    asyncio.run(create_basic_data())
