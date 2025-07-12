import motor.motor_asyncio
from beanie import init_beanie
from app.core.config import settings

# MongoDB client
client = motor.motor_asyncio.AsyncIOMotorClient(settings.MONGODB_URL)
database = client[settings.DATABASE_NAME]

async def init_database():
    """Initialize the database and set up Beanie ODM"""
    from app.models.user import User
    from app.models.employee import Employee
    from app.models.asset import Asset
    from app.models.asset_custody import AssetCustody
    from app.models.asset_photo import AssetPhoto
    from app.models.tool_loan import ToolLoan
    from app.models.consumable import Consumable
    from app.models.vehicle_exit import VehicleExit
    from app.models.attendance import Attendance
    from app.models.audit_log import AuditLog
    
    # Modelos del módulo de TI
    from app.models.it_asset import ITAsset
    from app.models.it_ticket import ITTicket
    from app.models.it_maintenance import ITMaintenance
    from app.models.it_consumable import ITConsumable, StockMovement
    
    # Modelos del módulo de compras
    from app.models.supplier import Supplier
    from app.models.quotation import Quotation
    from app.models.requisition import Requisition
    from app.models.warranty import Warranty
    from app.models.supplier_account_statement import SupplierAccountStatement
    
    # Modelos de notificaciones
    from app.models.notification import Notification, NotificationSettings
    
    # Modelos de logística
    from app.models.logistics_asset import LogisticsAsset, MaintenanceRecord, FuelRecord, TireRecord, LogisticsDocument, InsurancePolicy
    
    await init_beanie(
        database=database,
        document_models=[
            User,
            Employee,
            Asset,
            AssetCustody,
            AssetPhoto,
            ToolLoan,
            Consumable,
            VehicleExit,
            Attendance,
            AuditLog,
            # Modelos de TI
            ITAsset,
            ITTicket,
            ITMaintenance,
            ITConsumable,
            StockMovement,
            # Modelos de compras
            Supplier,
            Quotation,
            Requisition,
            Warranty,
            SupplierAccountStatement,
            # Modelos de notificaciones
            Notification,
            NotificationSettings,
            # Modelos de logística
            LogisticsAsset,
            MaintenanceRecord,
            FuelRecord,
            TireRecord,
            LogisticsDocument,
            InsurancePolicy,
        ]
    )
