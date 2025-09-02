from fastapi import APIRouter, Depends, HTTPException, status, Query
from typing import List, Optional
from datetime import datetime, date
from app.services.hse_service import HSEService
from app.models.hse import SafetyIncident, DailyFieldReport, PPEManagement, SafetyCertification, RiskAssessment
from app.schemas.hse_schemas import (
    SafetyIncidentCreate, SafetyIncidentResponse, SafetyIncidentUpdate,
    DailyFieldReportCreate, DailyFieldReportResponse,
    PPEManagementCreate, PPEManagementResponse, PPEConditionUpdate,
    SafetyCertificationCreate, SafetyCertificationResponse,
    RiskAssessmentCreate, RiskAssessmentResponse,
    HSEDashboardMetricsResponse
)
from app.core.deps import get_current_active_user
from app.models.user import User

router = APIRouter(prefix="/hse", tags=["Health, Safety & Environment"])

# === SAFETY INCIDENTS ===
@router.post("/incidents", response_model=SafetyIncidentResponse, status_code=status.HTTP_201_CREATED)
async def create_safety_incident(
    incident_data: SafetyIncidentCreate,
    current_user: User = Depends(get_current_active_user),
    hse_service: HSEService = Depends()
):
    """Crear un nuevo incidente de seguridad"""
    try:
        incident = await hse_service.create_safety_incident(incident_data.dict(), current_user.id)
        return SafetyIncidentResponse.from_orm(incident)
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

@router.get("/incidents/{incident_id}", response_model=SafetyIncidentResponse)
async def get_safety_incident(
    incident_id: str,
    current_user: User = Depends(get_current_active_user),
    hse_service: HSEService = Depends()
):
    """Obtener incidente de seguridad por ID"""
    try:
        incident = await hse_service.get_incident_by_id(incident_id)
        return SafetyIncidentResponse.from_orm(incident)
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(e))

@router.get("/incidents", response_model=List[SafetyIncidentResponse])
async def get_safety_incidents(
    severity: Optional[str] = Query(None, description="Filtrar por severidad"),
    status_filter: Optional[str] = Query(None, description="Filtrar por estado"),
    date_from: Optional[date] = Query(None, description="Fecha desde"),
    date_to: Optional[date] = Query(None, description="Fecha hasta"),
    current_user: User = Depends(get_current_active_user),
    hse_service: HSEService = Depends()
):
    """Obtener lista de incidentes de seguridad"""
    try:
        # Construir query basado en filtros
        query = {}
        if severity:
            query["severity"] = severity
        if status_filter:
            query["status"] = status_filter
        if date_from:
            query["incident_date__gte"] = datetime.combine(date_from, datetime.min.time())
        if date_to:
            query["incident_date__lte"] = datetime.combine(date_to, datetime.max.time())
        
        incidents = await SafetyIncident.find(query).to_list()
        return [SafetyIncidentResponse.from_orm(incident) for incident in incidents]
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

@router.patch("/incidents/{incident_id}/investigation", response_model=SafetyIncidentResponse)
async def update_incident_investigation(
    incident_id: str,
    investigation_data: SafetyIncidentUpdate,
    current_user: User = Depends(get_current_active_user),
    hse_service: HSEService = Depends()
):
    """Actualizar investigación de incidente"""
    try:
        incident = await hse_service.update_incident_investigation(
            incident_id, 
            investigation_data.dict(exclude_unset=True)
        )
        return SafetyIncidentResponse.from_orm(incident)
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

# === DAILY FIELD REPORTS ===
@router.post("/daily-reports", response_model=DailyFieldReportResponse, status_code=status.HTTP_201_CREATED)
async def create_daily_field_report(
    report_data: DailyFieldReportCreate,
    current_user: User = Depends(get_current_active_user),
    hse_service: HSEService = Depends()
):
    """Crear reporte diario de campo"""
    try:
        report = await hse_service.create_daily_field_report(report_data.dict(), current_user.id)
        return DailyFieldReportResponse.from_orm(report)
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

@router.get("/daily-reports", response_model=List[DailyFieldReportResponse])
async def get_daily_field_reports(
    site_location: Optional[str] = Query(None, description="Filtrar por ubicación"),
    date_from: Optional[date] = Query(None, description="Fecha desde"),
    date_to: Optional[date] = Query(None, description="Fecha hasta"),
    current_user: User = Depends(get_current_active_user),
    hse_service: HSEService = Depends()
):
    """Obtener reportes diarios de campo"""
    try:
        query = {}
        if site_location:
            query["site_location"] = site_location
        if date_from:
            query["date__gte"] = date_from
        if date_to:
            query["date__lte"] = date_to
        
        reports = await DailyFieldReport.find(query).to_list()
        return [DailyFieldReportResponse.from_orm(report) for report in reports]
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

