// 📋 REF: API_INTEGRATION_GUIDE.md - Logistics Models
// 📋 REF: DEVELOPMENT_STANDARDS.md - Model Standards

import 'package:json_annotation/json_annotation.dart';

part 'logistics_models.g.dart';

// Enums para tipos de equipos y estados
enum AssetType {
  @JsonValue('vehicle')
  vehicle,
  @JsonValue('air_conditioning')
  airConditioning,
  @JsonValue('boat')
  boat,
  @JsonValue('welding_machine')
  weldingMachine,
  @JsonValue('specialized_equipment')
  specializedEquipment,
}

enum AssetStatus {
  @JsonValue('active')
  active,
  @JsonValue('maintenance')
  maintenance,
  @JsonValue('out_of_service')
  outOfService,
  @JsonValue('repair')
  repair,
  @JsonValue('available')
  available,
  @JsonValue('in_use')
  inUse,
}

enum MaintenanceType {
  @JsonValue('preventive')
  preventive,
  @JsonValue('corrective')
  corrective,
  @JsonValue('emergency')
  emergency,
  @JsonValue('inspection')
  inspection,
}

enum MaintenanceStatus {
  @JsonValue('scheduled')
  scheduled,
  @JsonValue('in_progress')
  inProgress,
  @JsonValue('completed')
  completed,
  @JsonValue('cancelled')
  cancelled,
  @JsonValue('overdue')
  overdue,
}

// Modelo principal de activos de logística
@JsonSerializable()
class LogisticsAsset {
  final String id;
  final String assetCode;
  final String name;
  final AssetType type;
  final String? brand;
  final String? model;
  final String? serialNumber;
  final int? year;
  final AssetStatus status;
  final String? location;
  final String? assignedTo;
  final DateTime purchaseDate;
  final double purchasePrice;
  final double? currentValue;
  final String? supplier;
  final String? description;
  final Map<String, dynamic>? specifications;
  final List<String>? documents;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;

  // Campos específicos para vehículos
  final String? licensePlate;
  final String? vinNumber;
  final String? engineNumber;
  final double? mileage;
  final String? fuelType;
  final double? fuelCapacity;
  final DateTime? insuranceExpiry;
  final String? insurancePolicy;
  final DateTime? registrationExpiry;
  final String? registrationNumber;

  LogisticsAsset({
    required this.id,
    required this.assetCode,
    required this.name,
    required this.type,
    this.brand,
    this.model,
    this.serialNumber,
    this.year,
    required this.status,
    this.location,
    this.assignedTo,
    required this.purchaseDate,
    required this.purchasePrice,
    this.currentValue,
    this.supplier,
    this.description,
    this.specifications,
    this.documents,
    required this.createdAt,
    required this.updatedAt,
    required this.isActive,
    this.licensePlate,
    this.vinNumber,
    this.engineNumber,
    this.mileage,
    this.fuelType,
    this.fuelCapacity,
    this.insuranceExpiry,
    this.insurancePolicy,
    this.registrationExpiry,
    this.registrationNumber,
  });

