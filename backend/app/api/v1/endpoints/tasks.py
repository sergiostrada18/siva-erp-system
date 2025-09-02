from fastapi import APIRouter, Depends, HTTPException, status, Query
from typing import List, Optional
from datetime import datetime
from app.services.task_service import TaskService
from app.models.task import Task, TaskEscalation
from app.schemas.task_schemas import (
    TaskCreate, TaskUpdate, TaskResponse, TaskEscalationResponse,
    DashboardMetricsResponse, TaskProgressUpdate, TaskApproval
)
from app.core.deps import get_current_active_user
from app.models.user import User

router = APIRouter(prefix="/tasks", tags=["Task Management"])

@router.post("/", response_model=TaskResponse, status_code=status.HTTP_201_CREATED)
async def create_task(
    task_data: TaskCreate,
    current_user: User = Depends(get_current_active_user),
    task_service: TaskService = Depends()
):
    """Crear una nueva tarea"""
    try:
        task = await task_service.create_task(task_data.dict(), current_user.id)
        return TaskResponse.from_orm(task)
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

@router.get("/{task_id}", response_model=TaskResponse)
async def get_task(
    task_id: str,
    current_user: User = Depends(get_current_active_user),
    task_service: TaskService = Depends()
):
    """Obtener tarea por ID"""
    try:
        task = await task_service.get_task_by_id(task_id)
        return TaskResponse.from_orm(task)
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(e))

@router.get("/", response_model=List[TaskResponse])
async def get_my_tasks(
    status_filter: Optional[str] = Query(None, description="Filtrar por estado"),
    current_user: User = Depends(get_current_active_user),
    task_service: TaskService = Depends()
):
    """Obtener tareas asignadas al usuario actual"""
    try:
        tasks = await task_service.get_tasks_by_assignee(
            current_user.id, 
            status_filter
        )
        return [TaskResponse.from_orm(task) for task in tasks]
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

@router.get("/overdue/list", response_model=List[TaskResponse])
async def get_overdue_tasks(
    department: Optional[str] = Query(None, description="Filtrar por departamento"),
    current_user: User = Depends(get_current_active_user),
    task_service: TaskService = Depends()
):
    """Obtener tareas vencidas"""
    try:
        tasks = await task_service.get_overdue_tasks(department)
        return [TaskResponse.from_orm(task) for task in tasks]
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

@router.patch("/{task_id}/progress", response_model=TaskResponse)
async def update_task_progress(
    task_id: str,
    progress_data: TaskProgressUpdate,
    current_user: User = Depends(get_current_active_user),
    task_service: TaskService = Depends()
):
    """Actualizar progreso de una tarea"""
    try:
        task = await task_service.update_task_progress(
            task_id, 
            progress_data.progress_percentage,
            progress_data.notes
        )
        return TaskResponse.from_orm(task)
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

@router.post("/{task_id}/escalate", response_model=TaskEscalationResponse)
async def escalate_task(
    task_id: str,
    reason: str,
    current_user: User = Depends(get_current_active_user),
    task_service: TaskService = Depends()
):
    """Escalar una tarea al siguiente nivel"""
    try:
        escalation = await task_service.escalate_task(task_id, current_user.id, reason)
        return TaskEscalationResponse.from_orm(escalation)
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

@router.patch("/{task_id}/approve", response_model=TaskResponse)
async def approve_task(
    task_id: str,
    approval_data: TaskApproval,
    current_user: User = Depends(get_current_active_user),
    task_service: TaskService = Depends()
):
    """Aprobar o rechazar una tarea"""
    try:
        task = await task_service.approve_task(
            task_id, 
            current_user.id, 
            approval_data.approved,
            approval_data.comments
        )
        return TaskResponse.from_orm(task)
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

@router.get("/dashboard/metrics", response_model=DashboardMetricsResponse)
async def get_dashboard_metrics(
    department: Optional[str] = Query(None, description="Filtrar por departamento"),
    days_back: int = Query(30, description="Días hacia atrás para métricas"),
    current_user: User = Depends(get_current_active_user),
    task_service: TaskService = Depends()
):
    """Obtener métricas del dashboard de actividades"""
    try:
        date_from = datetime.utcnow() - timedelta(days=days_back)
        metrics = await task_service.get_dashboard_metrics(department, date_from)
        return DashboardMetricsResponse(**metrics)
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

@router.post("/check-deadlines")
async def check_deadline_violations(
    current_user: User = Depends(get_current_active_user),
    task_service: TaskService = Depends()
):
    """Verificar violaciones de fecha límite y realizar escalaciones automáticas"""
    try:
        affected_tasks = await task_service.check_deadline_violations()
        return {
            "message": f"Procesadas {len(affected_tasks)} tareas con problemas de fecha límite",
            "affected_tasks": [task.task_id for task in affected_tasks]
        }
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

@router.put("/{task_id}", response_model=TaskResponse)
async def update_task(
    task_id: str,
    task_data: TaskUpdate,
    current_user: User = Depends(get_current_active_user),
    task_service: TaskService = Depends()
):
    """Actualizar información de una tarea"""
    try:
        task = await task_service.get_task_by_id(task_id)
        
        # Actualizar campos permitidos
        update_data = task_data.dict(exclude_unset=True)
        for field, value in update_data.items():
            setattr(task, field, value)
        
        task.updated_at = datetime.utcnow()
        await task.save()
        
        return TaskResponse.from_orm(task)
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

@router.delete("/{task_id}")
async def delete_task(
    task_id: str,
    current_user: User = Depends(get_current_active_user),
    task_service: TaskService = Depends()
):
    """Eliminar una tarea"""
    try:
        task = await task_service.get_task_by_id(task_id)
        
        # Solo el creador o un administrador puede eliminar
        if task.created_by != current_user.id and not current_user.is_admin:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="No tiene permisos para eliminar esta tarea"
            )
        
        await task.delete()
        return {"message": f"Tarea {task_id} eliminada exitosamente"}
        
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))
