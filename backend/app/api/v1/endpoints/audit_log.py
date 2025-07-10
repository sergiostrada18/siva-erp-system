from fastapi import APIRouter, Depends, Query, Request
from typing import Any, List, Optional
from datetime import datetime
from app.models.audit_log import AuditLog, LogLevel, ActionType
from app.models.user import User
from app.core.security import get_current_user

router = APIRouter()

@router.get("/audit-logs", response_model=List[dict])
async def get_audit_logs(
    skip: int = 0,
    limit: int = 100,
    user_id: Optional[str] = Query(None),
    action_type: Optional[ActionType] = Query(None),
    level: Optional[LogLevel] = Query(None),
    resource_type: Optional[str] = Query(None),
    start_date: Optional[datetime] = Query(None),
    end_date: Optional[datetime] = Query(None),
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Consultar logs de auditoría con filtros básicos
    """
    query = {}
    if user_id:
        query["user_id"] = user_id
    if action_type:
        query["action_type"] = action_type
    if level:
        query["level"] = level
    if resource_type:
        query["resource_type"] = resource_type
    if start_date and end_date:
        query["timestamp"] = {"$gte": start_date, "$lte": end_date}
    elif start_date:
        query["timestamp"] = {"$gte": start_date}
    elif end_date:
        query["timestamp"] = {"$lte": end_date}

    logs = await AuditLog.find(query).sort("-timestamp").skip(skip).limit(limit).to_list()
    return [log.dict() for log in logs]
