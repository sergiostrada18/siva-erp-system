from fastapi import APIRouter, Depends, HTTPException, status, Query
from typing import Any, List, Optional
from datetime import datetime, date
from app.core.security import get_current_user
from app.models.user import User

router = APIRouter()

# Mock data for development
mock_purchase_orders = [
    {
        "id": 1,
        "orderNumber": "PO-001",
        "supplierId": 1,
        "supplierName": "Proveedor ABC",
        "orderDate": "2024-01-15",
        "expectedDate": "2024-01-30",
        "status": "pending",
        "total": 15000.0,
        "items": [
            {"name": "Laptops HP", "quantity": 5, "unitPrice": 2500.0, "subtotal": 12500.0},
            {"name": "Cables de red", "quantity": 10, "unitPrice": 250.0, "subtotal": 2500.0}
        ]
    },
    {
        "id": 2,
        "orderNumber": "PO-002",
        "supplierId": 2,
        "supplierName": "Tech Solutions",
        "orderDate": "2024-01-20",
        "expectedDate": "2024-02-05",
        "status": "approved",
        "total": 8500.0,
        "items": [
            {"name": "Monitors 24\"", "quantity": 6, "unitPrice": 1200.0, "subtotal": 7200.0},
            {"name": "Teclados", "quantity": 10, "unitPrice": 130.0, "subtotal": 1300.0}
        ]
    }
]

mock_suppliers = [
    {
        "id": 1,
        "name": "Proveedor ABC",
        "email": "contacto@proveedorabc.com",
        "phone": "+1234567890",
        "address": "123 Main St, Ciudad",
        "category": "Tecnología",
        "status": "active",
        "rating": 4.5,
        "totalOrders": 15
    },
    {
        "id": 2,
        "name": "Tech Solutions",
        "email": "info@techsolutions.com",
        "phone": "+1987654321",
        "address": "456 Tech Ave, Ciudad",
        "category": "Hardware",
        "status": "active",
        "rating": 4.8,
        "totalOrders": 23
    }
]

mock_requests = [
    {
        "id": 1,
        "requestNumber": "REQ-001",
        "requestedBy": "Juan Pérez",
        "department": "IT",
        "requestDate": "2024-01-10",
        "priority": "medium",
        "status": "pending",
        "description": "Equipos de cómputo para nuevos empleados",
        "items": [
            {"name": "Laptop", "quantity": 3, "estimatedPrice": 2500.0},
            {"name": "Monitor", "quantity": 3, "estimatedPrice": 1200.0}
        ],
        "totalEstimated": 11100.0
    },
    {
        "id": 2,
        "requestNumber": "REQ-002",
        "requestedBy": "María García",
        "department": "Administración",
        "requestDate": "2024-01-12",
        "priority": "high",
        "status": "approved",
        "description": "Material de oficina",
        "items": [
            {"name": "Papel A4", "quantity": 50, "estimatedPrice": 10.0},
            {"name": "Tinta para impresora", "quantity": 10, "estimatedPrice": 45.0}
        ],
        "totalEstimated": 950.0
    }
]

# Purchase Orders endpoints
@router.get("/orders", response_model=List[dict])
async def get_purchase_orders(
    current_user: User = Depends(get_current_user)
) -> Any:
    """Get all purchase orders"""
    return mock_purchase_orders

@router.post("/orders", response_model=dict)
async def create_purchase_order(
    order_data: dict,
    current_user: User = Depends(get_current_user)
) -> Any:
    """Create a new purchase order"""
    new_order = {
        "id": len(mock_purchase_orders) + 1,
        **order_data,
        "orderDate": datetime.now().isoformat()
    }
    mock_purchase_orders.append(new_order)
    return new_order

@router.put("/orders/{order_id}", response_model=dict)
async def update_purchase_order(
    order_id: int,
    order_data: dict,
    current_user: User = Depends(get_current_user)
) -> Any:
    """Update a purchase order"""
    for i, order in enumerate(mock_purchase_orders):
        if order["id"] == order_id:
            mock_purchase_orders[i] = {**order, **order_data}
            return mock_purchase_orders[i]
    raise HTTPException(status_code=404, detail="Purchase order not found")

@router.put("/orders/{order_id}/approve", response_model=dict)
async def approve_purchase_order(
    order_id: int,
    current_user: User = Depends(get_current_user)
) -> Any:
    """Approve a purchase order"""
    for order in mock_purchase_orders:
        if order["id"] == order_id:
            order["status"] = "approved"
            return order
    raise HTTPException(status_code=404, detail="Purchase order not found")