# === PPE MANAGEMENT ===
@router.post("/ppe", response_model=PPEManagementResponse, status_code=status.HTTP_201_CREATED)
async def assign_ppe(
    ppe_data: PPEManagementCreate,
    current_user: User = Depends(get_current_active_user),
    hse_service: HSEService = Depends()
):
    """Asignar equipo de protección personal"""
    try:
        ppe = await hse_service.manage_ppe_assignment(ppe_data.dict())
        return PPEManagementResponse.from_orm(ppe)
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

@router.get("/ppe/employee/{employee_id}", response_model=List[PPEManagementResponse])
async def get_employee_ppe(
    employee_id: str,
    current_user: User = Depends(get_current_active_user),
    hse_service: HSEService = Depends()
):
    """Obtener PPE asignado a un empleado"""
    try:
        ppe_items = await PPEManagement.find(PPEManagement.assigned_to == employee_id).to_list()
        return [PPEManagementResponse.from_orm(ppe) for ppe in ppe_items]
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

@router.patch("/ppe/{ppe_id}/condition", response_model=PPEManagementResponse)
async def update_ppe_condition(
    ppe_id: str,
    condition_data: PPEConditionUpdate,
    current_user: User = Depends(get_current_active_user),
    hse_service: HSEService = Depends()
):
    """Actualizar condición del PPE"""
    try:
        ppe = await hse_service.update_ppe_condition(
            ppe_id, 
            condition_data.condition,
            condition_data.inspection_notes
        )
        return PPEManagementResponse.from_orm(ppe)
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

# === SAFETY CERTIFICATIONS ===
@router.post("/certifications", response_model=SafetyCertificationResponse, status_code=status.HTTP_201_CREATED)
async def create_safety_certification(
    cert_data: SafetyCertificationCreate,
    current_user: User = Depends(get_current_active_user),
    hse_service: HSEService = Depends()
):
    """Crear certificación de seguridad"""
    try:
        certification = await hse_service.create_safety_certification(cert_data.dict())
        return SafetyCertificationResponse.from_orm(certification)
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

@router.get("/certifications/expiring", response_model=List[SafetyCertificationResponse])
async def get_expiring_certifications(
    days_ahead: int = Query(30, description="Días hacia adelante para buscar vencimientos"),
    current_user: User = Depends(get_current_active_user),
    hse_service: HSEService = Depends()
):
    """Obtener certificaciones que vencen pronto"""
    try:
        certifications = await hse_service.check_expiring_certifications(days_ahead)
        return [SafetyCertificationResponse.from_orm(cert) for cert in certifications]
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

@router.get("/certifications/employee/{employee_id}", response_model=List[SafetyCertificationResponse])
async def get_employee_certifications(
    employee_id: str,
    current_user: User = Depends(get_current_active_user),
    hse_service: HSEService = Depends()
):
    """Obtener certificaciones de un empleado"""
    try:
        certifications = await SafetyCertification.find(
            SafetyCertification.employee_id == employee_id
        ).to_list()
        return [SafetyCertificationResponse.from_orm(cert) for cert in certifications]
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

# === RISK ASSESSMENTS ===
@router.post("/risk-assessments", response_model=RiskAssessmentResponse, status_code=status.HTTP_201_CREATED)
async def create_risk_assessment(
    assessment_data: RiskAssessmentCreate,
    current_user: User = Depends(get_current_active_user),
    hse_service: HSEService = Depends()
):
    """Crear evaluación de riesgos"""
    try:
        assessment = await hse_service.create_risk_assessment(assessment_data.dict(), current_user.id)
        return RiskAssessmentResponse.from_orm(assessment)
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

@router.get("/risk-assessments", response_model=List[RiskAssessmentResponse])
async def get_risk_assessments(
    department: Optional[str] = Query(None, description="Filtrar por departamento"),
    risk_level: Optional[str] = Query(None, description="Filtrar por nivel de riesgo"),
    current_user: User = Depends(get_current_active_user),
    hse_service: HSEService = Depends()
):
    """Obtener evaluaciones de riesgo"""
    try:
        query = {}
        if department:
            query["department"] = department
        if risk_level:
            query["overall_risk_level"] = risk_level
        
        assessments = await RiskAssessment.find(query).to_list()
        return [RiskAssessmentResponse.from_orm(assessment) for assessment in assessments]
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

# === DASHBOARD METRICS ===
@router.get("/dashboard/metrics", response_model=HSEDashboardMetricsResponse)
async def get_hse_dashboard_metrics(
    department: Optional[str] = Query(None, description="Filtrar por departamento"),
    days_back: int = Query(30, description="Días hacia atrás para métricas"),
    current_user: User = Depends(get_current_active_user),
    hse_service: HSEService = Depends()
):
    """Obtener métricas HSE para el dashboard"""
    try:
        date_from = date.today() - timedelta(days=days_back)
        metrics = await hse_service.get_hse_dashboard_metrics(department, date_from)
        return HSEDashboardMetricsResponse(**metrics)
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))
