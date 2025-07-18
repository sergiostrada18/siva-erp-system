// Modelos para el módulo de izaje en Flutter

import 'package:json_annotation/json_annotation.dart';

part 'lifting_equipment.g.dart';

@JsonSerializable()
class LiftingEquipment {
  final String id;
  final String name;
  final String equipmentType;
  final String? manufacturer;
  final String? model;
  final String? serialNumber;
  final double maxCapacity;
  final double minRadius;
  final double maxRadius;
  final double maxHeight;
  final Map<String, double>? capacityCurve;
  final String status;
  final String? location;
  final DateTime? lastInspection;
  final DateTime? nextInspection;
  final String? certificationNumber;
  final DateTime? certificationExpiry;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;

  LiftingEquipment({
    required this.id,
    required this.name,
    required this.equipmentType,
    this.manufacturer,
    this.model,
    this.serialNumber,
    required this.maxCapacity,
    required this.minRadius,
    required this.maxRadius,
    required this.maxHeight,
    this.capacityCurve,
    required this.status,
    this.location,
    this.lastInspection,
    this.nextInspection,
    this.certificationNumber,
    this.certificationExpiry,
    required this.createdAt,
    required this.updatedAt,
    required this.isActive,
  });

  // 📋 REF: API_INTEGRATION_GUIDE.md - Frontend Models & ID Mapping
  // ⚠️  CRÍTICO: Mapear _id a id, NO usar códigos de entidad para navegación
  factory LiftingEquipment.fromJson(Map<String, dynamic> json) {
    final equipment = _$LiftingEquipmentFromJson(json);
    return LiftingEquipment(
      id: json['_id'] ?? json['id'] ?? '',
      name: equipment.name,
      equipmentType: equipment.equipmentType,
      manufacturer: equipment.manufacturer,
      model: equipment.model,
      serialNumber: equipment.serialNumber,
      maxCapacity: equipment.maxCapacity,
      minRadius: equipment.minRadius,
      maxRadius: equipment.maxRadius,
      maxHeight: equipment.maxHeight,
      capacityCurve: equipment.capacityCurve,
      status: equipment.status,
      location: equipment.location,
      lastInspection: equipment.lastInspection,
      nextInspection: equipment.nextInspection,
      certificationNumber: equipment.certificationNumber,
      certificationExpiry: equipment.certificationExpiry,
      createdAt: equipment.createdAt,
      updatedAt: equipment.updatedAt,
      isActive: equipment.isActive,
    );
  }

  Map<String, dynamic> toJson() => _$LiftingEquipmentToJson(this);

  String get equipmentTypeDisplay {
    switch (equipmentType) {
      case 'mobile_crane':
        return 'Grúa Móvil';
      case 'tower_crane':
        return 'Grúa Torre';
      case 'overhead_crane':
        return 'Grúa Puente';
      case 'gantry_crane':
        return 'Grúa Pórtico';
      default:
        return equipmentType;
    }
  }

  String get statusDisplay {
    switch (status) {
      case 'available':
        return 'Disponible';
      case 'in_use':
        return 'En Uso';
      case 'maintenance':
        return 'Mantenimiento';
      case 'out_of_service':
        return 'Fuera de Servicio';
      default:
        return status;
    }
  }

  double getCapacityAtRadius(double radius) {
    if (capacityCurve == null || capacityCurve!.isEmpty) {
      // Reducción lineal simple si no hay curva
      double reduction = (radius - minRadius) / (maxRadius - minRadius);
      return maxCapacity * (1 - reduction * 0.5);
    }

    // Buscar en la curva de capacidades
    String radiusKey = radius.toString();
    if (capacityCurve!.containsKey(radiusKey)) {
      return capacityCurve![radiusKey]!;
    }

    // Interpolación lineal
    List<double> radii = capacityCurve!.keys.map((k) => double.parse(k)).toList()
      ..sort();

    if (radius <= radii.first) return capacityCurve![radii.first.toString()]!;
    if (radius >= radii.last) return capacityCurve![radii.last.toString()]!;

    for (int i = 0; i < radii.length - 1; i++) {
      if (radii[i] <= radius && radius <= radii[i + 1]) {
        double r1 = radii[i];
        double r2 = radii[i + 1];
        double c1 = capacityCurve![r1.toString()]!;
        double c2 = capacityCurve![r2.toString()]!;

        double ratio = (radius - r1) / (r2 - r1);
        return c1 + ratio * (c2 - c1);
      }
    }

    return 0.0;
  }
}

@JsonSerializable()
class LiftingAccessory {
  final int id;
  final String name;
  final String accessoryType;
  final String? material;
  final double? diameter;
  final double? length;
  final double workingLoadLimit;
  final double? breakingStrength;
  final double? weight;
  final Map<String, double>? angleFactors;
  final String status;
  final DateTime? lastInspection;
  final DateTime? nextInspection;