  factory LogisticsAsset.fromJson(Map<String, dynamic> json) {
    // Mapear _id del backend a id del frontend
    if (json['_id'] != null && json['id'] == null) {
      json['id'] = json['_id'].toString();
    }
    
    // Manejar valores null para evitar errores de tipo - campos requeridos
    json['id'] = (json['id'] ?? '').toString();
    json['assetCode'] = (json['assetCode'] ?? json['asset_code'] ?? '').toString();
    json['name'] = (json['name'] ?? '').toString();
    
    // Convertir valores de tipo del español al inglés
    String typeValue = (json['type'] ?? json['asset_type'] ?? 'vehicle').toString();
    switch (typeValue.toLowerCase()) {
      case 'vehiculo':
      case 'vehículo':
        json['type'] = 'vehicle';
        break;
      case 'aire_acondicionado':
      case 'aire acondicionado':
        json['type'] = 'air_conditioning';
        break;
      case 'barco':
      case 'embarcacion':
      case 'embarcación':
        json['type'] = 'boat';
        break;
      case 'maquina_soldadura':
      case 'máquina soldadura':
      case 'soldadura':
        json['type'] = 'welding_machine';
        break;
      case 'equipo_especializado':
      case 'equipo especializado':
        json['type'] = 'specialized_equipment';
        break;
      default:
        json['type'] = typeValue.toLowerCase();
    }
    
    // Convertir valores de estado del español al inglés
    String statusValue = (json['status'] ?? 'active').toString();
    switch (statusValue.toLowerCase()) {
      case 'activo':
        json['status'] = 'active';
        break;
      case 'mantenimiento':
      case 'en_mantenimiento':
      case 'en mantenimiento':
        json['status'] = 'maintenance';
        break;
      case 'fuera_de_servicio':
      case 'fuera de servicio':
      case 'fuera_servicio':
        json['status'] = 'out_of_service';
        break;
      case 'reparacion':
      case 'reparación':
      case 'en_reparacion':
      case 'en reparacion':
      case 'en_reparación':
      case 'en reparación':
        json['status'] = 'repair';
        break;
      case 'disponible':
        json['status'] = 'available';
        break;
      case 'en_uso':
      case 'en uso':
      case 'uso':
        json['status'] = 'in_use';
        break;
      default:
        json['status'] = statusValue.toLowerCase();
    }
    
    json['purchaseDate'] = (json['purchaseDate'] ?? json['purchase_date'] ?? DateTime.now().toIso8601String()).toString();
    json['purchasePrice'] = (json['purchasePrice'] ?? json['purchase_price'] ?? 0.0);
    json['createdAt'] = (json['createdAt'] ?? json['created_at'] ?? DateTime.now().toIso8601String()).toString();
    json['updatedAt'] = (json['updatedAt'] ?? json['updated_at'] ?? DateTime.now().toIso8601String()).toString();
    // Para logística, un asset está activo si tiene status
    json['isActive'] = json['isActive'] ?? json['is_active'] ?? (json['status'] != null && json['status'].toString().isNotEmpty);
    
    // Manejar valores null para campos opcionales - convertir a string si no son null
    if (json['brand'] != null) json['brand'] = json['brand'].toString();
    if (json['manufacturer'] != null) json['brand'] = json['manufacturer'].toString(); // Mapear manufacturer a brand
    if (json['model'] != null) json['model'] = json['model'].toString();
    if (json['serialNumber'] != null) json['serialNumber'] = json['serialNumber'].toString();
    if (json['serial_number'] != null) json['serialNumber'] = json['serial_number'].toString();
    if (json['location'] != null) json['location'] = json['location'].toString();
    if (json['assignedTo'] != null) json['assignedTo'] = json['assignedTo'].toString();
    if (json['assigned_to'] != null) json['assignedTo'] = json['assigned_to'].toString();
    if (json['supplier'] != null) json['supplier'] = json['supplier'].toString();
    if (json['description'] != null) json['description'] = json['description'].toString();
    if (json['licensePlate'] != null) json['licensePlate'] = json['licensePlate'].toString();
    if (json['vinNumber'] != null) json['vinNumber'] = json['vinNumber'].toString();
    if (json['engineNumber'] != null) json['engineNumber'] = json['engineNumber'].toString();
    if (json['fuelType'] != null) json['fuelType'] = json['fuelType'].toString();
    if (json['insurancePolicy'] != null) json['insurancePolicy'] = json['insurancePolicy'].toString();
    if (json['registrationNumber'] != null) json['registrationNumber'] = json['registrationNumber'].toString();
    
    // Manejar arrays
    json['documents'] = json['documents'] ?? <String>[];
    json['specifications'] = json['specifications'] ?? <String, dynamic>{};
    
    return _$LogisticsAssetFromJson(json);
  }

  Map<String, dynamic> toJson() => _$LogisticsAssetToJson(this);

  bool get isVehicle => type == AssetType.vehicle;
}

// Modelo para estadísticas de logística
@JsonSerializable()
class LogisticsStats {
  final int totalAssets;
  final int activeAssets;
  final int inMaintenanceAssets;
  final int outOfServiceAssets;
  final int totalFuelRequests;
  final int pendingFuelRequests;
  final int totalMaintenanceRecords;
  final int pendingMaintenanceRecords;

