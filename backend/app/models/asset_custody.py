from beanie import Document
from pydantic import Field
from typing import Optional, List
from datetime import datetime
from enum import Enum

class CustodyStatus(str, Enum):
    ACTIVE = "activo"
    RETURNED = "devuelto"
    LOST = "perdido"
    DAMAGED = "dañado"

class CustodyType(str, Enum):
    ASSIGNMENT = "asignacion"
    TEMPORARY_LOAN = "prestamo_temporal"
    PERMANENT_ASSIGNMENT = "asignacion_permanente"

class AssetStatus(str, Enum):
    ACTIVE = "activo"
    RETURNED = "devuelto"
    LOST = "perdido"
    DAMAGED = "dañado"

class CustodyAssetDetail(dict):
    """Detalle de un activo en resguardo"""
    asset_code: str
    asset_name: str
    asset_type: str
    asset_description: Optional[str] = None
    status: AssetStatus = AssetStatus.ACTIVE
    returned_date: Optional[datetime] = None
    return_notes: Optional[str] = None

class AssetCustody(Document):
    """Modelo para el control de resguardos de activos"""
    
    # Información básica
    custody_id: str = Field(..., description="ID único del resguardo")
    employee_id: str = Field(..., description="ID del empleado responsable")
    asset_codes: List[str] = Field(..., description="Códigos de los activos actualmente en resguardo")
    
    # Registro detallado de todos los activos (mantiene historial)
    assets_detail: List[dict] = Field(default_factory=list, description="Registro detallado de todos los activos asignados")
    
    # Tipo y estado
    custody_type: CustodyType = CustodyType.ASSIGNMENT
    status: CustodyStatus = CustodyStatus.ACTIVE
    
    # Fechas
    assignment_date: datetime = Field(default_factory=datetime.utcnow)
    expected_return_date: Optional[datetime] = None
    actual_return_date: Optional[datetime] = None
    
    # Responsables
    assigned_by: str = Field(..., description="ID del usuario que asignó")
    received_by: Optional[str] = Field(None, description="ID del usuario que recibió la devolución")
    
    # Condiciones
    assignment_condition: Optional[str] = Field(None, description="Condición al momento de la asignación")
    return_condition: Optional[str] = Field(None, description="Condición al momento de la devolución")
    
    # Documentación
    assignment_notes: Optional[str] = None
    return_notes: Optional[str] = None
    digital_signature: Optional[str] = Field(None, description="Firma digital del empleado")
    receipt_url: Optional[str] = Field(None, description="URL del comprobante digital")
    
    # Auditoria
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    
    class Settings:
        name = "asset_custody"
        indexes = [
            "employee_id",
            "status",
            "assignment_date",
            "custody_type"
        ]