  LiftingAccessory({
    required this.id,
    required this.name,
    required this.accessoryType,
    this.material,
    this.diameter,
    this.length,
    required this.workingLoadLimit,
    this.breakingStrength,
    this.weight,
    this.angleFactors,
    required this.status,
    this.lastInspection,
    this.nextInspection,
  });

  factory LiftingAccessory.fromJson(Map<String, dynamic> json) =>
      _$LiftingAccessoryFromJson(json);

  Map<String, dynamic> toJson() => _$LiftingAccessoryToJson(this);
}

@JsonSerializable()
class LoadDimensions {
  final double length;
  final double width;
  final double height;

  LoadDimensions({
    required this.length,
    required this.width,
    required this.height,
  });

  factory LoadDimensions.fromJson(Map<String, dynamic> json) =>
      _$LoadDimensionsFromJson(json);

  Map<String, dynamic> toJson() => _$LoadDimensionsToJson(this);
}

@JsonSerializable()
class CenterOfGravity {
  final double x;
  final double y;
  final double z;

  CenterOfGravity({
    this.x = 0.0,
    this.y = 0.0,
    this.z = 0.0,
  });

  factory CenterOfGravity.fromJson(Map<String, dynamic> json) =>
      _$CenterOfGravityFromJson(json);

  Map<String, dynamic> toJson() => _$CenterOfGravityToJson(this);
}

@JsonSerializable()
class SlingConfiguration {
  final String slingType;
  final double slingDiameter;
  final double slingLength;
  final int numberOfLegs;
  final double slingAngle;
  final double workingLoadLimit;

  SlingConfiguration({
    required this.slingType,
    required this.slingDiameter,
    required this.slingLength,
    required this.numberOfLegs,
    required this.slingAngle,
    required this.workingLoadLimit,
  });

  factory SlingConfiguration.fromJson(Map<String, dynamic> json) =>
      _$SlingConfigurationFromJson(json);

  Map<String, dynamic> toJson() => _$SlingConfigurationToJson(this);

  String get slingTypeDisplay {
    switch (slingType) {
      case 'steel':
        return 'Acero';
      case 'synthetic':
        return 'Sintética';
      case 'chain':
        return 'Cadena';
      default:
        return slingType;
    }
  }
}

@JsonSerializable()
class SlingTensionResult {
  final double tensionPerLeg;
  final double totalTension;
  final double angleFactor;
  final double effectiveCapacity;

  SlingTensionResult({
    required this.tensionPerLeg,
    required this.totalTension,
    required this.angleFactor,
    required this.effectiveCapacity,
  });

  factory SlingTensionResult.fromJson(Map<String, dynamic> json) =>
      _$SlingTensionResultFromJson(json);

  Map<String, dynamic> toJson() => _$SlingTensionResultToJson(this);
}

@JsonSerializable()
class CraneRecommendation {
  final int id;
  final String name;
  final String type;
  final double capacityAtRadius;
  final double requiredCapacity;
  final double safetyMargin;
  final String? location;
  final DateTime? nextInspection;

  CraneRecommendation({
    required this.id,
    required this.name,
    required this.type,
    required this.capacityAtRadius,
    required this.requiredCapacity,
    required this.safetyMargin,
    this.location,
    this.nextInspection,
  });

  factory CraneRecommendation.fromJson(Map<String, dynamic> json) =>
      _$CraneRecommendationFromJson(json);

  Map<String, dynamic> toJson() => _$CraneRecommendationToJson(this);

  String get typeDisplay {
    switch (type) {
      case 'mobile_crane':
        return 'Grúa Móvil';
      case 'tower_crane':
        return 'Grúa Torre';
      case 'overhead_crane':
        return 'Grúa Puente';
      case 'gantry_crane':
        return 'Grúa Pórtico';
      default:
        return type;
    }
  }
}

@JsonSerializable()
class LiftingCalculation {
  final int? id;
  final String name;
  final String? description;
  final double loadWeight;
  final LoadDimensions loadDimensions;
  final CenterOfGravity centerOfGravity;
  final double liftHeight;
  final double liftRadius;
  final SlingConfiguration slingConfiguration;
  final String safetyLevel;
  final double? totalWeight;
  final double? slingTension;
  final double? safetyFactor;
  final double? recommendedCapacity;
  final List<int>? suitableCranes;
  final int? selectedCraneId;
  final bool? isSafe;
  final List<String>? safetyWarnings;
  final DateTime? calculatedAt;

  LiftingCalculation({
    this.id,
    required this.name,
    this.description,
    required this.loadWeight,
    required this.loadDimensions,
    required this.centerOfGravity,
    required this.liftHeight,
    required this.liftRadius,
    required this.slingConfiguration,
    this.safetyLevel = 'general',
    this.totalWeight,
    this.slingTension,
    this.safetyFactor,
    this.recommendedCapacity,
    this.suitableCranes,
    this.selectedCraneId,
    this.isSafe,
    this.safetyWarnings,
    this.calculatedAt,
  });

