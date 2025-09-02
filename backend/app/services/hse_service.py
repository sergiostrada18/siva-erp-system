from typing import List, Optional, Dict, Any
from datetime import datetime, date, timedelta
from app.models.hse import (
    SafetyIncident, DailyFieldReport, PPEManagement, SafetyCertification, 
    RiskAssessment, HSEMetrics, IncidentStatus, PPECondition, CertificationStatus
)
from app.core.exceptions import NotFoundException, ValidationException
import uuid

class HSEService:
    
    async def create_safety_incident(self, incident_data: Dict[str, Any], reported_by: str) -> SafetyIncident:
        """Crear un nuevo incidente de seguridad"""
        incident_id = f"INC{datetime.now().strftime('%Y%m%d')}{str(uuid.uuid4())[:4].upper()}"
        
        incident = SafetyIncident(
            incident_id=incident_id,
            reported_by=reported_by,
            **incident_data
        )
        
        await incident.insert()
        
        # Notificar incidente crítico inmediatamente
        if incident.severity in ["high", "critical"]:
            await self._send_critical_incident_alert(incident)
        
        return incident
    
    async def get_incident_by_id(self, incident_id: str) -> SafetyIncident:
        """Obtener incidente por ID"""
        incident = await SafetyIncident.find_one(SafetyIncident.incident_id == incident_id)
        if not incident:
            raise NotFoundException(f"Incidente {incident_id} no encontrado")
        return incident
    
    async def update_incident_investigation(self, incident_id: str, investigation_data: Dict[str, Any]) -> SafetyIncident:
        """Actualizar investigación de incidente"""
        incident = await self.get_incident_by_id(incident_id)
        
        if "assigned_investigator" in investigation_data:
            incident.assigned_investigator = investigation_data["assigned_investigator"]
        
        if "investigation_notes" in investigation_data:
            incident.investigation_notes = investigation_data["investigation_notes"]
        
        if "root_cause_analysis" in investigation_data:
            incident.root_cause_analysis = investigation_data["root_cause_analysis"]
        
        if "corrective_actions" in investigation_data:
            incident.corrective_actions = investigation_data["corrective_actions"]
        
        if "status" in investigation_data:
            incident.status = investigation_data["status"]
            if investigation_data["status"] == "closed":
                incident.closed_at = datetime.utcnow()
        
        incident.updated_at = datetime.utcnow()
        await incident.save()
        
        return incident
    
    async def create_daily_field_report(self, report_data: Dict[str, Any], reported_by: str) -> DailyFieldReport:
        """Crear reporte diario de campo"""
        report_id = f"DFR{report_data['date'].strftime('%Y%m%d')}{str(uuid.uuid4())[:4].upper()}"
        
        report = DailyFieldReport(
            report_id=report_id,
            reported_by=reported_by,
            **report_data
        )
        
        await report.insert()
        
        # Verificar si hay observaciones críticas de seguridad
        if report.unsafe_conditions or report.near_misses:
            await self._alert_safety_observations(report)
        
        return report
    
    async def manage_ppe_assignment(self, ppe_data: Dict[str, Any]) -> PPEManagement:
        """Asignar equipo de protección personal"""
        ppe_id = f"PPE{str(uuid.uuid4())[:8].upper()}"
        
        ppe = PPEManagement(
            ppe_id=ppe_id,
            **ppe_data
        )
        
        await ppe.insert()
        
        # Programar inspección si es necesario
        if ppe.next_inspection_date:
            await self._schedule_ppe_inspection(ppe)
        
        return ppe
    
    async def update_ppe_condition(self, ppe_id: str, condition: str, inspection_notes: Optional[str] = None) -> PPEManagement:
        """Actualizar condición del PPE"""
        ppe = await PPEManagement.find_one(PPEManagement.ppe_id == ppe_id)
        if not ppe:
            raise NotFoundException(f"PPE {ppe_id} no encontrado")
        
        ppe.condition = condition
        ppe.last_inspection_date = date.today()
        ppe.updated_at = datetime.utcnow()
        
        # Calcular próxima inspección (ejemplo: cada 30 días)
        ppe.next_inspection_date = date.today() + timedelta(days=30)
        
        # Marcar para reemplazo si está dañado
        if condition in ["poor", "damaged"]:
            ppe.replacement_needed = True
            ppe.replacement_reason = inspection_notes or "Condición deteriorada detectada en inspección"
        
        if inspection_notes:
            ppe.maintenance_history.append({
                "date": date.today().isoformat(),
                "type": "inspection",
                "notes": inspection_notes,
                "condition": condition
            })
        
        await ppe.save()
        
        # Notificar si necesita reemplazo
        if ppe.replacement_needed:
            await self._notify_ppe_replacement_needed(ppe)
        
        return ppe
    
    async def create_safety_certification(self, cert_data: Dict[str, Any]) -> SafetyCertification:
        """Crear certificación de seguridad"""
        cert_id = f"CERT{str(uuid.uuid4())[:6].upper()}"
        
        certification = SafetyCertification(
            certification_id=cert_id,
            **cert_data
        )
        
        await certification.insert()
        
        # Programar recordatorio de renovación
        await self._schedule_certification_renewal_reminder(certification)
        
        return certification
    
    async def check_expiring_certifications(self, days_ahead: int = 30) -> List[SafetyCertification]:
        """Verificar certificaciones que vencen pronto"""
        cutoff_date = date.today() + timedelta(days=days_ahead)
        
        expiring_certs = await SafetyCertification.find(
            (SafetyCertification.expiration_date <= cutoff_date) &
            (SafetyCertification.status == CertificationStatus.ACTIVE)
        ).to_list()
        
        # Enviar recordatorios
        for cert in expiring_certs:
            if not cert.renewal_reminder_sent:
                await self._send_certification_renewal_reminder(cert)
                cert.renewal_reminder_sent = True
                await cert.save()
        
        return expiring_certs
    
    async def create_risk_assessment(self, assessment_data: Dict[str, Any], assessed_by: str) -> RiskAssessment:
        """Crear evaluación de riesgos"""
        assessment_id = f"RISK{str(uuid.uuid4())[:6].upper()}"
        
        assessment = RiskAssessment(
            assessment_id=assessment_id,
            assessed_by=assessed_by,
            **assessment_data
        )
        
        await assessment.insert()
        
        # Notificar si el riesgo es alto
        if assessment.overall_risk_level in ["high", "very_high"]:
            await self._alert_high_risk_activity(assessment)
        
        return assessment
    
    async def get_hse_dashboard_metrics(self, department: Optional[str] = None, date_from: Optional[date] = None) -> Dict[str, Any]:
        """Obtener métricas HSE para dashboard"""
        if not date_from:
            date_from = date.today() - timedelta(days=30)
        
        # Métricas de incidentes
        incident_query = SafetyIncident.incident_date >= datetime.combine(date_from, datetime.min.time())
        if department:
            # Aquí se filtrarían por departamento si el modelo lo incluye
            pass
        
        incidents = await SafetyIncident.find(incident_query).to_list()
        
        total_incidents = len(incidents)
        accidents = len([i for i in incidents if i.incident_type == "accident"])
        near_misses = len([i for i in incidents if i.incident_type == "near_miss"])
        
        # Calcular días sin incidentes
        last_accident = await SafetyIncident.find(
            SafetyIncident.incident_type == "accident"
        ).sort(-SafetyIncident.incident_date).first_or_none()
        
        days_without_incident = 0
        if last_accident:
            days_without_incident = (date.today() - last_accident.incident_date.date()).days
        
        # Métricas de PPE
        all_ppe = await PPEManagement.find().to_list()
        ppe_in_good_condition = len([p for p in all_ppe if p.condition in ["excellent", "good"]])
        ppe_compliance_rate = (ppe_in_good_condition / len(all_ppe) * 100) if all_ppe else 100
        
        # Métricas de certificaciones
        all_certifications = await SafetyCertification.find().to_list()
        active_certifications = len([c for c in all_certifications if c.status == CertificationStatus.ACTIVE])
        expired_certifications = len([c for c in all_certifications if c.status == CertificationStatus.EXPIRED])
        
        # Certificaciones que vencen en 30 días
        cutoff_date = date.today() + timedelta(days=30)
        pending_renewals = len([
            c for c in all_certifications 
            if c.status == CertificationStatus.ACTIVE and c.expiration_date <= cutoff_date
        ])
        
        # Evaluaciones de riesgo
        risk_assessments = await RiskAssessment.find(
            RiskAssessment.assessment_date >= date_from
        ).to_list()
        
        high_risk_activities = len([r for r in risk_assessments if r.overall_risk_level in ["high", "very_high"]])
        
        return {
            "incident_metrics": {
                "total_incidents": total_incidents,
                "accidents": accidents,
                "near_misses": near_misses,
                "days_without_incident": days_without_incident,
                "incident_trend": await self._calculate_incident_trend(date_from)
            },
            "ppe_metrics": {
                "total_ppe_items": len(all_ppe),
                "ppe_compliance_rate": round(ppe_compliance_rate, 2),
                "ppe_needing_replacement": len([p for p in all_ppe if p.replacement_needed]),
                "upcoming_inspections": len([
                    p for p in all_ppe 
                    if p.next_inspection_date and p.next_inspection_date <= date.today() + timedelta(days=7)
                ])
            },
            "certification_metrics": {
                "active_certifications": active_certifications,
                "expired_certifications": expired_certifications,
                "pending_renewals": pending_renewals,
                "certification_compliance_rate": round(
                    (active_certifications / (active_certifications + expired_certifications) * 100) 
                    if (active_certifications + expired_certifications) > 0 else 100, 2
                )
            },
            "risk_assessment_metrics": {
                "total_assessments": len(risk_assessments),
                "high_risk_activities": high_risk_activities,
                "risk_distribution": {
                    "very_low": len([r for r in risk_assessments if r.overall_risk_level == "very_low"]),
                    "low": len([r for r in risk_assessments if r.overall_risk_level == "low"]),
                    "medium": len([r for r in risk_assessments if r.overall_risk_level == "medium"]),
                    "high": len([r for r in risk_assessments if r.overall_risk_level == "high"]),
                    "very_high": len([r for r in risk_assessments if r.overall_risk_level == "very_high"])
                }
            }
        }
    
    async def _calculate_incident_trend(self, date_from: date) -> List[Dict[str, Any]]:
        """Calcular tendencia de incidentes por semana"""
        weeks = []
        current_date = date_from
        today = date.today()
        
        while current_date <= today:
            week_end = min(current_date + timedelta(days=6), today)
            
            incidents_in_week = await SafetyIncident.find(
                (SafetyIncident.incident_date >= datetime.combine(current_date, datetime.min.time())) &
                (SafetyIncident.incident_date <= datetime.combine(week_end, datetime.max.time()))
            ).to_list()
            
            weeks.append({
                "week_start": current_date.isoformat(),
                "week_end": week_end.isoformat(),
                "incident_count": len(incidents_in_week)
            })
            
            current_date += timedelta(days=7)
        
        return weeks
    
    async def _send_critical_incident_alert(self, incident: SafetyIncident):
        """Enviar alerta de incidente crítico"""
        # Implementar notificación inmediata para incidentes críticos
        pass
    
    async def _alert_safety_observations(self, report: DailyFieldReport):
        """Alertar sobre observaciones críticas de seguridad"""
        pass
    
    async def _schedule_ppe_inspection(self, ppe: PPEManagement):
        """Programar inspección de PPE"""
        pass
    
    async def _notify_ppe_replacement_needed(self, ppe: PPEManagement):
        """Notificar necesidad de reemplazo de PPE"""
        pass
    
    async def _schedule_certification_renewal_reminder(self, certification: SafetyCertification):
        """Programar recordatorio de renovación de certificación"""
        pass
    
    async def _send_certification_renewal_reminder(self, certification: SafetyCertification):
        """Enviar recordatorio de renovación de certificación"""
        pass
    
    async def _alert_high_risk_activity(self, assessment: RiskAssessment):
        """Alertar sobre actividad de alto riesgo"""
        pass
