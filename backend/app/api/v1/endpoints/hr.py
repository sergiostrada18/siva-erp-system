from fastapi import APIRouter, Depends, HTTPException, status, Query
from typing import Any, List, Optional
from datetime import datetime, date
from beanie import PydanticObjectId

from app.models.employee import Employee
from app.models.attendance import Attendance
from app.models.user import User

from app.core.security import get_current_user
from fastapi import Request
from app.services.audit_service import AuditService, ActionType

router = APIRouter()

@router.get("/employees", response_model=List[dict])
async def get_employees(
    skip: int = 0,
    limit: int = 100,
    department: Optional[str] = Query(None, description="Filtrar por departamento"),
    position: Optional[str] = Query(None, description="Filtrar por puesto"),
    current_user: User = Depends(get_current_user)
) -> Any:
    """
    Retrieve employees with filters
    """
    query = Employee.find()
    
    if department:
        query = query.find(Employee.department == department)
    if position:
        query = query.find(Employee.position == position)
    
    employees = await query.skip(skip).limit(limit).to_list()
    
    # Convert to dict for response
    employees_data = []
    for emp in employees:
        emp_dict = emp.dict()
        emp_dict["id"] = str(emp_dict.get("id", ""))
        employees_data.append(emp_dict)
    
    return employees_data

@router.post("/employees", response_model=dict)
async def create_employee(
    employee_data: dict,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Create new employee
    """
    try:
        # Check if employee_id already exists
        existing = await Employee.find_one(Employee.employee_id == employee_data.get("employee_id"))
        if existing:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="El número de empleado ya existe"
            )
        
        # Create new employee
        employee = Employee(**employee_data)
        await employee.insert()
        
        result = employee.dict()
        result["id"] = str(result.get("id", ""))

        # Log auditoría
        await AuditService.log_employee_action(
            action_type=ActionType.EMPLOYEE_CREATE,
            employee_id=employee.employee_id,
            employee_name=employee.full_name,
            user=current_user,
            request=request,
            new_values=employee.dict()
        )
        
        return result
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Error al crear empleado: {str(e)}"
        )

@router.get("/employees/{employee_id}", response_model=dict)
async def get_employee(
    employee_id: PydanticObjectId,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Get employee by ID
    """
    employee = await Employee.get(employee_id)
    if not employee:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Empleado no encontrado"
        )
    
    result = employee.dict()
    result["id"] = str(result.get("id", ""))

    # Log auditoría
    await AuditService.log_employee_action(
        action_type=ActionType.EMPLOYEE_VIEW,
        employee_id=employee.employee_id,
        employee_name=employee.full_name,
        user=current_user,
        request=request
    )
    return result