  LogisticsStats({
    this.totalAssets = 0,
    this.activeAssets = 0,
    this.inMaintenanceAssets = 0,
    this.outOfServiceAssets = 0,
    this.totalFuelRequests = 0,
    this.pendingFuelRequests = 0,
    this.totalMaintenanceRecords = 0,
    this.pendingMaintenanceRecords = 0,
  });

  factory LogisticsStats.fromJson(Map<String, dynamic> json) {
    return _$LogisticsStatsFromJson(json);
  }

  Map<String, dynamic> toJson() => _$LogisticsStatsToJson(this);
}

// Modelo para registros de mantenimiento
@JsonSerializable()
class MaintenanceRecord {
  final String id;
  final String assetId;
  final MaintenanceType type;
  final MaintenanceStatus status;
  final String title;
  final String description;
  final DateTime scheduledDate;
  final DateTime? completedDate;
  final String? technician;
  final String? workshop;
  final double? cost;
  final double? mileageAtMaintenance;
  final List<String>? partsReplaced;
  final List<String>? documents;
  final String? notes;
  final DateTime? nextMaintenanceDate;
  final double? nextMaintenanceMileage;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  MaintenanceRecord({
    required this.id,
    required this.assetId,
    required this.type,
    required this.status,
    required this.title,
    required this.description,
    required this.scheduledDate,
    this.completedDate,
    this.technician,
    this.workshop,
    this.cost,
    this.mileageAtMaintenance,
    this.partsReplaced,
    this.documents,
    this.notes,
    this.nextMaintenanceDate,
    this.nextMaintenanceMileage,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MaintenanceRecord.fromJson(Map<String, dynamic> json) {
    if (json['_id'] != null && json['id'] == null) {
      json['id'] = json['_id'].toString();
    }
    
    // Manejar valores null para campos requeridos
    json['id'] = (json['id'] ?? '').toString();
    json['assetId'] = (json['assetId'] ?? json['asset_id'] ?? '').toString();
    
    // Convertir valores de tipo del español al inglés
    String typeValue = (json['type'] ?? 'preventive').toString();
    switch (typeValue.toLowerCase()) {
      case 'preventivo':
        json['type'] = 'preventive';
        break;
      case 'correctivo':
        json['type'] = 'corrective';
        break;
      case 'emergencia':
        json['type'] = 'emergency';
        break;
      case 'inspeccion':
      case 'inspección':
        json['type'] = 'inspection';
        break;
      default:
        json['type'] = typeValue.toLowerCase();
    }
    
    // Convertir valores de estado del español al inglés
    String statusValue = (json['status'] ?? 'scheduled').toString();
    switch (statusValue.toLowerCase()) {
      case 'programado':
        json['status'] = 'scheduled';
        break;
      case 'en_progreso':
      case 'en progreso':
        json['status'] = 'in_progress';
        break;
      case 'completado':
        json['status'] = 'completed';
        break;
      case 'cancelado':
        json['status'] = 'cancelled';
        break;
      case 'vencido':
        json['status'] = 'overdue';
        break;
      default:
        json['status'] = statusValue.toLowerCase();
    }
    
    json['title'] = (json['title'] ?? '').toString();
    json['description'] = (json['description'] ?? '').toString();
    json['scheduledDate'] = (json['scheduledDate'] ?? json['scheduled_date'] ?? DateTime.now().toIso8601String()).toString();
    json['createdBy'] = (json['createdBy'] ?? json['created_by'] ?? '').toString();
    json['createdAt'] = (json['createdAt'] ?? json['created_at'] ?? DateTime.now().toIso8601String()).toString();
    json['updatedAt'] = (json['updatedAt'] ?? json['updated_at'] ?? DateTime.now().toIso8601String()).toString();
    
    // Manejar campos opcionales
    if (json['technician'] != null) json['technician'] = json['technician'].toString();
    if (json['workshop'] != null) json['workshop'] = json['workshop'].toString();
    if (json['notes'] != null) json['notes'] = json['notes'].toString();
    
    // Manejar arrays
    json['partsReplaced'] = json['partsReplaced'] ?? json['parts_replaced'] ?? <String>[];
    json['documents'] = json['documents'] ?? <String>[];
    
    return _$MaintenanceRecordFromJson(json);
  }

  Map<String, dynamic> toJson() => _$MaintenanceRecordToJson(this);

  bool get isOverdue => 
      status == MaintenanceStatus.scheduled && 
      scheduledDate.isBefore(DateTime.now());

  bool get isCompleted => status == MaintenanceStatus.completed;
}

// Modelo para registro de combustible
@JsonSerializable()
class FuelRecord {
  final String id;
  final String assetId;
  final String assetName;
  final String assetCode;
  final String requestedBy;
  final double quantity;
  final String fuelType;
  final String status;
  final DateTime requestDate;
  final DateTime? approvedDate;
  final String? approvedBy;
  final String purpose;
  final double? cost;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  FuelRecord({
    required this.id,
    required this.assetId,
    required this.assetName,
    required this.assetCode,
    required this.requestedBy,
    required this.quantity,
    required this.fuelType,
    required this.status,
    required this.requestDate,
    this.approvedDate,
    this.approvedBy,
    required this.purpose,
    this.cost,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory FuelRecord.fromJson(Map<String, dynamic> json) {
    if (json['_id'] != null && json['id'] == null) {
      json['id'] = json['_id'].toString();
    }
    
    // Manejar valores null para campos requeridos
    json['id'] = (json['id'] ?? '').toString();
    json['assetId'] = (json['assetId'] ?? json['asset_id'] ?? '').toString();
    json['assetName'] = (json['assetName'] ?? json['asset_name'] ?? '').toString();
    json['assetCode'] = (json['assetCode'] ?? json['asset_code'] ?? '').toString();
    json['requestedBy'] = (json['requestedBy'] ?? json['requested_by'] ?? '').toString();
    json['quantity'] = (json['quantity'] ?? 0.0);
    json['fuelType'] = (json['fuelType'] ?? json['fuel_type'] ?? '').toString();
    
    // Convertir valores de estado del español al inglés
    String statusValue = (json['status'] ?? 'pending').toString();
    switch (statusValue.toLowerCase()) {
      case 'pendiente':
        json['status'] = 'pending';
        break;
      case 'aprobado':
        json['status'] = 'approved';
        break;
      case 'rechazado':
        json['status'] = 'rejected';
        break;
      case 'entregado':
        json['status'] = 'delivered';
        break;
      case 'cancelado':
        json['status'] = 'cancelled';
        break;
      default:
        json['status'] = statusValue.toLowerCase();
    }
    
    json['requestDate'] = (json['requestDate'] ?? json['request_date'] ?? DateTime.now().toIso8601String()).toString();
    json['purpose'] = (json['purpose'] ?? '').toString();
    json['createdAt'] = (json['createdAt'] ?? json['created_at'] ?? DateTime.now().toIso8601String()).toString();
    json['updatedAt'] = (json['updatedAt'] ?? json['updated_at'] ?? DateTime.now().toIso8601String()).toString();
    
    // Manejar campos opcionales
    if (json['approvedBy'] != null) json['approvedBy'] = json['approvedBy'].toString();
    if (json['notes'] != null) json['notes'] = json['notes'].toString();
    
    return _$FuelRecordFromJson(json);
  }

  Map<String, dynamic> toJson() => _$FuelRecordToJson(this);
}

// Modelo para alertas de mantenimiento
@JsonSerializable()
class MaintenanceAlert {
  final String id;
  final String assetId;
  final String assetName;
  final String alertType;
  final String message;
  final String severity;
  final DateTime dueDate;
  final bool isRead;
  final DateTime createdAt;

  MaintenanceAlert({
    required this.id,
    required this.assetId,
    required this.assetName,
    required this.alertType,
    required this.message,
    required this.severity,
    required this.dueDate,
    required this.isRead,
    required this.createdAt,
  });

  factory MaintenanceAlert.fromJson(Map<String, dynamic> json) {
    if (json['_id'] != null && json['id'] == null) {
      json['id'] = json['_id'].toString();
    }
    
    // Manejar valores null para campos requeridos
    json['id'] = (json['id'] ?? '').toString();
    json['assetId'] = (json['assetId'] ?? json['asset_id'] ?? '').toString();
    json['assetName'] = (json['assetName'] ?? json['asset_name'] ?? '').toString();
    json['alertType'] = (json['alertType'] ?? json['alert_type'] ?? '').toString();
    json['message'] = (json['message'] ?? '').toString();
    json['severity'] = (json['severity'] ?? 'medium').toString();
    json['dueDate'] = (json['dueDate'] ?? json['due_date'] ?? DateTime.now().toIso8601String()).toString();
    json['isRead'] = json['isRead'] ?? json['is_read'] ?? false;
    json['createdAt'] = (json['createdAt'] ?? json['created_at'] ?? DateTime.now().toIso8601String()).toString();
    
    return _$MaintenanceAlertFromJson(json);
  }

  Map<String, dynamic> toJson() => _$MaintenanceAlertToJson(this);
}

// Modelo para pólizas de seguro
@JsonSerializable()
class InsurancePolicy {
  final String id;
  final String assetId;
  final String assetName;
  final String assetCode;
  final String policyNumber;
  final String insuranceCompany;
  final String coverage;
  final DateTime startDate;
  final DateTime endDate;
  final double premium;
  final String status;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  InsurancePolicy({
    required this.id,
    required this.assetId,
    required this.assetName,
    required this.assetCode,
    required this.policyNumber,
    required this.insuranceCompany,
    required this.coverage,
    required this.startDate,
    required this.endDate,
    required this.premium,
    required this.status,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory InsurancePolicy.fromJson(Map<String, dynamic> json) {
    if (json['_id'] != null && json['id'] == null) {
      json['id'] = json['_id'].toString();
    }
    
    // Manejar valores null para campos requeridos
    json['id'] = (json['id'] ?? '').toString();
    json['assetId'] = (json['assetId'] ?? json['asset_id'] ?? '').toString();
    json['assetName'] = (json['assetName'] ?? json['asset_name'] ?? '').toString();
    json['assetCode'] = (json['assetCode'] ?? json['asset_code'] ?? '').toString();
    json['policyNumber'] = (json['policyNumber'] ?? json['policy_number'] ?? '').toString();
    json['insuranceCompany'] = (json['insuranceCompany'] ?? json['insurance_company'] ?? '').toString();
    json['coverage'] = (json['coverage'] ?? '').toString();
    json['startDate'] = (json['startDate'] ?? json['start_date'] ?? DateTime.now().toIso8601String()).toString();
    json['endDate'] = (json['endDate'] ?? json['end_date'] ?? DateTime.now().add(Duration(days: 365)).toIso8601String()).toString();
    json['premium'] = (json['premium'] ?? 0.0);
    json['status'] = (json['status'] ?? 'active').toString();
    json['createdAt'] = (json['createdAt'] ?? json['created_at'] ?? DateTime.now().toIso8601String()).toString();
    json['updatedAt'] = (json['updatedAt'] ?? json['updated_at'] ?? DateTime.now().toIso8601String()).toString();
    
    // Manejar campos opcionales
    if (json['notes'] != null) json['notes'] = json['notes'].toString();
    
    return _$InsurancePolicyFromJson(json);
  }

  Map<String, dynamic> toJson() => _$InsurancePolicyToJson(this);
}

// Modelo para alertas de seguro
@JsonSerializable()
class InsuranceAlert {
  final String id;
  final String policyId;
  final String assetName;
  final String message;
  final String severity;
  final DateTime expiryDate;
  final bool isRead;
  final DateTime createdAt;

  InsuranceAlert({
    required this.id,
    required this.policyId,
    required this.assetName,
    required this.message,
    required this.severity,
    required this.expiryDate,
    required this.isRead,
    required this.createdAt,
  });

  factory InsuranceAlert.fromJson(Map<String, dynamic> json) {
    if (json['_id'] != null && json['id'] == null) {
      json['id'] = json['_id'];
    }
    return _$InsuranceAlertFromJson(json);
  }

  Map<String, dynamic> toJson() => _$InsuranceAlertToJson(this);
}

// Modelo para renovaciones de seguro
@JsonSerializable()
class InsuranceRenewal {
  final String id;
  final String policyId;
  final String assetId;
  final DateTime renewalDate;
  final double newPremium;
  final String status;
  final String? notes;
  final DateTime createdAt;

  InsuranceRenewal({
    required this.id,
    required this.policyId,
    required this.assetId,
    required this.renewalDate,
    required this.newPremium,
    required this.status,
    this.notes,
    required this.createdAt,
  });

  factory InsuranceRenewal.fromJson(Map<String, dynamic> json) {
    if (json['_id'] != null && json['id'] == null) {
      json['id'] = json['_id'];
    }
    return _$InsuranceRenewalFromJson(json);
  }

  Map<String, dynamic> toJson() => _$InsuranceRenewalToJson(this);
}

// Modelo para registros de llantas
@JsonSerializable()
class TireRecord {
  final String id;
  final String assetId;
  final String assetName;
  final String tirePosition;
  final String tireBrand;
  final String tireModel;
  final String tireSize;
  final DateTime installationDate;
  final double mileageAtInstallation;
  final double? currentMileage;
  final String status;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  TireRecord({
    required this.id,
    required this.assetId,
    required this.assetName,
    required this.tirePosition,
    required this.tireBrand,
    required this.tireModel,
    required this.tireSize,
    required this.installationDate,
    required this.mileageAtInstallation,
    this.currentMileage,
    required this.status,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TireRecord.fromJson(Map<String, dynamic> json) {
    if (json['_id'] != null && json['id'] == null) {
      json['id'] = json['_id'].toString();
    }
    
    // Manejar valores null para campos requeridos
    json['id'] = (json['id'] ?? '').toString();
    json['assetId'] = (json['assetId'] ?? json['asset_id'] ?? '').toString();
    json['assetName'] = (json['assetName'] ?? json['asset_name'] ?? '').toString();
    json['tirePosition'] = (json['tirePosition'] ?? json['tire_position'] ?? '').toString();
    json['tireBrand'] = (json['tireBrand'] ?? json['tire_brand'] ?? '').toString();
    json['tireModel'] = (json['tireModel'] ?? json['tire_model'] ?? '').toString();
    json['tireSize'] = (json['tireSize'] ?? json['tire_size'] ?? '').toString();
    json['installationDate'] = (json['installationDate'] ?? json['installation_date'] ?? DateTime.now().toIso8601String()).toString();
    json['mileageAtInstallation'] = (json['mileageAtInstallation'] ?? json['mileage_at_installation'] ?? 0.0);
    json['status'] = (json['status'] ?? 'active').toString();
    json['createdAt'] = (json['createdAt'] ?? json['created_at'] ?? DateTime.now().toIso8601String()).toString();
    json['updatedAt'] = (json['updatedAt'] ?? json['updated_at'] ?? DateTime.now().toIso8601String()).toString();
    
    // Manejar campos opcionales
    if (json['notes'] != null) json['notes'] = json['notes'].toString();
    
    return _$TireRecordFromJson(json);
  }

  Map<String, dynamic> toJson() => _$TireRecordToJson(this);
}

// Modelo para elementos de solicitud de combustible
@JsonSerializable()
class FuelRequestItem {
  final String id;
  final String assetId;
  final String assetName;
  final String assetCode;
  final String operatorId;
  final String operatorName;
  final double quantity;
  final String fuelType;
  final String purpose;
  final double? estimatedCost;
  final String? notes;

  FuelRequestItem({
    required this.id,
    required this.assetId,
    required this.assetName,
    required this.assetCode,
    required this.operatorId,
    required this.operatorName,
    required this.quantity,
    required this.fuelType,
    required this.purpose,
    this.estimatedCost,
    this.notes,
  });

  factory FuelRequestItem.fromJson(Map<String, dynamic> json) {
    if (json['_id'] != null && json['id'] == null) {
      json['id'] = json['_id'].toString();
    }
    
    // Manejar valores null para campos requeridos
    json['id'] = (json['id'] ?? '').toString();
    json['assetId'] = (json['assetId'] ?? json['asset_id'] ?? '').toString();
    json['assetName'] = (json['assetName'] ?? json['asset_name'] ?? '').toString();
    json['assetCode'] = (json['assetCode'] ?? json['asset_code'] ?? '').toString();
    json['operatorId'] = (json['operatorId'] ?? json['operator_id'] ?? '').toString();
    json['operatorName'] = (json['operatorName'] ?? json['operator_name'] ?? '').toString();
    json['quantity'] = (json['quantity'] ?? 0.0);
    json['fuelType'] = (json['fuelType'] ?? json['fuel_type'] ?? '').toString();
    json['purpose'] = (json['purpose'] ?? '').toString();
    
    // Manejar campos opcionales
    if (json['notes'] != null) json['notes'] = json['notes'].toString();
    
    return _$FuelRequestItemFromJson(json);
  }

  Map<String, dynamic> toJson() => _$FuelRequestItemToJson(this);
}

// Modelo para solicitudes de combustible
@JsonSerializable()
class FuelRequest {
  final String id;
  final String requestNumber;
  final String requestedBy;
  final String requestedByName;
  final String department;
  final String status;
  final DateTime requestDate;
  final DateTime? approvedDate;
  final String? approvedBy;
  final String? approvedByName;
  final double totalQuantity;
  final double? totalCost;
  final String? notes;
  final String? rejectionReason;
  final List<FuelRequestItem> items;
  final DateTime createdAt;
  final DateTime updatedAt;

  FuelRequest({
    required this.id,
    required this.requestNumber,
    required this.requestedBy,
    required this.requestedByName,
    required this.department,
    required this.status,
    required this.requestDate,
    this.approvedDate,
    this.approvedBy,
    this.approvedByName,
    required this.totalQuantity,
    this.totalCost,
    this.notes,
    this.rejectionReason,
    required this.items,
    required this.createdAt,
    required this.updatedAt,
  });

  factory FuelRequest.fromJson(Map<String, dynamic> json) {
    if (json['_id'] != null && json['id'] == null) {
      json['id'] = json['_id'].toString();
    }
    
    // Manejar valores null para campos requeridos
    json['id'] = (json['id'] ?? '').toString();
    json['requestNumber'] = (json['requestNumber'] ?? json['request_number'] ?? '').toString();
    json['requestedBy'] = (json['requestedBy'] ?? json['requested_by'] ?? '').toString();
    json['requestedByName'] = (json['requestedByName'] ?? json['requested_by_name'] ?? '').toString();
    json['department'] = (json['department'] ?? '').toString();
    json['status'] = (json['status'] ?? 'pending').toString();
    json['requestDate'] = (json['requestDate'] ?? json['request_date'] ?? DateTime.now().toIso8601String()).toString();
    json['totalQuantity'] = (json['totalQuantity'] ?? json['total_quantity'] ?? 0.0);
    json['createdAt'] = (json['createdAt'] ?? json['created_at'] ?? DateTime.now().toIso8601String()).toString();
    json['updatedAt'] = (json['updatedAt'] ?? json['updated_at'] ?? DateTime.now().toIso8601String()).toString();
    
    // Manejar campos opcionales
    if (json['approvedBy'] != null) json['approvedBy'] = json['approvedBy'].toString();
    if (json['approvedByName'] != null) json['approvedByName'] = json['approvedByName'].toString();
    if (json['notes'] != null) json['notes'] = json['notes'].toString();
    if (json['rejectionReason'] != null) json['rejectionReason'] = json['rejectionReason'].toString();
    
    // Manejar array de items
    if (json['items'] != null) {
      List<dynamic> itemsJson = json['items'] as List<dynamic>;
      json['items'] = itemsJson.map((item) => FuelRequestItem.fromJson(item)).toList();
    } else {
      json['items'] = <FuelRequestItem>[];
    }
    
    return _$FuelRequestFromJson(json);
  }

  Map<String, dynamic> toJson() => _$FuelRequestToJson(this);
}
