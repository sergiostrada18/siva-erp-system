// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'logistics_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LogisticsAsset _$LogisticsAssetFromJson(Map<String, dynamic> json) =>
    LogisticsAsset(
      id: json['id'] as String,
      assetCode: json['assetCode'] as String,
      name: json['name'] as String,
      type: $enumDecode(_$AssetTypeEnumMap, json['type']),
      brand: json['brand'] as String?,
      model: json['model'] as String?,
      serialNumber: json['serialNumber'] as String?,
      year: (json['year'] as num?)?.toInt(),
      status: $enumDecode(_$AssetStatusEnumMap, json['status']),
      location: json['location'] as String?,
      assignedTo: json['assignedTo'] as String?,
      purchaseDate: DateTime.parse(json['purchaseDate'] as String),
      purchasePrice: (json['purchasePrice'] as num).toDouble(),
      currentValue: (json['currentValue'] as num?)?.toDouble(),
      supplier: json['supplier'] as String?,
      description: json['description'] as String?,
      specifications: json['specifications'] as Map<String, dynamic>?,
      documents: (json['documents'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      isActive: json['isActive'] as bool,
      licensePlate: json['licensePlate'] as String?,
      vinNumber: json['vinNumber'] as String?,
      engineNumber: json['engineNumber'] as String?,
      mileage: (json['mileage'] as num?)?.toDouble(),
      fuelType: json['fuelType'] as String?,
      fuelCapacity: (json['fuelCapacity'] as num?)?.toDouble(),
      insuranceExpiry: json['insuranceExpiry'] == null
          ? null
          : DateTime.parse(json['insuranceExpiry'] as String),
      insurancePolicy: json['insurancePolicy'] as String?,
      registrationExpiry: json['registrationExpiry'] == null
          ? null
          : DateTime.parse(json['registrationExpiry'] as String),
      registrationNumber: json['registrationNumber'] as String?,
    );

Map<String, dynamic> _$LogisticsAssetToJson(LogisticsAsset instance) =>
    <String, dynamic>{
      'id': instance.id,
      'assetCode': instance.assetCode,
      'name': instance.name,
      'type': _$AssetTypeEnumMap[instance.type]!,
      'brand': instance.brand,
      'model': instance.model,
      'serialNumber': instance.serialNumber,
      'year': instance.year,
      'status': _$AssetStatusEnumMap[instance.status]!,
      'location': instance.location,
      'assignedTo': instance.assignedTo,
      'purchaseDate': instance.purchaseDate.toIso8601String(),
      'purchasePrice': instance.purchasePrice,
      'currentValue': instance.currentValue,
      'supplier': instance.supplier,
      'description': instance.description,
      'specifications': instance.specifications,
      'documents': instance.documents,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'isActive': instance.isActive,
      'licensePlate': instance.licensePlate,
      'vinNumber': instance.vinNumber,
      'engineNumber': instance.engineNumber,
      'mileage': instance.mileage,
      'fuelType': instance.fuelType,
      'fuelCapacity': instance.fuelCapacity,
      'insuranceExpiry': instance.insuranceExpiry?.toIso8601String(),
      'insurancePolicy': instance.insurancePolicy,
      'registrationExpiry': instance.registrationExpiry?.toIso8601String(),
      'registrationNumber': instance.registrationNumber,
    };

const _$AssetTypeEnumMap = {
  AssetType.vehicle: 'vehicle',
  AssetType.airConditioning: 'air_conditioning',
  AssetType.boat: 'boat',
  AssetType.weldingMachine: 'welding_machine',
  AssetType.specializedEquipment: 'specialized_equipment',
};

const _$AssetStatusEnumMap = {
  AssetStatus.active: 'active',
  AssetStatus.maintenance: 'maintenance',
  AssetStatus.outOfService: 'out_of_service',
  AssetStatus.repair: 'repair',
  AssetStatus.available: 'available',
  AssetStatus.inUse: 'in_use',
};

LogisticsStats _$LogisticsStatsFromJson(Map<String, dynamic> json) =>
    LogisticsStats(
      totalAssets: (json['totalAssets'] as num?)?.toInt() ?? 0,
      activeAssets: (json['activeAssets'] as num?)?.toInt() ?? 0,
      inMaintenanceAssets: (json['inMaintenanceAssets'] as num?)?.toInt() ?? 0,
      outOfServiceAssets: (json['outOfServiceAssets'] as num?)?.toInt() ?? 0,
      totalFuelRequests: (json['totalFuelRequests'] as num?)?.toInt() ?? 0,
      pendingFuelRequests: (json['pendingFuelRequests'] as num?)?.toInt() ?? 0,
      totalMaintenanceRecords:
          (json['totalMaintenanceRecords'] as num?)?.toInt() ?? 0,
      pendingMaintenanceRecords:
          (json['pendingMaintenanceRecords'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$LogisticsStatsToJson(LogisticsStats instance) =>
    <String, dynamic>{
      'totalAssets': instance.totalAssets,
      'activeAssets': instance.activeAssets,
      'inMaintenanceAssets': instance.inMaintenanceAssets,
      'outOfServiceAssets': instance.outOfServiceAssets,
      'totalFuelRequests': instance.totalFuelRequests,
      'pendingFuelRequests': instance.pendingFuelRequests,
      'totalMaintenanceRecords': instance.totalMaintenanceRecords,
      'pendingMaintenanceRecords': instance.pendingMaintenanceRecords,
    };

MaintenanceRecord _$MaintenanceRecordFromJson(Map<String, dynamic> json) =>
    MaintenanceRecord(
      id: json['id'] as String,
      assetId: json['assetId'] as String,
      type: $enumDecode(_$MaintenanceTypeEnumMap, json['type']),
      status: $enumDecode(_$MaintenanceStatusEnumMap, json['status']),
      title: json['title'] as String,
      description: json['description'] as String,
      scheduledDate: DateTime.parse(json['scheduledDate'] as String),
      completedDate: json['completedDate'] == null
          ? null
          : DateTime.parse(json['completedDate'] as String),
      technician: json['technician'] as String?,
      workshop: json['workshop'] as String?,
      cost: (json['cost'] as num?)?.toDouble(),
      mileageAtMaintenance: (json['mileageAtMaintenance'] as num?)?.toDouble(),
      partsReplaced: (json['partsReplaced'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      documents: (json['documents'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      notes: json['notes'] as String?,
      nextMaintenanceDate: json['nextMaintenanceDate'] == null
          ? null
          : DateTime.parse(json['nextMaintenanceDate'] as String),
      nextMaintenanceMileage: (json['nextMaintenanceMileage'] as num?)
          ?.toDouble(),
      createdBy: json['createdBy'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$MaintenanceRecordToJson(MaintenanceRecord instance) =>
    <String, dynamic>{
      'id': instance.id,
      'assetId': instance.assetId,
      'type': _$MaintenanceTypeEnumMap[instance.type]!,
      'status': _$MaintenanceStatusEnumMap[instance.status]!,
      'title': instance.title,
      'description': instance.description,
      'scheduledDate': instance.scheduledDate.toIso8601String(),
      'completedDate': instance.completedDate?.toIso8601String(),
      'technician': instance.technician,
      'workshop': instance.workshop,
      'cost': instance.cost,
      'mileageAtMaintenance': instance.mileageAtMaintenance,
      'partsReplaced': instance.partsReplaced,
      'documents': instance.documents,
      'notes': instance.notes,
      'nextMaintenanceDate': instance.nextMaintenanceDate?.toIso8601String(),
      'nextMaintenanceMileage': instance.nextMaintenanceMileage,
      'createdBy': instance.createdBy,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

const _$MaintenanceTypeEnumMap = {
  MaintenanceType.preventive: 'preventive',
  MaintenanceType.corrective: 'corrective',
  MaintenanceType.emergency: 'emergency',
  MaintenanceType.inspection: 'inspection',
};

const _$MaintenanceStatusEnumMap = {
  MaintenanceStatus.scheduled: 'scheduled',
  MaintenanceStatus.inProgress: 'in_progress',
  MaintenanceStatus.completed: 'completed',
  MaintenanceStatus.cancelled: 'cancelled',
  MaintenanceStatus.overdue: 'overdue',
};

FuelRecord _$FuelRecordFromJson(Map<String, dynamic> json) => FuelRecord(
  id: json['id'] as String,
  assetId: json['assetId'] as String,
  assetName: json['assetName'] as String,
  assetCode: json['assetCode'] as String,
  requestedBy: json['requestedBy'] as String,
  quantity: (json['quantity'] as num).toDouble(),
  fuelType: json['fuelType'] as String,
  status: json['status'] as String,
  requestDate: DateTime.parse(json['requestDate'] as String),
  approvedDate: json['approvedDate'] == null
      ? null
      : DateTime.parse(json['approvedDate'] as String),
  approvedBy: json['approvedBy'] as String?,
  purpose: json['purpose'] as String,
  cost: (json['cost'] as num?)?.toDouble(),
  notes: json['notes'] as String?,
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$FuelRecordToJson(FuelRecord instance) =>
    <String, dynamic>{
      'id': instance.id,
      'assetId': instance.assetId,
      'assetName': instance.assetName,
      'assetCode': instance.assetCode,
      'requestedBy': instance.requestedBy,
      'quantity': instance.quantity,
      'fuelType': instance.fuelType,
      'status': instance.status,
      'requestDate': instance.requestDate.toIso8601String(),
      'approvedDate': instance.approvedDate?.toIso8601String(),
      'approvedBy': instance.approvedBy,
      'purpose': instance.purpose,
      'cost': instance.cost,
      'notes': instance.notes,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

MaintenanceAlert _$MaintenanceAlertFromJson(Map<String, dynamic> json) =>
    MaintenanceAlert(
      id: json['id'] as String,
      assetId: json['assetId'] as String,
      assetName: json['assetName'] as String,
      alertType: json['alertType'] as String,
      message: json['message'] as String,
      severity: json['severity'] as String,
      dueDate: DateTime.parse(json['dueDate'] as String),
      isRead: json['isRead'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$MaintenanceAlertToJson(MaintenanceAlert instance) =>
    <String, dynamic>{
      'id': instance.id,
      'assetId': instance.assetId,
      'assetName': instance.assetName,
      'alertType': instance.alertType,
      'message': instance.message,
      'severity': instance.severity,
      'dueDate': instance.dueDate.toIso8601String(),
      'isRead': instance.isRead,
      'createdAt': instance.createdAt.toIso8601String(),
    };

InsurancePolicy _$InsurancePolicyFromJson(Map<String, dynamic> json) =>
    InsurancePolicy(
      id: json['id'] as String,
      assetId: json['assetId'] as String,
      assetName: json['assetName'] as String,
      assetCode: json['assetCode'] as String,
      policyNumber: json['policyNumber'] as String,
      insuranceCompany: json['insuranceCompany'] as String,
      coverage: json['coverage'] as String,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      premium: (json['premium'] as num).toDouble(),
      status: json['status'] as String,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$InsurancePolicyToJson(InsurancePolicy instance) =>
    <String, dynamic>{
      'id': instance.id,
      'assetId': instance.assetId,
      'assetName': instance.assetName,
      'assetCode': instance.assetCode,
      'policyNumber': instance.policyNumber,
      'insuranceCompany': instance.insuranceCompany,
      'coverage': instance.coverage,
      'startDate': instance.startDate.toIso8601String(),
      'endDate': instance.endDate.toIso8601String(),
      'premium': instance.premium,
      'status': instance.status,
      'notes': instance.notes,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

InsuranceAlert _$InsuranceAlertFromJson(Map<String, dynamic> json) =>
    InsuranceAlert(
      id: json['id'] as String,
      policyId: json['policyId'] as String,
      assetName: json['assetName'] as String,
      message: json['message'] as String,
      severity: json['severity'] as String,
      expiryDate: DateTime.parse(json['expiryDate'] as String),
      isRead: json['isRead'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$InsuranceAlertToJson(InsuranceAlert instance) =>
    <String, dynamic>{
      'id': instance.id,
      'policyId': instance.policyId,
      'assetName': instance.assetName,
      'message': instance.message,
      'severity': instance.severity,
      'expiryDate': instance.expiryDate.toIso8601String(),
      'isRead': instance.isRead,
      'createdAt': instance.createdAt.toIso8601String(),
    };

InsuranceRenewal _$InsuranceRenewalFromJson(Map<String, dynamic> json) =>
    InsuranceRenewal(
      id: json['id'] as String,
      policyId: json['policyId'] as String,
      assetId: json['assetId'] as String,
      renewalDate: DateTime.parse(json['renewalDate'] as String),
      newPremium: (json['newPremium'] as num).toDouble(),
      status: json['status'] as String,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$InsuranceRenewalToJson(InsuranceRenewal instance) =>
    <String, dynamic>{
      'id': instance.id,
      'policyId': instance.policyId,
      'assetId': instance.assetId,
      'renewalDate': instance.renewalDate.toIso8601String(),
      'newPremium': instance.newPremium,
      'status': instance.status,
      'notes': instance.notes,
      'createdAt': instance.createdAt.toIso8601String(),
    };

TireRecord _$TireRecordFromJson(Map<String, dynamic> json) => TireRecord(
  id: json['id'] as String,
  assetId: json['assetId'] as String,
  assetName: json['assetName'] as String,
  tirePosition: json['tirePosition'] as String,
  tireBrand: json['tireBrand'] as String,
  tireModel: json['tireModel'] as String,
  tireSize: json['tireSize'] as String,
  installationDate: DateTime.parse(json['installationDate'] as String),
  mileageAtInstallation: (json['mileageAtInstallation'] as num).toDouble(),
  currentMileage: (json['currentMileage'] as num?)?.toDouble(),
  status: json['status'] as String,
  notes: json['notes'] as String?,
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$TireRecordToJson(TireRecord instance) =>
    <String, dynamic>{
      'id': instance.id,
      'assetId': instance.assetId,
      'assetName': instance.assetName,
      'tirePosition': instance.tirePosition,
      'tireBrand': instance.tireBrand,
      'tireModel': instance.tireModel,
      'tireSize': instance.tireSize,
      'installationDate': instance.installationDate.toIso8601String(),
      'mileageAtInstallation': instance.mileageAtInstallation,
      'currentMileage': instance.currentMileage,
      'status': instance.status,
      'notes': instance.notes,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

FuelRequestItem _$FuelRequestItemFromJson(Map<String, dynamic> json) =>
    FuelRequestItem(
      id: json['id'] as String,
      assetId: json['assetId'] as String,
      assetName: json['assetName'] as String,
      assetCode: json['assetCode'] as String,
      operatorId: json['operatorId'] as String,
      operatorName: json['operatorName'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      fuelType: json['fuelType'] as String,
      purpose: json['purpose'] as String,
      estimatedCost: (json['estimatedCost'] as num?)?.toDouble(),
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$FuelRequestItemToJson(FuelRequestItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'assetId': instance.assetId,
      'assetName': instance.assetName,
      'assetCode': instance.assetCode,
      'operatorId': instance.operatorId,
      'operatorName': instance.operatorName,
      'quantity': instance.quantity,
      'fuelType': instance.fuelType,
      'purpose': instance.purpose,
      'estimatedCost': instance.estimatedCost,
      'notes': instance.notes,
    };

FuelRequest _$FuelRequestFromJson(Map<String, dynamic> json) => FuelRequest(
  id: json['id'] as String,
  requestNumber: json['requestNumber'] as String,
  requestedBy: json['requestedBy'] as String,
  requestedByName: json['requestedByName'] as String,
  department: json['department'] as String,
  status: json['status'] as String,
  requestDate: DateTime.parse(json['requestDate'] as String),
  approvedDate: json['approvedDate'] == null
      ? null
      : DateTime.parse(json['approvedDate'] as String),
  approvedBy: json['approvedBy'] as String?,
  approvedByName: json['approvedByName'] as String?,
  totalQuantity: (json['totalQuantity'] as num).toDouble(),
  totalCost: (json['totalCost'] as num?)?.toDouble(),
  notes: json['notes'] as String?,
  rejectionReason: json['rejectionReason'] as String?,
  items: (json['items'] as List<dynamic>)
      .map((e) => FuelRequestItem.fromJson(e as Map<String, dynamic>))
      .toList(),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$FuelRequestToJson(FuelRequest instance) =>
    <String, dynamic>{
      'id': instance.id,
      'requestNumber': instance.requestNumber,
      'requestedBy': instance.requestedBy,
      'requestedByName': instance.requestedByName,
      'department': instance.department,
      'status': instance.status,
      'requestDate': instance.requestDate.toIso8601String(),
      'approvedDate': instance.approvedDate?.toIso8601String(),
      'approvedBy': instance.approvedBy,
      'approvedByName': instance.approvedByName,
      'totalQuantity': instance.totalQuantity,
      'totalCost': instance.totalCost,
      'notes': instance.notes,
      'rejectionReason': instance.rejectionReason,
      'items': instance.items,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
