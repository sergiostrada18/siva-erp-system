from fastapi import APIRouter
from app.api.v1.endpoints import (
    auth, users, inventory, crm, finance, hr, custody, files, audit_log,
    it_assets, it_tickets, it_maintenance, it_consumables, it_monitoring, it_dashboard,
    suppliers, quotations, requisitions, warranties, procurement, notifications, logistics
)

api_router = APIRouter()

# Autenticación y usuarios
api_router.include_router(auth.router, prefix="/auth", tags=["authentication"])
api_router.include_router(users.router, prefix="/users", tags=["users"])

# Módulos ERP principales
api_router.include_router(inventory.router, prefix="/inventory", tags=["inventory"])
api_router.include_router(custody.router, prefix="/custody", tags=["custody"])
api_router.include_router(crm.router, prefix="/crm", tags=["crm"])
api_router.include_router(finance.router, prefix="/finance", tags=["finance"])
api_router.include_router(hr.router, prefix="/hr", tags=["hr"])

# Módulo de Compras
api_router.include_router(procurement.router, prefix="/procurement", tags=["procurement"])
api_router.include_router(suppliers.router, prefix="/procurement/suppliers", tags=["procurement-suppliers"])
api_router.include_router(quotations.router, prefix="/procurement/quotations", tags=["procurement-quotations"])
api_router.include_router(requisitions.router, prefix="/procurement/requisitions", tags=["procurement-requisitions"])
api_router.include_router(warranties.router, prefix="/procurement/warranties", tags=["procurement-warranties"])

# Módulo de TI - Todos los endpoints
api_router.include_router(it_assets.router, prefix="/it/assets", tags=["it-assets"])
api_router.include_router(it_tickets.router, prefix="/it/tickets", tags=["it-tickets"])
api_router.include_router(it_maintenance.router, prefix="/it/maintenance", tags=["it-maintenance"])
api_router.include_router(it_consumables.router, prefix="/it/consumables", tags=["it-consumables"])
api_router.include_router(it_monitoring.router, prefix="/it/monitoring", tags=["it-monitoring"])
api_router.include_router(it_dashboard.router, prefix="/it/dashboard", tags=["it-dashboard"])

# Módulo de Logística y Mantenimiento
api_router.include_router(logistics.router, prefix="/logistics", tags=["logistics"])

# Utilidades
api_router.include_router(files.router, prefix="/files", tags=["files"])
api_router.include_router(audit_log.router, prefix="/audit", tags=["audit"])
api_router.include_router(notifications.router, prefix="/notifications", tags=["notifications"])
