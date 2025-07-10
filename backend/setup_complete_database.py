"""
Script completo para reiniciar la base de datos y crear datos de prueba
para todas las funciones del sistema ERP
"""
import asyncio
from datetime import datetime, timedelta
import random
from beanie import init_beanie
from motor.motor_asyncio import AsyncIOMotorClient

# Importar todos los modelos
from app.models.user import User
from app.models.employee import Employee
from app.models.asset import Asset
from app.models.supplier import Supplier
from app.models.notification import Notification
from app.models.it_asset import ITAsset
from app.models.consumable import Consumable
from app.models.logistics_asset import (
    LogisticsAsset, MaintenanceRecord, FuelRecord, TireRecord, LogisticsDocument,
    LogisticsAssetType, LogisticsAssetStatus, MaintenanceType, MaintenanceStatus, Priority
)
from app.core.config import settings

class ERPDataGenerator:
    def __init__(self):
        self.users = []
        self.employees = []
        self.assets = []
        self.suppliers = []
        self.logistics_assets = []
        
    async def init_database(self):
        """Inicializar conexión a la base de datos"""
        print("🔗 Conectando a MongoDB...")
        client = AsyncIOMotorClient(settings.MONGODB_URL)
        await init_beanie(
            database=client[settings.DATABASE_NAME],
            document_models=[
                User, Employee, Asset, Supplier, Notification, ITAsset, Consumable,
                LogisticsAsset, MaintenanceRecord, FuelRecord, TireRecord, LogisticsDocument
            ]
        )
        return client
    
    async def clear_database(self):
        """Limpiar toda la base de datos"""
        print("🗑️  Limpiando base de datos...")
        
        # Limpiar todas las colecciones
        collections_to_clear = [
            User, Employee, Asset, Supplier, Notification, ITAsset, Consumable,
            LogisticsAsset, MaintenanceRecord, FuelRecord, TireRecord, LogisticsDocument
        ]
        
        for model in collections_to_clear:
            try:
                await model.delete_all()
                print(f"   ✅ {model.__name__} limpiado")
            except Exception as e:
                print(f"   ⚠️  Error limpiando {model.__name__}: {e}")
    
    async def create_users(self):
        """Crear usuarios del sistema"""
        print("👥 Creando usuarios...")
        
        users_data = [
            {
                "email": "admin@company.com",
                "full_name": "Administrador Principal",
                "password_hash": "$2b$12$dummy_hash_admin",
                "is_active": True,
                "is_superuser": True,
                "employee_id": "EMP001",
                "department": "Administración",
                "position": "Administrador del Sistema",
                "role": "admin"
            },
            {
                "email": "manager@company.com",
                "full_name": "María García",
                "password_hash": "$2b$12$dummy_hash_manager",
                "is_active": True,
                "is_superuser": False,
                "employee_id": "EMP002",
                "department": "Gerencia",
                "position": "Gerente General",
                "role": "manager"
            },
            {
                "email": "hr@company.com",
                "full_name": "Carlos Hernández",
                "password_hash": "$2b$12$dummy_hash_hr",
                "is_active": True,
                "is_superuser": False,
                "employee_id": "EMP003",
                "department": "Recursos Humanos",
                "position": "Jefe de RRHH",
                "role": "employee"
            },
            {
                "email": "it@company.com",
                "full_name": "Ana Rodríguez",
                "password_hash": "$2b$12$dummy_hash_it",
                "is_active": True,
                "is_superuser": False,
                "employee_id": "EMP004",
                "department": "Tecnología",
                "position": "Jefe de IT",
                "role": "employee"
            },
            {
                "email": "logistics@company.com",
                "full_name": "Roberto López",
                "password_hash": "$2b$12$dummy_hash_logistics",
                "is_active": True,
                "is_superuser": False,
                "employee_id": "EMP005",
                "department": "Logística",
                "position": "Jefe de Logística",
                "role": "employee"
            }
        ]
        
        for user_data in users_data:
            user_data["created_at"] = datetime.utcnow()
            user_data["updated_at"] = datetime.utcnow()
            user = User(**user_data)
            await user.save()
            self.users.append(user)
            print(f"   ✅ Usuario creado: {user.full_name}")
    
    async def create_employees(self):
        """Crear empleados"""
        print("👨‍💼 Creando empleados...")
        
        departments = ["Administración", "RRHH", "IT", "Logística", "Finanzas", "Operaciones", "Ventas"]
        positions = [
            "Gerente", "Supervisor", "Analista", "Técnico", "Asistente", 
            "Coordinador", "Especialista", "Jefe de Área"
        ]
        
        # Crear empleados adicionales
        for i in range(6, 51):  # 45 empleados más
            dept = random.choice(departments)
            pos = random.choice(positions)
            
            employee_data = {
                "employee_id": f"EMP{i:03d}",
                "first_name": f"Empleado{i}",
                "last_name": f"Apellido{i}",
                "email": f"empleado{i}@company.com",
                "phone": f"555-{1000+i}",
                "department": dept,
                "position": f"{pos} de {dept}",
                "hire_date": datetime.utcnow() - timedelta(days=random.randint(30, 1825)),
                "salary": random.randint(30000, 80000),
                "status": "active",
                "emergency_contact": {
                    "name": f"Contacto{i}",
                    "phone": f"555-{2000+i}",
                    "relationship": "Familiar"
                },
                "address": {
                    "street": f"Calle {i}",
                    "city": "Ciudad Principal",
                    "state": "Estado",
                    "zip_code": f"{10000+i}"
                },
                "created_at": datetime.utcnow(),
                "updated_at": datetime.utcnow()
            }
            
            employee = Employee(**employee_data)
            await employee.save()
            self.employees.append(employee)
        
        print(f"   ✅ {len(self.employees)} empleados creados")
    
    async def create_inventory_items(self):
        """Crear elementos de inventario"""
        print("📦 Creando elementos de inventario...")
        
        categories = ["Oficina", "IT", "Mantenimiento", "Seguridad", "Limpieza", "Mobiliario"]
        
        items_data = [
            # Elementos de oficina
            {"name": "Laptop Dell Inspiron", "category": "IT", "quantity": 25, "unit_price": 800.00},
            {"name": "Monitor Samsung 24''", "category": "IT", "quantity": 30, "unit_price": 250.00},
            {"name": "Teclado inalámbrico", "category": "IT", "quantity": 45, "unit_price": 35.00},
            {"name": "Mouse óptico", "category": "IT", "quantity": 50, "unit_price": 15.00},
            {"name": "Impresora HP LaserJet", "category": "IT", "quantity": 8, "unit_price": 300.00},
            
            # Mobiliario
            {"name": "Escritorio ejecutivo", "category": "Mobiliario", "quantity": 20, "unit_price": 450.00},
            {"name": "Silla ergonómica", "category": "Mobiliario", "quantity": 35, "unit_price": 180.00},
            {"name": "Archivador 4 gavetas", "category": "Mobiliario", "quantity": 15, "unit_price": 220.00},
            
            # Suministros de oficina
            {"name": "Papel bond A4", "category": "Oficina", "quantity": 200, "unit_price": 5.00},
            {"name": "Bolígrafos (caja)", "category": "Oficina", "quantity": 50, "unit_price": 12.00},
            {"name": "Carpetas archivadoras", "category": "Oficina", "quantity": 100, "unit_price": 3.50},
            
            # Mantenimiento
            {"name": "Pintura blanca (galón)", "category": "Mantenimiento", "quantity": 20, "unit_price": 25.00},
            {"name": "Herramientas básicas", "category": "Mantenimiento", "quantity": 10, "unit_price": 150.00},
            {"name": "Bombillas LED", "category": "Mantenimiento", "quantity": 100, "unit_price": 8.00},
            
            # Seguridad
            {"name": "Cámara de seguridad", "category": "Seguridad", "quantity": 12, "unit_price": 120.00},
            {"name": "Extintor ABC", "category": "Seguridad", "quantity": 25, "unit_price": 45.00},
            
            # Limpieza
            {"name": "Desinfectante (litro)", "category": "Limpieza", "quantity": 50, "unit_price": 8.50},
            {"name": "Papel higiénico (paquete)", "category": "Limpieza", "quantity": 80, "unit_price": 15.00},
        ]
        
        for item_data in items_data:
            item_data.update({
                "sku": f"SKU{len(self.inventory_items)+1:04d}",
                "description": f"Descripción detallada de {item_data['name']}",
                "min_stock": max(5, item_data['quantity'] // 5),
                "max_stock": item_data['quantity'] * 2,
                "location": f"Almacén-{random.choice(['A', 'B', 'C'])}-{random.randint(1, 20)}",
                "supplier": f"Proveedor {random.randint(1, 5)}",
                "last_updated": datetime.utcnow(),
                "created_at": datetime.utcnow()
            })
            
            item = InventoryItem(**item_data)
            await item.save()
            self.inventory_items.append(item)
        
        print(f"   ✅ {len(self.inventory_items)} elementos de inventario creados")
    
    async def create_assets(self):
        """Crear activos fijos"""
        print("🏢 Creando activos fijos...")
        
        assets_data = [
            # Equipos de cómputo
            {"name": "Servidor Dell PowerEdge", "category": "IT", "value": 5000.00},
            {"name": "Switch Cisco 24 puertos", "category": "IT", "value": 800.00},
            {"name": "UPS APC 3000VA", "category": "IT", "value": 1200.00},
            {"name": "Rack de servidores", "category": "IT", "value": 2000.00},
            
            # Mobiliario y equipo
            {"name": "Mesa de conferencias", "category": "Mobiliario", "value": 1500.00},
            {"name": "Proyector Epson", "category": "Oficina", "value": 800.00},
            {"name": "Sistema de sonido", "category": "Oficina", "value": 1200.00},
            
            # Vehículos (algunos)
            {"name": "Vehículo Toyota Corolla", "category": "Transporte", "value": 25000.00},
            {"name": "Camioneta Ford F-150", "category": "Transporte", "value": 35000.00},
            
            # Maquinaria
            {"name": "Generador eléctrico", "category": "Equipo", "value": 8000.00},
            {"name": "Compresor de aire", "category": "Equipo", "value": 3000.00},
        ]
        
        for i, asset_data in enumerate(assets_data):
            asset_data.update({
                "asset_tag": f"ASSET{i+1:04d}",
                "serial_number": f"SN{random.randint(100000, 999999)}",
                "description": f"Descripción detallada de {asset_data['name']}",
                "location": f"Oficina-{random.choice(['Principal', 'Sucursal-A', 'Sucursal-B'])}",
                "assigned_to": random.choice(self.employees).employee_id if self.employees else None,
                "purchase_date": datetime.utcnow() - timedelta(days=random.randint(30, 1095)),
                "warranty_expiry": datetime.utcnow() + timedelta(days=random.randint(30, 730)),
                "status": random.choice(["active", "maintenance", "inactive"]),
                "condition": random.choice(["excellent", "good", "fair", "poor"]),
                "created_at": datetime.utcnow(),
                "updated_at": datetime.utcnow()
            })
            
            asset = Asset(**asset_data)
            await asset.save()
            self.assets.append(asset)
        
        print(f"   ✅ {len(self.assets)} activos fijos creados")
    
    async def create_suppliers(self):
        """Crear proveedores"""
        print("🏪 Creando proveedores...")
        
        suppliers_data = [
            {
                "name": "Tecnología Total S.A.",
                "category": "IT",
                "contact_person": "Juan Pérez",
                "email": "ventas@tecnologiatotal.com",
                "phone": "555-1001",
                "address": "Av. Principal 123, Ciudad"
            },
            {
                "name": "Oficinas y Más",
                "category": "Oficina",
                "contact_person": "María González",
                "email": "contacto@oficinasymas.com",
                "phone": "555-1002",
                "address": "Calle Comercial 456, Ciudad"
            },
            {
                "name": "Mantenimiento Profesional",
                "category": "Mantenimiento",
                "contact_person": "Carlos Ruiz",
                "email": "info@mantprof.com",
                "phone": "555-1003",
                "address": "Industrial 789, Ciudad"
            },
            {
                "name": "Seguridad Integral",
                "category": "Seguridad",
                "contact_person": "Ana López",
                "email": "seguridad@integral.com",
                "phone": "555-1004",
                "address": "Zona Segura 321, Ciudad"
            },
            {
                "name": "Limpieza Express",
                "category": "Limpieza",
                "contact_person": "Roberto Silva",
                "email": "limpieza@express.com",
                "phone": "555-1005",
                "address": "Av. Limpia 654, Ciudad"
            }
        ]
        
        for supplier_data in suppliers_data:
            supplier_data.update({
                "supplier_code": f"PROV{len(self.suppliers)+1:03d}",
                "tax_id": f"20{random.randint(100000000, 999999999)}1",
                "is_active": True,
                "rating": random.randint(3, 5),
                "payment_terms": random.choice(["30 días", "45 días", "60 días", "Contado"]),
                "created_at": datetime.utcnow(),
                "updated_at": datetime.utcnow()
            })
            
            supplier = Supplier(**supplier_data)
            await supplier.save()
            self.suppliers.append(supplier)
        
        print(f"   ✅ {len(self.suppliers)} proveedores creados")
    
    async def create_logistics_data(self):
        """Crear datos de logística completos"""
        print("🚛 Creando datos de logística...")
        
        # Crear activos de logística
        logistics_assets_data = [
            {
                "asset_code": "VH-001",
                "name": "Camioneta Ford F-150",
                "asset_type": LogisticsAssetType.VEHICLE,
                "status": LogisticsAssetStatus.ACTIVE,
                "brand": "Ford",
                "model": "F-150",
                "year": 2022,
                "location": "Sede Principal",
                "department": "Logística",
                "assigned_to": "Roberto López",
                "license_plate": "ABC-123",
                "vin_number": "1FTFW1ET5NFC12345",
                "fuel_type": "Gasolina",
                "purchase_date": datetime.utcnow() - timedelta(days=365),
                "purchase_price": 35000.00,
                "current_value": 30000.00,
                "mileage": 15000.0,
                "insurance_expiry": datetime.utcnow() + timedelta(days=90),
                "last_maintenance": datetime.utcnow() - timedelta(days=30),
                "next_maintenance": datetime.utcnow() + timedelta(days=60),
            },
            {
                "asset_code": "VH-002",
                "name": "Camión Volvo FH16",
                "asset_type": LogisticsAssetType.VEHICLE,
                "status": LogisticsAssetStatus.MAINTENANCE,
                "brand": "Volvo",
                "model": "FH16",
                "year": 2021,
                "location": "Taller Principal",
                "department": "Logística",
                "assigned_to": "Miguel Santos",
                "license_plate": "DEF-456",
                "vin_number": "YV2XTT25XJB123456",
                "fuel_type": "Diesel",
                "purchase_date": datetime.utcnow() - timedelta(days=500),
                "purchase_price": 85000.00,
                "current_value": 75000.00,
                "mileage": 45000.0,
                "insurance_expiry": datetime.utcnow() + timedelta(days=120),
                "last_maintenance": datetime.utcnow() - timedelta(days=5),
                "next_maintenance": datetime.utcnow() + timedelta(days=85),
            },
            {
                "asset_code": "EB-001",
                "name": "Lancha Patrulla Yamaha",
                "asset_type": LogisticsAssetType.BOAT,
                "status": LogisticsAssetStatus.ACTIVE,
                "brand": "Yamaha",
                "model": "242 Limited S",
                "year": 2023,
                "location": "Puerto Principal",
                "department": "Operaciones Marítimas",
                "assigned_to": "Carlos Marino",
                "purchase_date": datetime.utcnow() - timedelta(days=180),
                "purchase_price": 65000.00,
                "current_value": 62000.00,
                "fuel_type": "Gasolina",
            },
            {
                "asset_code": "AC-001",
                "name": "Aire Acondicionado Central Carrier",
                "asset_type": LogisticsAssetType.AIR_CONDITIONING,
                "status": LogisticsAssetStatus.ACTIVE,
                "brand": "Carrier",
                "model": "30GTN080",
                "year": 2020,
                "location": "Edificio Principal",
                "department": "Mantenimiento",
                "assigned_to": "Luis Técnico",
                "purchase_date": datetime.utcnow() - timedelta(days=800),
                "purchase_price": 15000.00,
                "current_value": 12000.00,
            },
            {
                "asset_code": "AC-002",
                "name": "Aire Acondicionado Split LG",
                "asset_type": LogisticsAssetType.AIR_CONDITIONING,
                "status": LogisticsAssetStatus.ACTIVE,
                "brand": "LG",
                "model": "Dual Cool",
                "year": 2022,
                "location": "Oficinas Administrativas",
                "department": "Administración",
                "purchase_date": datetime.utcnow() - timedelta(days=300),
                "purchase_price": 800.00,
                "current_value": 650.00,
            },
            {
                "asset_code": "WM-001",
                "name": "Soldadora Miller Maxstar 210",
                "asset_type": LogisticsAssetType.WELDING_MACHINE,
                "status": LogisticsAssetStatus.ACTIVE,
                "brand": "Miller",
                "model": "Maxstar 210",
                "year": 2021,
                "location": "Taller de Soldadura",
                "department": "Mantenimiento",
                "assigned_to": "Pedro Soldador",
                "purchase_date": datetime.utcnow() - timedelta(days=600),
                "purchase_price": 2500.00,
                "current_value": 2200.00,
            }
        ]
        
        # Crear activos de logística
        for asset_data in logistics_assets_data:
            asset_data.update({
                "description": f"Descripción detallada de {asset_data['name']}",
                "is_active": True,
                "created_by": str(self.users[0].id),
                "created_at": datetime.utcnow(),
                "updated_at": datetime.utcnow()
            })
            
            asset = LogisticsAsset(**asset_data)
            await asset.save()
            self.logistics_assets.append(asset)
        
        print(f"   ✅ {len(self.logistics_assets)} activos de logística creados")
        
        # Crear registros de mantenimiento
        maintenance_count = 0
        for asset in self.logistics_assets:
            # 2-3 registros de mantenimiento por activo
            for i in range(random.randint(2, 3)):
                maintenance_data = {
                    "asset_id": str(asset.id),
                    "type": random.choice([MaintenanceType.PREVENTIVE, MaintenanceType.CORRECTIVE]),
                    "status": random.choice([MaintenanceStatus.COMPLETED, MaintenanceStatus.SCHEDULED, MaintenanceStatus.IN_PROGRESS]),
                    "title": f"Mantenimiento {random.choice(['preventivo', 'correctivo'])} - {asset.name}",
                    "description": f"Descripción del mantenimiento realizado en {asset.name}",
                    "scheduled_date": datetime.utcnow() + timedelta(days=random.randint(-30, 90)),
                    "completed_date": datetime.utcnow() - timedelta(days=random.randint(1, 30)) if random.choice([True, False]) else None,
                    "technician": random.choice(["Juan Mecánico", "Pedro Técnico", "Luis Especialista"]),
                    "workshop": "Taller Principal",
                    "cost": random.uniform(200, 1500),
                    "mileage_at_maintenance": asset.mileage if asset.mileage else None,
                    "parts_replaced": random.sample(["Filtro de aceite", "Aceite de motor", "Filtro de aire", "Bujías", "Correa", "Pastillas de freno"], random.randint(1, 3)),
                    "documents": [],
                    "notes": f"Mantenimiento realizado según programa establecido",
                    "next_maintenance_date": datetime.utcnow() + timedelta(days=random.randint(60, 120)),
                    "created_by": str(self.users[0].id),
                    "created_at": datetime.utcnow(),
                    "updated_at": datetime.utcnow()
                }
                
                maintenance = MaintenanceRecord(**maintenance_data)
                await maintenance.save()
                maintenance_count += 1
        
        print(f"   ✅ {maintenance_count} registros de mantenimiento creados")
        
        # Crear registros de combustible (solo para vehículos y embarcaciones)
        fuel_count = 0
        for asset in self.logistics_assets:
            if asset.asset_type in [LogisticsAssetType.VEHICLE, LogisticsAssetType.BOAT]:
                # 3-5 registros de combustible por vehículo
                for i in range(random.randint(3, 5)):
                    fuel_data = {
                        "asset_id": str(asset.id),
                        "date": datetime.utcnow() - timedelta(days=random.randint(1, 60)),
                        "fuel_type": asset.fuel_type or "Gasolina",
                        "quantity": random.uniform(30, 80),
                        "unit_price": random.uniform(1.0, 1.5),
                        "total_cost": 0,  # Se calculará después
                        "odometer_reading": (asset.mileage or 10000) + random.randint(-1000, 1000),
                        "fuel_station": random.choice(["Shell Centro", "Texaco Norte", "Mobil Sur", "Primax Este"]),
                        "driver": asset.assigned_to or "Conductor",
                        "receipt_number": f"REC-{random.randint(10000, 99999)}",
                        "notes": f"Carga de combustible para {asset.name}",
                        "created_by": str(self.users[0].id),
                        "created_at": datetime.utcnow(),
                        "updated_at": datetime.utcnow()
                    }
                    
                    fuel_data["total_cost"] = fuel_data["quantity"] * fuel_data["unit_price"]
                    
                    fuel = FuelRecord(**fuel_data)
                    await fuel.save()
                    fuel_count += 1
        
        print(f"   ✅ {fuel_count} registros de combustible creados")
        
        # Crear registros de llantas (solo para vehículos)
        tire_count = 0
        tire_positions = ["front_left", "front_right", "rear_left", "rear_right", "spare"]
        
        for asset in self.logistics_assets:
            if asset.asset_type == LogisticsAssetType.VEHICLE:
                # 4-5 llantas por vehículo
                for position in random.sample(tire_positions, random.randint(4, 5)):
                    tire_data = {
                        "asset_id": str(asset.id),
                        "tire_position": position,
                        "tire_brand": random.choice(["Michelin", "Bridgestone", "Goodyear", "Continental"]),
                        "tire_model": random.choice(["Primacy", "Turanza", "Eagle", "ContiPro"]),
                        "tire_size": random.choice(["205/55R16", "225/60R17", "235/65R18", "265/70R17"]),
                        "installation_date": datetime.utcnow() - timedelta(days=random.randint(30, 365)),
                        "installation_mileage": (asset.mileage or 10000) - random.randint(1000, 5000),
                        "removal_mileage": None,
                        "removal_date": None,
                        "removal_reason": None,
                        "cost": random.uniform(80, 250),
                        "supplier": random.choice(self.suppliers).name if self.suppliers else "Proveedor",
                        "is_active": True,
                        "created_at": datetime.utcnow()
                    }
                    
                    tire = TireRecord(**tire_data)
                    await tire.save()
                    tire_count += 1
        
        print(f"   ✅ {tire_count} registros de llantas creados")
        
        # Crear documentos de logística (seguros, permisos, etc.)
        document_count = 0
        for asset in self.logistics_assets:
            # 1-2 documentos por activo
            for i in range(random.randint(1, 2)):
                doc_type = random.choice(["insurance_policy", "registration", "permit", "inspection"])
                
                document_data = {
                    "asset_id": str(asset.id),
                    "document_type": doc_type,
                    "title": f"{doc_type.replace('_', ' ').title()} - {asset.name}",
                    "document_number": f"DOC-{random.randint(100000, 999999)}",
                    "issuer": random.choice(["Seguros Generales", "MTOP", "Municipio", "Ministerio"]),
                    "issue_date": datetime.utcnow() - timedelta(days=random.randint(30, 365)),
                    "expiry_date": datetime.utcnow() + timedelta(days=random.randint(90, 730)),
                    "amount": random.uniform(500, 3000) if doc_type == "insurance_policy" else None,
                    "currency": "USD",
                    "status": "active",
                    "description": f"Documento {doc_type} para {asset.name}",
                    "notes": f"Notas adicionales del documento",
                    "created_by": str(self.users[0].id),
                    "created_at": datetime.utcnow(),
                    "updated_at": datetime.utcnow()
                }
                
                document = LogisticsDocument(**document_data)
                await document.save()
                document_count += 1
        
        print(f"   ✅ {document_count} documentos de logística creados")
    
    async def create_notifications(self):
        """Crear notificaciones del sistema"""
        print("🔔 Creando notificaciones...")
        
        notification_types = [
            ("maintenance_due", "Mantenimiento programado"),
            ("document_expiry", "Documento por vencer"),
            ("inventory_low", "Stock bajo en inventario"),
            ("new_employee", "Nuevo empleado registrado"),
            ("asset_assigned", "Activo asignado"),
        ]
        
        for i in range(20):
            notif_type, title_base = random.choice(notification_types)
            
            notification_data = {
                "title": f"{title_base} #{i+1}",
                "message": f"Mensaje de notificación para {title_base.lower()}",
                "type": notif_type,
                "priority": random.choice(["low", "medium", "high"]),
                "user_id": str(random.choice(self.users).id),
                "is_read": random.choice([True, False]),
                "created_at": datetime.utcnow() - timedelta(days=random.randint(0, 30)),
                "metadata": {"source": "system", "auto_generated": True}
            }
            
            notification = Notification(**notification_data)
            await notification.save()
        
        print(f"   ✅ 20 notificaciones creadas")
    
    async def run_complete_setup(self):
        """Ejecutar el setup completo de la base de datos"""
        print("\n" + "="*60)
        print("🚀 INICIANDO SETUP COMPLETO DE LA BASE DE DATOS ERP")
        print("="*60)
        
        client = await self.init_database()
        
        try:
            # Paso 1: Limpiar base de datos
            await self.clear_database()
            
            # Paso 2: Crear datos base
            await self.create_users()
            await self.create_employees()
            
            # Paso 3: Crear datos de inventario y activos
            await self.create_inventory_items()
            await self.create_assets()
            await self.create_suppliers()
            
            # Paso 4: Crear datos de logística
            await self.create_logistics_data()
            
            # Paso 5: Crear notificaciones
            await self.create_notifications()
            
            # Resumen final
            print("\n" + "="*60)
            print("🎉 SETUP COMPLETO EXITOSO!")
            print("="*60)
            print(f"👥 Usuarios creados: {len(self.users)}")
            print(f"👨‍💼 Empleados creados: {len(self.employees)}")
            print(f"📦 Elementos de inventario: {len(self.inventory_items)}")
            print(f"🏢 Activos fijos: {len(self.assets)}")
            print(f"🏪 Proveedores: {len(self.suppliers)}")
            print(f"🚛 Activos de logística: {len(self.logistics_assets)}")
            print(f"🔔 Notificaciones: 20")
            print("\n🔐 Credenciales de acceso:")
            print("   Admin: admin@company.com")
            print("   Manager: manager@company.com")
            print("   HR: hr@company.com")
            print("   IT: it@company.com")
            print("   Logistics: logistics@company.com")
            print("   Password para todos: 'password' (cambiar en producción)")
            print("\n✅ El sistema está listo para usar!")
            
        except Exception as e:
            print(f"\n❌ Error durante el setup: {e}")
            raise
        finally:
            client.close()

async def main():
    """Función principal"""
    generator = ERPDataGenerator()
    await generator.run_complete_setup()

if __name__ == "__main__":
    asyncio.run(main())
