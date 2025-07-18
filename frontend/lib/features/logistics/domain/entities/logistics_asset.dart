// LogisticsAsset entity following Clean Architecture and SOLID principles
// Single Responsibility: Represents a logistics asset with its properties and business rules

import 'package:equatable/equatable.dart';
import 'logistics_enums.dart';

class LogisticsAsset extends Equatable {
  final String id;
  final String assetCode;
  final String name;
  final LogisticsAssetType type;
  final String? brand;
  final String? model;
  final String? serialNumber;
  final int? year;
  final LogisticsAssetStatus status;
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

  // Vehicle-specific fields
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

  const LogisticsAsset({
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

  // Business logic methods (Single Responsibility)
  bool get isVehicle => type == LogisticsAssetType.vehicle;
  bool get needsMaintenance => status == LogisticsAssetStatus.maintenance;
  bool get isAvailable => status == LogisticsAssetStatus.available;
  bool get isInUse => status == LogisticsAssetStatus.inUse;
  bool get isOutOfService => status == LogisticsAssetStatus.outOfService;
  
  bool get hasInsuranceExpired {
    if (insuranceExpiry == null) return false;
    return DateTime.now().isAfter(insuranceExpiry!);
  }
  
  bool get hasRegistrationExpired {
    if (registrationExpiry == null) return false;
    return DateTime.now().isAfter(registrationExpiry!);
  }
  
  double get depreciatedValue {
    if (currentValue != null) return currentValue!;
    
    // Simple depreciation calculation
    final yearsOld = DateTime.now().year - (year ?? DateTime.now().year);
    final depreciationRate = 0.1; // 10% per year
    return purchasePrice * (1 - (depreciationRate * yearsOld)).clamp(0.0, 1.0);
  }

  @override
  List<Object?> get props => [
        id,
        assetCode,
        name,
        type,
        brand,
        model,
        serialNumber,
        year,
        status,
        location,
        assignedTo,
        purchaseDate,
        purchasePrice,
        currentValue,
        supplier,
        description,
        specifications,
        documents,
        createdAt,
        updatedAt,
        isActive,
        licensePlate,
        vinNumber,
        engineNumber,
        mileage,
        fuelType,
        fuelCapacity,
        insuranceExpiry,
        insurancePolicy,
        registrationExpiry,
        registrationNumber,
      ];
}