  factory LiftingCalculation.fromJson(Map<String, dynamic> json) =>
      _$LiftingCalculationFromJson(json);

  Map<String, dynamic> toJson() => _$LiftingCalculationToJson(this);

  String get safetyLevelDisplay {
    switch (safetyLevel) {
      case 'general':
        return 'General';
      case 'critical':
        return 'Crítico';
      case 'personnel':
        return 'Personal';
      default:
        return safetyLevel;
    }
  }
}

@JsonSerializable()
class LiftingCalculationResult {
  final double totalWeight;
  final double accessoryWeight;
  final SlingTensionResult slingTensions;
  final double safetyFactor;
  final double requiredCapacity;
  final double overturningMoment;
  final bool isSafe;
  final List<String> warnings;
  final List<CraneRecommendation> suitableCranes;

  LiftingCalculationResult({
    required this.totalWeight,
    required this.accessoryWeight,
    required this.slingTensions,
    required this.safetyFactor,
    required this.requiredCapacity,
    required this.overturningMoment,
    required this.isSafe,
    required this.warnings,
    required this.suitableCranes,
  });

  factory LiftingCalculationResult.fromJson(Map<String, dynamic> json) =>
      _$LiftingCalculationResultFromJson(json);

  Map<String, dynamic> toJson() => _$LiftingCalculationResultToJson(this);
}

@JsonSerializable()
class WeatherConditions {
  final double? temperature;
  final double? windSpeed;
  final String? windDirection;
  final String? visibility;
  final String? precipitation;

  WeatherConditions({
    this.temperature,
    this.windSpeed,
    this.windDirection,
    this.visibility,
    this.precipitation,
  });

  factory WeatherConditions.fromJson(Map<String, dynamic> json) =>
      _$WeatherConditionsFromJson(json);

  Map<String, dynamic> toJson() => _$WeatherConditionsToJson(this);
}

@JsonSerializable()
class LiftingPlan {
  final int? id;
  final String? planNumber;
  final String title;
  final String? description;
  final int calculationId;
  final int equipmentId;
  final String? projectReference;
  final DateTime? liftDate;
  final WeatherConditions? weatherConditions;
  final String? groundConditions;
  final String? craneOperator;
  final String? signalPerson;
  final String? liftSupervisor;
  final String approvalStatus;
  final String status;
  final DateTime? executionDate;
  final DateTime? createdAt;

  LiftingPlan({
    this.id,
    this.planNumber,
    required this.title,
    this.description,
    required this.calculationId,
    required this.equipmentId,
    this.projectReference,
    this.liftDate,
    this.weatherConditions,
    this.groundConditions,
    this.craneOperator,
    this.signalPerson,
    this.liftSupervisor,
    this.approvalStatus = 'pending',
    this.status = 'draft',
    this.executionDate,
    this.createdAt,
  });

  factory LiftingPlan.fromJson(Map<String, dynamic> json) =>
      _$LiftingPlanFromJson(json);

  Map<String, dynamic> toJson() => _$LiftingPlanToJson(this);

  String get statusDisplay {
    switch (status) {
      case 'draft':
        return 'Borrador';
      case 'approved':
        return 'Aprobado';
      case 'executed':
        return 'Ejecutado';
      case 'cancelled':
        return 'Cancelado';
      default:
        return status;
    }
  }

  String get approvalStatusDisplay {
    switch (approvalStatus) {
      case 'pending':
        return 'Pendiente';
      case 'approved':
        return 'Aprobado';
      case 'rejected':
        return 'Rechazado';
      default:
        return approvalStatus;
    }
  }

  LiftingPlan copyWith({
    int? id,
    String? planNumber,
    String? title,
    String? description,
    int? calculationId,
    int? equipmentId,
    String? projectReference,
    DateTime? liftDate,
    WeatherConditions? weatherConditions,
    String? groundConditions,
    String? craneOperator,
    String? signalPerson,
    String? liftSupervisor,
    String? approvalStatus,
    String? status,
    DateTime? executionDate,
    DateTime? createdAt,
  }) {
    return LiftingPlan(
      id: id ?? this.id,
      planNumber: planNumber ?? this.planNumber,
      title: title ?? this.title,
      description: description ?? this.description,
      calculationId: calculationId ?? this.calculationId,
      equipmentId: equipmentId ?? this.equipmentId,
      projectReference: projectReference ?? this.projectReference,
      liftDate: liftDate ?? this.liftDate,
      weatherConditions: weatherConditions ?? this.weatherConditions,
      groundConditions: groundConditions ?? this.groundConditions,
      craneOperator: craneOperator ?? this.craneOperator,
      signalPerson: signalPerson ?? this.signalPerson,
      liftSupervisor: liftSupervisor ?? this.liftSupervisor,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      status: status ?? this.status,
      executionDate: executionDate ?? this.executionDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
