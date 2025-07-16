// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lifting_equipment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LiftingEquipment _$LiftingEquipmentFromJson(Map<String, dynamic> json) =>
    LiftingEquipment(
      id: json['id'] as String,
      name: json['name'] as String,
      equipmentType: json['equipmentType'] as String,
      manufacturer: json['manufacturer'] as String?,
      model: json['model'] as String?,
      serialNumber: json['serialNumber'] as String?,
      maxCapacity: (json['maxCapacity'] as num).toDouble(),
      minRadius: (json['minRadius'] as num).toDouble(),
      maxRadius: (json['maxRadius'] as num).toDouble(),
      maxHeight: (json['maxHeight'] as num).toDouble(),
      capacityCurve: (json['capacityCurve'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toDouble()),
      ),
      status: json['status'] as String,
      location: json['location'] as String?,
      lastInspection: json['lastInspection'] == null
          ? null
          : DateTime.parse(json['lastInspection'] as String),
      nextInspection: json['nextInspection'] == null
          ? null
          : DateTime.parse(json['nextInspection'] as String),
      certificationNumber: json['certificationNumber'] as String?,
      certificationExpiry: json['certificationExpiry'] == null
          ? null
          : DateTime.parse(json['certificationExpiry'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      isActive: json['isActive'] as bool,
    );

Map<String, dynamic> _$LiftingEquipmentToJson(LiftingEquipment instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'equipmentType': instance.equipmentType,
      'manufacturer': instance.manufacturer,
      'model': instance.model,
      'serialNumber': instance.serialNumber,
      'maxCapacity': instance.maxCapacity,
      'minRadius': instance.minRadius,
      'maxRadius': instance.maxRadius,
      'maxHeight': instance.maxHeight,
      'capacityCurve': instance.capacityCurve,
      'status': instance.status,
      'location': instance.location,
      'lastInspection': instance.lastInspection?.toIso8601String(),
      'nextInspection': instance.nextInspection?.toIso8601String(),
      'certificationNumber': instance.certificationNumber,
      'certificationExpiry': instance.certificationExpiry?.toIso8601String(),
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'isActive': instance.isActive,
    };

LiftingAccessory _$LiftingAccessoryFromJson(Map<String, dynamic> json) =>
    LiftingAccessory(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      accessoryType: json['accessoryType'] as String,
      material: json['material'] as String?,
      diameter: (json['diameter'] as num?)?.toDouble(),
      length: (json['length'] as num?)?.toDouble(),
      workingLoadLimit: (json['workingLoadLimit'] as num).toDouble(),
      breakingStrength: (json['breakingStrength'] as num?)?.toDouble(),
      weight: (json['weight'] as num?)?.toDouble(),
      angleFactors: (json['angleFactors'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toDouble()),
      ),
      status: json['status'] as String,
      lastInspection: json['lastInspection'] == null
          ? null
          : DateTime.parse(json['lastInspection'] as String),
      nextInspection: json['nextInspection'] == null
          ? null
          : DateTime.parse(json['nextInspection'] as String),
    );

Map<String, dynamic> _$LiftingAccessoryToJson(LiftingAccessory instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'accessoryType': instance.accessoryType,
      'material': instance.material,
      'diameter': instance.diameter,
      'length': instance.length,
      'workingLoadLimit': instance.workingLoadLimit,
      'breakingStrength': instance.breakingStrength,
      'weight': instance.weight,
      'angleFactors': instance.angleFactors,
      'status': instance.status,
      'lastInspection': instance.lastInspection?.toIso8601String(),
      'nextInspection': instance.nextInspection?.toIso8601String(),
    };

LoadDimensions _$LoadDimensionsFromJson(Map<String, dynamic> json) =>
    LoadDimensions(
      length: (json['length'] as num).toDouble(),
      width: (json['width'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
    );

Map<String, dynamic> _$LoadDimensionsToJson(LoadDimensions instance) =>
    <String, dynamic>{
      'length': instance.length,
      'width': instance.width,
      'height': instance.height,
    };

CenterOfGravity _$CenterOfGravityFromJson(Map<String, dynamic> json) =>
    CenterOfGravity(
      x: (json['x'] as num?)?.toDouble() ?? 0.0,
      y: (json['y'] as num?)?.toDouble() ?? 0.0,
      z: (json['z'] as num?)?.toDouble() ?? 0.0,
    );

Map<String, dynamic> _$CenterOfGravityToJson(CenterOfGravity instance) =>
    <String, dynamic>{'x': instance.x, 'y': instance.y, 'z': instance.z};

SlingConfiguration _$SlingConfigurationFromJson(Map<String, dynamic> json) =>
    SlingConfiguration(
      slingType: json['slingType'] as String,
      slingDiameter: (json['slingDiameter'] as num).toDouble(),
      slingLength: (json['slingLength'] as num).toDouble(),
      numberOfLegs: (json['numberOfLegs'] as num).toInt(),
      slingAngle: (json['slingAngle'] as num).toDouble(),
      workingLoadLimit: (json['workingLoadLimit'] as num).toDouble(),
    );

Map<String, dynamic> _$SlingConfigurationToJson(SlingConfiguration instance) =>
    <String, dynamic>{
      'slingType': instance.slingType,
      'slingDiameter': instance.slingDiameter,
      'slingLength': instance.slingLength,
      'numberOfLegs': instance.numberOfLegs,
      'slingAngle': instance.slingAngle,
      'workingLoadLimit': instance.workingLoadLimit,
    };

SlingTensionResult _$SlingTensionResultFromJson(Map<String, dynamic> json) =>
    SlingTensionResult(
      tensionPerLeg: (json['tensionPerLeg'] as num).toDouble(),
      totalTension: (json['totalTension'] as num).toDouble(),
      angleFactor: (json['angleFactor'] as num).toDouble(),
      effectiveCapacity: (json['effectiveCapacity'] as num).toDouble(),
    );

Map<String, dynamic> _$SlingTensionResultToJson(SlingTensionResult instance) =>
    <String, dynamic>{
      'tensionPerLeg': instance.tensionPerLeg,
      'totalTension': instance.totalTension,
      'angleFactor': instance.angleFactor,
      'effectiveCapacity': instance.effectiveCapacity,
    };

CraneRecommendation _$CraneRecommendationFromJson(Map<String, dynamic> json) =>
    CraneRecommendation(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      type: json['type'] as String,
      capacityAtRadius: (json['capacityAtRadius'] as num).toDouble(),
      requiredCapacity: (json['requiredCapacity'] as num).toDouble(),
      safetyMargin: (json['safetyMargin'] as num).toDouble(),
      location: json['location'] as String?,
      nextInspection: json['nextInspection'] == null
          ? null
          : DateTime.parse(json['nextInspection'] as String),
    );

Map<String, dynamic> _$CraneRecommendationToJson(
  CraneRecommendation instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'type': instance.type,
  'capacityAtRadius': instance.capacityAtRadius,
  'requiredCapacity': instance.requiredCapacity,
  'safetyMargin': instance.safetyMargin,
  'location': instance.location,
  'nextInspection': instance.nextInspection?.toIso8601String(),
};

LiftingCalculation _$LiftingCalculationFromJson(Map<String, dynamic> json) =>
    LiftingCalculation(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String,
      description: json['description'] as String?,
      loadWeight: (json['loadWeight'] as num).toDouble(),
      loadDimensions: LoadDimensions.fromJson(
        json['loadDimensions'] as Map<String, dynamic>,
      ),
      centerOfGravity: CenterOfGravity.fromJson(
        json['centerOfGravity'] as Map<String, dynamic>,
      ),
      liftHeight: (json['liftHeight'] as num).toDouble(),
      liftRadius: (json['liftRadius'] as num).toDouble(),
      slingConfiguration: SlingConfiguration.fromJson(
        json['slingConfiguration'] as Map<String, dynamic>,
      ),
      safetyLevel: json['safetyLevel'] as String? ?? 'general',
      totalWeight: (json['totalWeight'] as num?)?.toDouble(),
      slingTension: (json['slingTension'] as num?)?.toDouble(),
      safetyFactor: (json['safetyFactor'] as num?)?.toDouble(),
      recommendedCapacity: (json['recommendedCapacity'] as num?)?.toDouble(),
      suitableCranes: (json['suitableCranes'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList(),
      selectedCraneId: (json['selectedCraneId'] as num?)?.toInt(),
      isSafe: json['isSafe'] as bool?,
      safetyWarnings: (json['safetyWarnings'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      calculatedAt: json['calculatedAt'] == null
          ? null
          : DateTime.parse(json['calculatedAt'] as String),
    );

Map<String, dynamic> _$LiftingCalculationToJson(LiftingCalculation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'loadWeight': instance.loadWeight,
      'loadDimensions': instance.loadDimensions,
      'centerOfGravity': instance.centerOfGravity,
      'liftHeight': instance.liftHeight,
      'liftRadius': instance.liftRadius,
      'slingConfiguration': instance.slingConfiguration,
      'safetyLevel': instance.safetyLevel,
      'totalWeight': instance.totalWeight,
      'slingTension': instance.slingTension,
      'safetyFactor': instance.safetyFactor,
      'recommendedCapacity': instance.recommendedCapacity,
      'suitableCranes': instance.suitableCranes,
      'selectedCraneId': instance.selectedCraneId,
      'isSafe': instance.isSafe,
      'safetyWarnings': instance.safetyWarnings,
      'calculatedAt': instance.calculatedAt?.toIso8601String(),
    };

LiftingCalculationResult _$LiftingCalculationResultFromJson(
  Map<String, dynamic> json,
) => LiftingCalculationResult(
  totalWeight: (json['totalWeight'] as num).toDouble(),
  accessoryWeight: (json['accessoryWeight'] as num).toDouble(),
  slingTensions: SlingTensionResult.fromJson(
    json['slingTensions'] as Map<String, dynamic>,
  ),
  safetyFactor: (json['safetyFactor'] as num).toDouble(),
  requiredCapacity: (json['requiredCapacity'] as num).toDouble(),
  overturningMoment: (json['overturningMoment'] as num).toDouble(),
  isSafe: json['isSafe'] as bool,
  warnings: (json['warnings'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  suitableCranes: (json['suitableCranes'] as List<dynamic>)
      .map((e) => CraneRecommendation.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$LiftingCalculationResultToJson(
  LiftingCalculationResult instance,
) => <String, dynamic>{
  'totalWeight': instance.totalWeight,
  'accessoryWeight': instance.accessoryWeight,
  'slingTensions': instance.slingTensions,
  'safetyFactor': instance.safetyFactor,
  'requiredCapacity': instance.requiredCapacity,
  'overturningMoment': instance.overturningMoment,
  'isSafe': instance.isSafe,
  'warnings': instance.warnings,
  'suitableCranes': instance.suitableCranes,
};

WeatherConditions _$WeatherConditionsFromJson(Map<String, dynamic> json) =>
    WeatherConditions(
      temperature: (json['temperature'] as num?)?.toDouble(),
      windSpeed: (json['windSpeed'] as num?)?.toDouble(),
      windDirection: json['windDirection'] as String?,
      visibility: json['visibility'] as String?,
      precipitation: json['precipitation'] as String?,
    );

Map<String, dynamic> _$WeatherConditionsToJson(WeatherConditions instance) =>
    <String, dynamic>{
      'temperature': instance.temperature,
      'windSpeed': instance.windSpeed,
      'windDirection': instance.windDirection,
      'visibility': instance.visibility,
      'precipitation': instance.precipitation,
    };

LiftingPlan _$LiftingPlanFromJson(Map<String, dynamic> json) => LiftingPlan(
  id: (json['id'] as num?)?.toInt(),
  planNumber: json['planNumber'] as String?,
  title: json['title'] as String,
  description: json['description'] as String?,
  calculationId: (json['calculationId'] as num).toInt(),
  equipmentId: (json['equipmentId'] as num).toInt(),
  projectReference: json['projectReference'] as String?,
  liftDate: json['liftDate'] == null
      ? null
      : DateTime.parse(json['liftDate'] as String),
  weatherConditions: json['weatherConditions'] == null
      ? null
      : WeatherConditions.fromJson(
          json['weatherConditions'] as Map<String, dynamic>,
        ),
  groundConditions: json['groundConditions'] as String?,
  craneOperator: json['craneOperator'] as String?,
  signalPerson: json['signalPerson'] as String?,
  liftSupervisor: json['liftSupervisor'] as String?,
  approvalStatus: json['approvalStatus'] as String? ?? 'pending',
  status: json['status'] as String? ?? 'draft',
  executionDate: json['executionDate'] == null
      ? null
      : DateTime.parse(json['executionDate'] as String),
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$LiftingPlanToJson(LiftingPlan instance) =>
    <String, dynamic>{
      'id': instance.id,
      'planNumber': instance.planNumber,
      'title': instance.title,
      'description': instance.description,
      'calculationId': instance.calculationId,
      'equipmentId': instance.equipmentId,
      'projectReference': instance.projectReference,
      'liftDate': instance.liftDate?.toIso8601String(),
      'weatherConditions': instance.weatherConditions,
      'groundConditions': instance.groundConditions,
      'craneOperator': instance.craneOperator,
      'signalPerson': instance.signalPerson,
      'liftSupervisor': instance.liftSupervisor,
      'approvalStatus': instance.approvalStatus,
      'status': instance.status,
      'executionDate': instance.executionDate?.toIso8601String(),
      'createdAt': instance.createdAt?.toIso8601String(),
    };
