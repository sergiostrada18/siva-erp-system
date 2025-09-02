enum IncidentSeverity {
  low('low', 'Baja'),
  medium('medium', 'Media'),
  high('high', 'Alta'),
  critical('critical', 'Crítica');

  const IncidentSeverity(this.value, this.displayName);
  final String value;
  final String displayName;
}

enum IncidentType {
  accident('accident', 'Accidente'),
  nearMiss('near_miss', 'Casi Accidente'),
  unsafeCondition('unsafe_condition', 'Condición Insegura'),
  environmental('environmental', 'Ambiental'),
  equipmentFailure('equipment_failure', 'Falla de Equipo'),
  ppeViolation('ppe_violation', 'Violación de PPE');

  const IncidentType(this.value, this.displayName);
  final String value;
  final String displayName;
}

enum IncidentStatus {
  reported('reported', 'Reportado'),
  investigating('investigating', 'Investigando'),
  resolved('resolved', 'Resuelto'),
  closed('closed', 'Cerrado');

  const IncidentStatus(this.value, this.displayName);
  final String value;
  final String displayName;
}

enum PPEType {
  helmet('helmet', 'Casco'),
  safetyGlasses('safety_glasses', 'Lentes de Seguridad'),
  gloves('gloves', 'Guantes'),
  safetyBoots('safety_boots', 'Botas de Seguridad'),
  vest('vest', 'Chaleco'),
  respirator('respirator', 'Respirador'),
  harness('harness', 'Arnés'),
  earProtection('ear_protection', 'Protección Auditiva');

  const PPEType(this.value, this.displayName);
  final String value;
  final String displayName;
}

enum PPECondition {
  excellent('excellent', 'Excelente'),
  good('good', 'Bueno'),
  fair('fair', 'Regular'),
  poor('poor', 'Malo'),
  damaged('damaged', 'Dañado');

  const PPECondition(this.value, this.displayName);
  final String value;
  final String displayName;
}

enum RiskLevel {
  veryLow('very_low', 'Muy Bajo'),
  low('low', 'Bajo'),
  medium('medium', 'Medio'),
  high('high', 'Alto'),
  veryHigh('very_high', 'Muy Alto');

  const RiskLevel(this.value, this.displayName);
  final String value;
  final String displayName;
}

enum WeatherCondition {
  sunny('sunny', 'Soleado'),
  cloudy('cloudy', 'Nublado'),
  rainy('rainy', 'Lluvioso'),
  windy('windy', 'Ventoso'),
  stormy('stormy', 'Tormentoso');

  const WeatherCondition(this.value, this.displayName);
  final String value;
  final String displayName;
}

class SafetyIncident {
  final String id;
  final String incidentId;
  final String title;
  final String description;
  final IncidentType incidentType;
  final IncidentSeverity severity;
  final String location;
  final DateTime incidentDate;
  final String reportedBy;
  final List<String> involvedPersonnel;
  final List<String> witnesses;
  final IncidentStatus status;
  final String? assignedInvestigator;
  final String? investigationNotes;
  final String? rootCauseAnalysis;
  final List<String> immediateActions;
  final List<CorrectiveAction> correctiveActions;
  final List<String> preventiveActions;
  final List<String> photos;
  final List<String> documents;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? closedAt;

  const SafetyIncident({
    required this.id,
    required this.incidentId,
    required this.title,
    required this.description,
    required this.incidentType,
    required this.severity,
    required this.location,
    required this.incidentDate,
    required this.reportedBy,
    required this.involvedPersonnel,
    required this.witnesses,
    required this.status,
    this.assignedInvestigator,
    this.investigationNotes,
    this.rootCauseAnalysis,
    required this.immediateActions,
    required this.correctiveActions,
    required this.preventiveActions,
    required this.photos,
    required this.documents,
    required this.createdAt,
    required this.updatedAt,
    this.closedAt,
  });

  bool get isCritical => severity == IncidentSeverity.critical || severity == IncidentSeverity.high;
  bool get isOpen => status != IncidentStatus.closed;
  int get daysSinceIncident => DateTime.now().difference(incidentDate).inDays;
}

class CorrectiveAction {
  final String description;
  final String? responsiblePerson;
  final DateTime? dueDate;
  final bool completed;
  final DateTime? completionDate;

  const CorrectiveAction({
    required this.description,
    this.responsiblePerson,
    this.dueDate,
    required this.completed,
    this.completionDate,
  });
}

class DailyFieldReport {
  final String id;
  final String reportId;
  final DateTime date;
  final String siteLocation;
  final String shift;
  final String supervisor;
  final List<String> crewMembers;
  final List<Visitor> visitors;
  final WeatherCondition weatherCondition;
  final double? temperature;
  final double? humidity;
  final double? windSpeed;
  final List<FieldActivity> activitiesPerformed;
  final List<String> equipmentUsed;
  final List<MaterialUsed> materialsUsed;
  final List<String> safetyObservations;
  final List<String> unsafeConditions;
  final List<String> nearMisses;
  final double ppeComplianceRate;
  final List<PPEViolation> ppeViolations;
  final List<String> incidentsReported;
  final String? notes;
  final List<String> recommendations;
  final String reportedBy;
  final bool supervisorApproval;
  final String? approvedBy;
  final DateTime? approvalDate;
  final DateTime createdAt;

