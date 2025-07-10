from beanie import Document
from pydantic import Field
from typing import Optional
from datetime import datetime, date, time
from enum import Enum

class AttendanceType(str, Enum):
    ENTRY = "entrada"
    EXIT = "salida"
    BREAK_START = "inicio_descanso"
    BREAK_END = "fin_descanso"

class Attendance(Document):
    employee_id: str = Field(..., description="ID del empleado")
    attendance_date: date = Field(..., description="Fecha de asistencia")
    attendance_time: time = Field(..., description="Hora del registro")
    attendance_type: AttendanceType
    
    # Información del reloj checador
    device_id: Optional[str] = Field(None, description="ID del dispositivo de registro")
    raw_data: Optional[str] = Field(None, description="Datos raw del reloj checador")
    
    # Procesamiento
    is_processed: bool = False
    processed_at: Optional[datetime] = None
    notes: Optional[str] = None
    
    created_at: datetime = Field(default_factory=datetime.utcnow)
    
    class Settings:
        name = "attendance"
        indexes = [
            "employee_id",
            "attendance_date",
            "attendance_type",
            "is_processed",
        ]