@router.put("/employees/{employee_id}", response_model=dict)
async def update_employee(
    employee_id: PydanticObjectId,
    employee_data: dict,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Update employee
    """
    employee = await Employee.get(employee_id)
    if not employee:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Empleado no encontrado"
        )
    
    # Guardar valores anteriores para auditoría
    old_values = employee.dict()

    # Update fields
    for field, value in employee_data.items():
        if hasattr(employee, field):
            setattr(employee, field, value)

    await employee.save()

    result = employee.dict()
    result["id"] = str(result.get("id", ""))

    # Log auditoría
    await AuditService.log_employee_action(
        action_type=ActionType.EMPLOYEE_UPDATE,
        employee_id=employee.employee_id,
        employee_name=employee.full_name,
        user=current_user,
        request=request,
        old_values=old_values,
        new_values=employee.dict()
    )
    return result

@router.get("/payroll")
async def get_payroll(
    start_date: Optional[date] = Query(None, description="Fecha de inicio"),
    end_date: Optional[date] = Query(None, description="Fecha de fin"),
    department: Optional[str] = Query(None, description="Departamento"),
    current_user: User = Depends(get_current_user)
) -> Any:
    """
    Get payroll information
    """
    # This would integrate with actual payroll system
    # For now, return a structure for weekly payroll
    
    query_filter = {}
    if department:
        query_filter["department"] = department
    
    employees = await Employee.find(query_filter).to_list()
    
    payroll_data = []
    for employee in employees:
        # Calculate payroll based on attendance and salary
        # This is a simplified example
        payroll_entry = {
            "employee_id": employee.employee_id,
            "full_name": employee.full_name,
            "department": employee.department,
            "position": employee.position,
            "base_salary": employee.salary,
            "regular_hours": 40,  # Standard work week
            "overtime_hours": 0,
            "total_pay": employee.salary,
            "deductions": 0,
            "net_pay": employee.salary
        }
        payroll_data.append(payroll_entry)
    
    return {
        "period": {
            "start_date": start_date,
            "end_date": end_date
        },
        "payroll": payroll_data,
        "total_employees": len(payroll_data)
    }

@router.get("/attendance")
async def get_attendance(
    start_date: Optional[date] = Query(None, description="Fecha de inicio"),
    end_date: Optional[date] = Query(None, description="Fecha de fin"),
    employee_id: Optional[str] = Query(None, description="ID del empleado"),
    current_user: User = Depends(get_current_user)
) -> Any:
    """
    Get attendance records with filters
    """
    query = Attendance.find()
    
    if start_date and end_date:
        query = query.find(
            Attendance.date >= start_date,
            Attendance.date <= end_date
        )
    
    if employee_id:
        query = query.find(Attendance.employee_id == employee_id)
    
    attendance_records = await query.to_list()
    
    # Convert to response format
    attendance_data = []
    for record in attendance_records:
        record_dict = record.dict()
        record_dict["id"] = str(record_dict.get("id", ""))
        attendance_data.append(record_dict)
    
    return {
        "attendance_records": attendance_data,
        "total_records": len(attendance_data)
    }

@router.post("/attendance", response_model=dict)
async def create_attendance_record(
    attendance_data: dict,
    current_user: User = Depends(get_current_user)
) -> Any:
    """
    Create attendance record (manual entry or from time clock)
    """
    try:
        # Validate employee exists
        employee = await Employee.find_one(Employee.employee_id == attendance_data.get("employee_id"))
        if not employee:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Empleado no encontrado"
            )
        
        # Create attendance record
        attendance = Attendance(**attendance_data)
        await attendance.insert()
        
        result = attendance.dict()
        result["id"] = str(result.get("id", ""))
        
        return result
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Error al crear registro de asistencia: {str(e)}"
        )

@router.get("/departments")
async def get_departments(
    current_user: User = Depends(get_current_user)
) -> Any:
    """
    Get list of departments
    """
    # Get unique departments from employees collection
    departments = await Employee.distinct("department")
    return {
        "departments": departments
    }

@router.get("/positions")
async def get_positions(
    department: Optional[str] = Query(None, description="Filtrar por departamento"),
    current_user: User = Depends(get_current_user)
) -> Any:
    """
    Get list of positions, optionally filtered by department
    """
    query = Employee.find()
    if department:
        query = query.find(Employee.department == department)
    
    positions = await query.distinct("position")
    return {
        "positions": positions
    }

# Mock data for overtime and bonuses
mock_overtime_records = [
    {
        "id": 1,
        "employeeId": 1,
        "employeeName": "Juan Pérez",
        "date": "2024-01-15",
        "startTime": "18:00",
        "endTime": "21:00",
        "totalHours": 3.0,
        "rate": 25.0,
        "amount": 75.0,
        "status": "approved",
        "reason": "Proyecto urgente",
        "approvedBy": "Admin",
        "approvedAt": "2024-01-16"
    },
    {
        "id": 2,
        "employeeId": 2,
        "employeeName": "María García",
        "date": "2024-01-20",
        "startTime": "17:30",
        "endTime": "19:30",
        "totalHours": 2.0,
        "rate": 30.0,
        "amount": 60.0,
        "status": "pending",
        "reason": "Reunión con cliente",
        "approvedBy": None,
        "approvedAt": None
    }
]

mock_bonuses = [
    {
        "id": 1,
        "employeeId": 1,
        "employeeName": "Juan Pérez",
        "type": "performance",
        "amount": 1500.0,
        "reason": "Excelente desempeño Q4 2023",
        "status": "approved",
        "date": "2024-01-10",
        "approvedBy": "Admin",
        "approvedAt": "2024-01-11"
    },
    {
        "id": 2,
        "employeeId": 3,
        "employeeName": "Carlos López",
        "type": "goal_achievement",
        "amount": 2000.0,
        "reason": "Cumplimiento de metas de ventas",
        "status": "pending",
        "date": "2024-01-15",
        "approvedBy": None,
        "approvedAt": None
    }
]

# Overtime endpoints
@router.get("/overtime", response_model=List[dict])
async def get_overtime_records(
    employee_id: Optional[int] = Query(None, description="Filtrar por empleado"),
    current_user: User = Depends(get_current_user)
) -> Any:
    """Get overtime records"""
    records = mock_overtime_records
    if employee_id:
        records = [r for r in records if r["employeeId"] == employee_id]
    return records

@router.post("/overtime", response_model=dict)
async def create_overtime_record(
    overtime_data: dict,
    current_user: User = Depends(get_current_user)
) -> Any:
    """Create a new overtime record"""
    new_record = {
        "id": len(mock_overtime_records) + 1,
        **overtime_data,
        "status": "pending",
        "approvedBy": None,
        "approvedAt": None
    }
    mock_overtime_records.append(new_record)
    return new_record

@router.put("/overtime/{record_id}", response_model=dict)
async def update_overtime_record(
    record_id: int,
    overtime_data: dict,
    current_user: User = Depends(get_current_user)
) -> Any:
    """Update an overtime record"""
    for i, record in enumerate(mock_overtime_records):
        if record["id"] == record_id:
            mock_overtime_records[i] = {**record, **overtime_data}
            return mock_overtime_records[i]
    raise HTTPException(status_code=404, detail="Overtime record not found")

@router.put("/overtime/{record_id}/approve", response_model=dict)
async def approve_overtime_record(
    record_id: int,
    current_user: User = Depends(get_current_user)
) -> Any:
    """Approve an overtime record"""
    for record in mock_overtime_records:
        if record["id"] == record_id:
            record["status"] = "approved"
            record["approvedBy"] = current_user.full_name
            record["approvedAt"] = datetime.now().isoformat()
            return record
    raise HTTPException(status_code=404, detail="Overtime record not found")

@router.delete("/overtime/{record_id}", response_model=dict)
async def delete_overtime_record(
    record_id: int,
    current_user: User = Depends(get_current_user)
) -> Any:
    """Delete an overtime record"""
    for i, record in enumerate(mock_overtime_records):
        if record["id"] == record_id:
            deleted_record = mock_overtime_records.pop(i)
            return {"message": "Overtime record deleted", "record": deleted_record}
    raise HTTPException(status_code=404, detail="Overtime record not found")

@router.get("/overtime/employee/{employee_id}", response_model=List[dict])
async def get_employee_overtime_records(
    employee_id: int,
    current_user: User = Depends(get_current_user)
) -> Any:
    """Get overtime records for a specific employee"""
    records = [r for r in mock_overtime_records if r["employeeId"] == employee_id]
    return records

@router.get("/overtime/range", response_model=List[dict])
async def get_overtime_records_by_range(
    start: str = Query(..., description="Start date (YYYY-MM-DD)"),
    end: str = Query(..., description="End date (YYYY-MM-DD)"),
    current_user: User = Depends(get_current_user)
) -> Any:
    """Get overtime records within a date range"""
    # Simple date filtering for mock data
    return mock_overtime_records

@router.get("/overtime/stats", response_model=dict)
async def get_overtime_stats(
    current_user: User = Depends(get_current_user)
) -> Any:
    """Get overtime statistics"""
    total_records = len(mock_overtime_records)
    approved_records = len([r for r in mock_overtime_records if r["status"] == "approved"])
    pending_records = len([r for r in mock_overtime_records if r["status"] == "pending"])
    total_hours = sum(r["totalHours"] for r in mock_overtime_records)
    total_amount = sum(r["amount"] for r in mock_overtime_records)
    
    return {
        "totalRecords": total_records,
        "approvedRecords": approved_records,
        "pendingRecords": pending_records,
        "totalHours": total_hours,
        "totalAmount": total_amount,
        "averageHoursPerRecord": total_hours / total_records if total_records > 0 else 0
    }

# Bonus endpoints
@router.get("/bonuses", response_model=List[dict])
async def get_bonuses(
    employee_id: Optional[int] = Query(None, description="Filtrar por empleado"),
    current_user: User = Depends(get_current_user)
) -> Any:
    """Get bonus records"""
    bonuses = mock_bonuses
    if employee_id:
        bonuses = [b for b in bonuses if b["employeeId"] == employee_id]
    return bonuses

@router.post("/bonuses", response_model=dict)
async def create_bonus(
    bonus_data: dict,
    current_user: User = Depends(get_current_user)
) -> Any:
    """Create a new bonus"""
    new_bonus = {
        "id": len(mock_bonuses) + 1,
        **bonus_data,
        "status": "pending",
        "date": datetime.now().isoformat(),
        "approvedBy": None,
        "approvedAt": None
    }
    mock_bonuses.append(new_bonus)
    return new_bonus

@router.put("/bonuses/{bonus_id}", response_model=dict)
async def update_bonus(
    bonus_id: int,
    bonus_data: dict,
    current_user: User = Depends(get_current_user)
) -> Any:
    """Update a bonus"""
    for i, bonus in enumerate(mock_bonuses):
        if bonus["id"] == bonus_id:
            mock_bonuses[i] = {**bonus, **bonus_data}
            return mock_bonuses[i]
    raise HTTPException(status_code=404, detail="Bonus not found")

@router.put("/bonuses/{bonus_id}/approve", response_model=dict)
async def approve_bonus(
    bonus_id: int,
    current_user: User = Depends(get_current_user)
) -> Any:
    """Approve a bonus"""
    for bonus in mock_bonuses:
        if bonus["id"] == bonus_id:
            bonus["status"] = "approved"
            bonus["approvedBy"] = current_user.full_name
            bonus["approvedAt"] = datetime.now().isoformat()
            return bonus
    raise HTTPException(status_code=404, detail="Bonus not found")

@router.delete("/bonuses/{bonus_id}", response_model=dict)
async def delete_bonus(
    bonus_id: int,
    current_user: User = Depends(get_current_user)
) -> Any:
    """Delete a bonus"""
    for i, bonus in enumerate(mock_bonuses):
        if bonus["id"] == bonus_id:
            deleted_bonus = mock_bonuses.pop(i)
            return {"message": "Bonus deleted", "bonus": deleted_bonus}
    raise HTTPException(status_code=404, detail="Bonus not found")

@router.get("/bonuses/employee/{employee_id}", response_model=List[dict])
async def get_employee_bonuses(
    employee_id: int,
    current_user: User = Depends(get_current_user)
) -> Any:
    """Get bonuses for a specific employee"""
    bonuses = [b for b in mock_bonuses if b["employeeId"] == employee_id]
    return bonuses

@router.get("/bonuses/stats", response_model=dict)
async def get_bonus_stats(
    current_user: User = Depends(get_current_user)
) -> Any:
    """Get bonus statistics"""
    total_bonuses = len(mock_bonuses)
    approved_bonuses = len([b for b in mock_bonuses if b["status"] == "approved"])
    pending_bonuses = len([b for b in mock_bonuses if b["status"] == "pending"])
    total_amount = sum(b["amount"] for b in mock_bonuses)
    
    return {
        "totalBonuses": total_bonuses,
        "approvedBonuses": approved_bonuses,
        "pendingBonuses": pending_bonuses,
        "totalAmount": total_amount,
        "averageAmount": total_amount / total_bonuses if total_bonuses > 0 else 0
    }
