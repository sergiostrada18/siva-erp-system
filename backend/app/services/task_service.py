from typing import List, Optional, Dict, Any
from datetime import datetime, timedelta
from app.models.task import Task, TaskEscalation, TaskTemplate, ActivityDashboardMetrics, TaskStatus, TaskPriority, EscalationLevel
from app.models.user import User
from app.core.exceptions import NotFoundException, ValidationException
import uuid

class TaskService:
    
    async def create_task(self, task_data: Dict[str, Any], created_by: str) -> Task:
        """Crear una nueva tarea"""
        task_id = f"TASK{str(uuid.uuid4())[:8].upper()}"
        
        task = Task(
            task_id=task_id,
            created_by=created_by,
            **task_data
        )
        
        await task.insert()
        
        # Programar notificación de recordatorio
        await self._schedule_task_reminders(task)
        
        return task
    
    async def get_task_by_id(self, task_id: str) -> Task:
        """Obtener tarea por ID"""
        task = await Task.find_one(Task.task_id == task_id)
        if not task:
            raise NotFoundException(f"Tarea {task_id} no encontrada")
        return task
    
    async def get_tasks_by_assignee(self, employee_id: str, status: Optional[TaskStatus] = None) -> List[Task]:
        """Obtener tareas asignadas a un empleado"""
        query = Task.assigned_to == employee_id
        if status:
            query = query & (Task.status == status)
        
        return await Task.find(query).to_list()
    
    async def get_overdue_tasks(self, department: Optional[str] = None) -> List[Task]:
        """Obtener tareas vencidas"""
        now = datetime.utcnow()
        query = (Task.due_date < now) & (Task.status.in_([TaskStatus.PENDING, TaskStatus.IN_PROGRESS]))
        
        if department:
            query = query & (Task.department == department)
        
        # Actualizar estado a overdue
        overdue_tasks = await Task.find(query).to_list()
        for task in overdue_tasks:
            if task.status != TaskStatus.OVERDUE:
                task.status = TaskStatus.OVERDUE
                task.updated_at = now
                await task.save()
        
        return overdue_tasks
    
    async def update_task_progress(self, task_id: str, progress: int, notes: Optional[str] = None) -> Task:
        """Actualizar progreso de una tarea"""
        task = await self.get_task_by_id(task_id)
        
        task.progress_percentage = max(0, min(100, progress))
        task.updated_at = datetime.utcnow()
        
        if notes:
            task.comments.append({
                "type": "progress_update",
                "content": notes,
                "timestamp": datetime.utcnow().isoformat(),
                "author": "system"  # Se debería pasar el usuario actual
            })
        
        # Auto-completar si llega al 100%
        if progress >= 100:
            task.status = TaskStatus.COMPLETED
            task.completion_date = datetime.utcnow()
        
        await task.save()
        return task
    
    async def escalate_task(self, task_id: str, escalated_by: str, reason: str) -> TaskEscalation:
        """Escalar una tarea al siguiente nivel"""
        task = await self.get_task_by_id(task_id)
        
        # Determinar siguiente nivel de escalación
        current_level = task.escalation_level
        next_level = self._get_next_escalation_level(current_level)
        
        if not next_level:
            raise ValidationException("La tarea ya está en el nivel máximo de escalación")
        
        # Obtener responsable del siguiente nivel
        escalated_to = await self._get_escalation_responsible(task.department, next_level)
        
        # Crear registro de escalación
        escalation = TaskEscalation(
            task_id=task_id,
            from_level=current_level,
            to_level=next_level,
            escalated_by=escalated_by,
            escalated_to=escalated_to,
            reason=reason
        )
        
        await escalation.insert()
        
        # Actualizar tarea
        task.escalation_level = next_level
        task.escalated_at = datetime.utcnow()
        task.escalated_to = escalated_to
        task.updated_at = datetime.utcnow()
        
        await task.save()
        
        # Enviar notificación
        await self._send_escalation_notification(task, escalation)
        
        return escalation
    
    async def approve_task(self, task_id: str, approved_by: str, approved: bool, comments: Optional[str] = None) -> Task:
        """Aprobar o rechazar una tarea"""
        task = await self.get_task_by_id(task_id)
        
        if not task.requires_approval:
            raise ValidationException("Esta tarea no requiere aprobación")
        
        task.approval_status = "approved" if approved else "rejected"
        task.approved_by = approved_by
        task.approval_date = datetime.utcnow()
        task.updated_at = datetime.utcnow()
        
        if comments:
            task.comments.append({
                "type": "approval",
                "content": comments,
                "timestamp": datetime.utcnow().isoformat(),
                "author": approved_by,
                "approved": approved
            })
        
        await task.save()
        
        # Enviar notificación al asignado
        await self._send_approval_notification(task)
        
        return task
    
    async def get_dashboard_metrics(self, department: Optional[str] = None, date_from: Optional[datetime] = None) -> Dict[str, Any]:
        """Obtener métricas para el dashboard"""
        if not date_from:
            date_from = datetime.utcnow() - timedelta(days=30)
        
        # Query base
        query = Task.created_at >= date_from
        if department:
            query = query & (Task.department == department)
        
        tasks = await Task.find(query).to_list()
        
        # Calcular métricas
        total_tasks = len(tasks)
        pending_tasks = len([t for t in tasks if t.status == TaskStatus.PENDING])
        in_progress_tasks = len([t for t in tasks if t.status == TaskStatus.IN_PROGRESS])
        completed_tasks = len([t for t in tasks if t.status == TaskStatus.COMPLETED])
        overdue_tasks = len([t for t in tasks if t.status == TaskStatus.OVERDUE])
        
        # Métricas de escalación
        escalations = await TaskEscalation.find(TaskEscalation.escalation_date >= date_from).to_list()
        escalated_tasks = len(escalations)
        resolved_escalations = len([e for e in escalations if e.resolved])
        
        # Métricas de aprobación
        pending_approvals = len([t for t in tasks if t.requires_approval and not t.approval_status])
        
        # Performance
        completed_with_time = [t for t in tasks if t.status == TaskStatus.COMPLETED and t.completion_date and t.due_date]
        on_time_completions = len([t for t in completed_with_time if t.completion_date <= t.due_date])
        on_time_rate = (on_time_completions / len(completed_with_time) * 100) if completed_with_time else 0
        
        # Tiempo promedio de completado
        avg_completion_time = 0
        if completed_with_time:
            total_hours = sum([(t.completion_date - t.created_at).total_seconds() / 3600 for t in completed_with_time])
            avg_completion_time = total_hours / len(completed_with_time)
        
        return {
            "total_tasks": total_tasks,
            "pending_tasks": pending_tasks,
            "in_progress_tasks": in_progress_tasks,
            "completed_tasks": completed_tasks,
            "overdue_tasks": overdue_tasks,
            "escalated_tasks": escalated_tasks,
            "resolved_escalations": resolved_escalations,
            "pending_approvals": pending_approvals,
            "on_time_completion_rate": round(on_time_rate, 2),
            "average_completion_time_hours": round(avg_completion_time, 2),
            "tasks_by_priority": {
                "critical": len([t for t in tasks if t.priority == TaskPriority.CRITICAL]),
                "high": len([t for t in tasks if t.priority == TaskPriority.HIGH]),
                "medium": len([t for t in tasks if t.priority == TaskPriority.MEDIUM]),
                "low": len([t for t in tasks if t.priority == TaskPriority.LOW])
            }
        }
    
    async def check_deadline_violations(self) -> List[Task]:
        """Verificar violaciones de fecha límite y enviar notificaciones"""
        now = datetime.utcnow()
        
        # Tareas que vencen en las próximas 24 horas
        tomorrow = now + timedelta(hours=24)
        tasks_due_soon = await Task.find(
            (Task.due_date <= tomorrow) & 
            (Task.due_date > now) & 
            (Task.status.in_([TaskStatus.PENDING, TaskStatus.IN_PROGRESS]))
        ).to_list()
        
        # Enviar notificaciones de recordatorio
        for task in tasks_due_soon:
            await self._send_deadline_reminder(task)
        
        # Tareas vencidas
        overdue_tasks = await self.get_overdue_tasks()
        
        # Auto-escalación de tareas vencidas
        for task in overdue_tasks:
            if not task.escalated_at or (now - task.escalated_at).days >= 1:
                try:
                    await self.escalate_task(task.task_id, "system", "Tarea vencida - escalación automática")
                except ValidationException:
                    pass  # Ya está en nivel máximo
        
        return tasks_due_soon + overdue_tasks
    
    def _get_next_escalation_level(self, current_level: EscalationLevel) -> Optional[EscalationLevel]:
        """Obtener el siguiente nivel de escalación"""
        levels = [EscalationLevel.SUPERVISOR, EscalationLevel.MANAGEMENT, EscalationLevel.EXECUTIVE]
        current_index = levels.index(current_level)
        
        if current_index < len(levels) - 1:
            return levels[current_index + 1]
        return None
    
    async def _get_escalation_responsible(self, department: str, level: EscalationLevel) -> str:
        """Obtener responsable de escalación por departamento y nivel"""
        # Aquí se implementaría la lógica para obtener el responsable
        # basado en la estructura organizacional
        # Por ahora retornamos un placeholder
        return f"responsible_{level.value}_{department}"
    
    async def _schedule_task_reminders(self, task: Task):
        """Programar recordatorios para la tarea"""
        # Implementar lógica de programación de recordatorios
        # Puede usar Celery, Redis, o un sistema de colas
        pass
    
    async def _send_escalation_notification(self, task: Task, escalation: TaskEscalation):
        """Enviar notificación de escalación"""
        # Implementar notificación por email, push notification, etc.
        pass
    
    async def _send_approval_notification(self, task: Task):
        """Enviar notificación de aprobación"""
        pass
    
    async def _send_deadline_reminder(self, task: Task):
        """Enviar recordatorio de fecha límite"""
        pass