# Suppliers endpoints
@router.get("/suppliers", response_model=List[dict])
async def get_suppliers(
    current_user: User = Depends(get_current_user)
) -> Any:
    """Get all suppliers"""
    return mock_suppliers

@router.post("/suppliers", response_model=dict)
async def create_supplier(
    supplier_data: dict,
    current_user: User = Depends(get_current_user)
) -> Any:
    """Create a new supplier"""
    new_supplier = {
        "id": len(mock_suppliers) + 1,
        **supplier_data,
        "status": "active",
        "rating": 0.0,
        "totalOrders": 0
    }
    mock_suppliers.append(new_supplier)
    return new_supplier

@router.put("/suppliers/{supplier_id}", response_model=dict)
async def update_supplier(
    supplier_id: int,
    supplier_data: dict,
    current_user: User = Depends(get_current_user)
) -> Any:
    """Update a supplier"""
    for i, supplier in enumerate(mock_suppliers):
        if supplier["id"] == supplier_id:
            mock_suppliers[i] = {**supplier, **supplier_data}
            return mock_suppliers[i]
    raise HTTPException(status_code=404, detail="Supplier not found")

@router.put("/suppliers/{supplier_id}/toggle-status", response_model=dict)
async def toggle_supplier_status(
    supplier_id: int,
    current_user: User = Depends(get_current_user)
) -> Any:
    """Toggle supplier status (active/inactive)"""
    for supplier in mock_suppliers:
        if supplier["id"] == supplier_id:
            supplier["status"] = "inactive" if supplier["status"] == "active" else "active"
            return supplier
    raise HTTPException(status_code=404, detail="Supplier not found")

# Requests endpoints
@router.get("/requests", response_model=List[dict])
async def get_purchase_requests(
    current_user: User = Depends(get_current_user)
) -> Any:
    """Get all purchase requests"""
    return mock_requests

@router.post("/requests", response_model=dict)
async def create_purchase_request(
    request_data: dict,
    current_user: User = Depends(get_current_user)
) -> Any:
    """Create a new purchase request"""
    new_request = {
        "id": len(mock_requests) + 1,
        **request_data,
        "requestDate": datetime.now().isoformat(),
        "status": "pending"
    }
    mock_requests.append(new_request)
    return new_request

@router.put("/requests/{request_id}/approve", response_model=dict)
async def approve_purchase_request(
    request_id: int,
    current_user: User = Depends(get_current_user)
) -> Any:
    """Approve a purchase request"""
    for request in mock_requests:
        if request["id"] == request_id:
            request["status"] = "approved"
            return request
    raise HTTPException(status_code=404, detail="Purchase request not found")

@router.post("/requests/{request_id}/convert-to-order", response_model=dict)
async def convert_request_to_order(
    request_id: int,
    order_data: dict,
    current_user: User = Depends(get_current_user)
) -> Any:
    """Convert a purchase request to a purchase order"""
    for request in mock_requests:
        if request["id"] == request_id:
            new_order = {
                "id": len(mock_purchase_orders) + 1,
                "orderNumber": f"PO-{len(mock_purchase_orders) + 1:03d}",
                "requestId": request_id,
                **order_data,
                "orderDate": datetime.now().isoformat(),
                "status": "pending"
            }
            mock_purchase_orders.append(new_order)
            request["status"] = "converted"
            return new_order
    raise HTTPException(status_code=404, detail="Purchase request not found")

# Stats endpoint
@router.get("/stats", response_model=dict)
async def get_procurement_stats(
    current_user: User = Depends(get_current_user)
) -> Any:
    """Get procurement statistics"""
    total_orders = len(mock_purchase_orders)
    pending_orders = len([o for o in mock_purchase_orders if o["status"] == "pending"])
    approved_orders = len([o for o in mock_purchase_orders if o["status"] == "approved"])
    total_value = sum(o["total"] for o in mock_purchase_orders)
    
    total_requests = len(mock_requests)
    pending_requests = len([r for r in mock_requests if r["status"] == "pending"])
    
    return {
        "totalOrders": total_orders,
        "pendingOrders": pending_orders,
        "approvedOrders": approved_orders,
        "totalValue": total_value,
        "totalRequests": total_requests,
        "pendingRequests": pending_requests,
        "totalSuppliers": len(mock_suppliers),
        "activeSuppliers": len([s for s in mock_suppliers if s["status"] == "active"])
    }