  const DailyFieldReport({
    required this.id,
    required this.reportId,
    required this.date,
    required this.siteLocation,
    required this.shift,
    required this.supervisor,
    required this.crewMembers,
    required this.visitors,
    required this.weatherCondition,
    this.temperature,
    this.humidity,
    this.windSpeed,
    required this.activitiesPerformed,
    required this.equipmentUsed,
    required this.materialsUsed,
    required this.safetyObservations,
    required this.unsafeConditions,
    required this.nearMisses,
    required this.ppeComplianceRate,
    required this.ppeViolations,
    required this.incidentsReported,
    this.notes,
    required this.recommendations,
    required this.reportedBy,
    required this.supervisorApproval,
    this.approvedBy,
    this.approvalDate,
    required this.createdAt,
  });

  bool get hasSafetyIssues => unsafeConditions.isNotEmpty || nearMisses.isNotEmpty || ppeViolations.isNotEmpty;
  bool get isPPECompliant => ppeComplianceRate >= 95.0;
}

class Visitor {
  final String name;
  final String company;
  final String purpose;

  const Visitor({
    required this.name,
    required this.company,
    required this.purpose,
  });
}

class FieldActivity {
  final String description;
  final int duration; // minutos
  final List<String> personnel;

  const FieldActivity({
    required this.description,
    required this.duration,
    required this.personnel,
  });
}

class MaterialUsed {
  final String name;
  final double quantity;
  final String unit;

  const MaterialUsed({
    required this.name,
    required this.quantity,
    required this.unit,
  });
}

class PPEViolation {
  final String employeeId;
  final String violation;

  const PPEViolation({
    required this.employeeId,
    required this.violation,
  });
}

class PPEManagement {
  final String id;
  final String ppeId;
  final PPEType ppeType;
  final String? brand;
  final String? model;
  final String? serialNumber;
  final String assignedTo;
  final DateTime assignmentDate;
  final PPECondition condition;
  final DateTime? lastInspectionDate;
  final DateTime? nextInspectionDate;
  final DateTime? purchaseDate;
  final DateTime? expirationDate;
  final DateTime? retirementDate;
  final List<MaintenanceRecord> maintenanceHistory;
  final bool replacementNeeded;
  final String? replacementReason;
  final double? purchaseCost;
  final String? supplier;
  final DateTime createdAt;
  final DateTime updatedAt;

  const PPEManagement({
    required this.id,
    required this.ppeId,
    required this.ppeType,
    this.brand,
    this.model,
    this.serialNumber,
    required this.assignedTo,
    required this.assignmentDate,
    required this.condition,
    this.lastInspectionDate,
    this.nextInspectionDate,
    this.purchaseDate,
    this.expirationDate,
    this.retirementDate,
    required this.maintenanceHistory,
    required this.replacementNeeded,
    this.replacementReason,
    this.purchaseCost,
    this.supplier,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get needsInspection => nextInspectionDate != null && 
      DateTime.now().isAfter(nextInspectionDate!);
  
  bool get isExpired => expirationDate != null && 
      DateTime.now().isAfter(expirationDate!);
      
  bool get isInGoodCondition => condition == PPECondition.excellent || 
      condition == PPECondition.good;
}

class MaintenanceRecord {
  final DateTime date;
  final String type;
  final String notes;
  final String condition;

  const MaintenanceRecord({
    required this.date,
    required this.type,
    required this.notes,
    required this.condition,
  });
}

class HSEMetrics {
  final IncidentMetrics incidentMetrics;
  final PPEMetrics ppeMetrics;
  final CertificationMetrics certificationMetrics;
  final RiskAssessmentMetrics riskAssessmentMetrics;

  const HSEMetrics({
    required this.incidentMetrics,
    required this.ppeMetrics,
    required this.certificationMetrics,
    required this.riskAssessmentMetrics,
  });
}

class IncidentMetrics {
  final int totalIncidents;
  final int accidents;
  final int nearMisses;
  final int daysWithoutIncident;
  final List<IncidentTrend> incidentTrend;

  const IncidentMetrics({
    required this.totalIncidents,
    required this.accidents,
    required this.nearMisses,
    required this.daysWithoutIncident,
    required this.incidentTrend,
  });
}

class IncidentTrend {
  final DateTime weekStart;
  final DateTime weekEnd;
  final int incidentCount;

  const IncidentTrend({
    required this.weekStart,
    required this.weekEnd,
    required this.incidentCount,
  });
}

class PPEMetrics {
  final int totalPPEItems;
  final double ppeComplianceRate;
  final int ppeNeedingReplacement;
  final int upcomingInspections;

  const PPEMetrics({
    required this.totalPPEItems,
    required this.ppeComplianceRate,
    required this.ppeNeedingReplacement,
    required this.upcomingInspections,
  });
}

class CertificationMetrics {
  final int activeCertifications;
  final int expiredCertifications;
  final int pendingRenewals;
  final double certificationComplianceRate;

  const CertificationMetrics({
    required this.activeCertifications,
    required this.expiredCertifications,
    required this.pendingRenewals,
    required this.certificationComplianceRate,
  });
}

class RiskAssessmentMetrics {
  final int totalAssessments;
  final int highRiskActivities;
  final Map<RiskLevel, int> riskDistribution;

  const RiskAssessmentMetrics({
    required this.totalAssessments,
    required this.highRiskActivities,
    required this.riskDistribution,
  });
}
