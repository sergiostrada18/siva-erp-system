// 🏛️ IT Management Module - IT Asset Domain Entity
// Entidad principal para activos de TI con funcionalidades completas

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Tipos de activos IT
enum ITAssetType {
  computer,
  laptop,
  server,
  printer,
  camera,
  network,
  mobile,
  tablet,
  monitor,
  ups,
  other
}

/// Estados del activo
enum AssetStatus {
  active,
  inactive,
  maintenance,
  damaged,
  retired,
  assigned,
  available
}

/// Prioridad de mantenimiento
enum MaintenancePriority {
  low,
  medium,
  high,
  critical
}

/// Entidad principal del activo IT
class ITAsset extends Equatable {
  final String id;
  final String name;
  final String model;
  final String brand;
  final String serialNumber;
  final ITAssetType type;
  final AssetStatus status;
  final String? description;
  final String? location;
  final String? assignedToEmployeeId;
  final String? assignedToEmployeeName;
  final Map<String, dynamic> specifications;
  final List<String> imageUrls;
  final double? purchasePrice;
  final DateTime? purchaseDate;
  final DateTime? warrantyExpiration;
  final String? supplier;
  final String? invoiceNumber;
  final bool isProtectedByUPS;
  final bool isProtectedByRegulator;
  final String? networkTopologyPosition;
  final String? ipAddress;
  final String? macAddress;
  final Map<String, dynamic> cameraSettings;
  final String? cameraPreviewUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String createdBy;
  final String? lastModifiedBy;

  const ITAsset({
    required this.id,
    required this.name,
    required this.model,
    required this.brand,
    required this.serialNumber,
    required this.type,
    required this.status,
    this.description,
    this.location,
    this.assignedToEmployeeId,
    this.assignedToEmployeeName,
    this.specifications = const {},
    this.imageUrls = const [],
    this.purchasePrice,
    this.purchaseDate,
    this.warrantyExpiration,
    this.supplier,
    this.invoiceNumber,
    this.isProtectedByUPS = false,
    this.isProtectedByRegulator = false,
    this.networkTopologyPosition,
    this.ipAddress,
    this.macAddress,
    this.cameraSettings = const {},
    this.cameraPreviewUrl,
    required this.createdAt,
    required this.updatedAt,
    required this.createdBy,
    this.lastModifiedBy,
  });

  /// Factory para crear un activo de cámara
  factory ITAsset.camera({
    required String id,
    required String name,
    required String model,
    required String brand,
    required String serialNumber,
    required String location,
    String? previewUrl,
    Map<String, dynamic> cameraSettings = const {},
    required DateTime createdAt,
    required String createdBy,
  }) {
    return ITAsset(
      id: id,
      name: name,
      model: model,
      brand: brand,
      serialNumber: serialNumber,
      type: ITAssetType.camera,
      status: AssetStatus.active,
      location: location,
      cameraPreviewUrl: previewUrl,
      cameraSettings: cameraSettings,
      createdAt: createdAt,
      updatedAt: createdAt,
      createdBy: createdBy,
    );
  }

  /// Factory para crear una estación de trabajo
  factory ITAsset.workstation({
    required String id,
    required String name,
    required String model,
    required String brand,
    required String serialNumber,
    required String location,
    String? assignedToEmployeeId,
    String? assignedToEmployeeName,
    bool isProtectedByUPS = false,
    bool isProtectedByRegulator = false,
    Map<String, dynamic> specifications = const {},
    required DateTime createdAt,
    required String createdBy,
  }) {
    return ITAsset(
      id: id,
      name: name,
      model: model,
      brand: brand,
      serialNumber: serialNumber,
      type: ITAssetType.computer,
      status: assignedToEmployeeId != null ? AssetStatus.assigned : AssetStatus.available,
      location: location,
      assignedToEmployeeId: assignedToEmployeeId,
      assignedToEmployeeName: assignedToEmployeeName,
      isProtectedByUPS: isProtectedByUPS,
      isProtectedByRegulator: isProtectedByRegulator,
      specifications: specifications,
      createdAt: createdAt,
      updatedAt: createdAt,
      createdBy: createdBy,
    );
  }

  /// Copia del activo con campos modificados
  ITAsset copyWith({
    String? id,
    String? name,
    String? model,
    String? brand,
    String? serialNumber,
    ITAssetType? type,
    AssetStatus? status,
    String? description,
    String? location,
    String? assignedToEmployeeId,
    String? assignedToEmployeeName,
    Map<String, dynamic>? specifications,
    List<String>? imageUrls,
    double? purchasePrice,
    DateTime? purchaseDate,
    DateTime? warrantyExpiration,
    String? supplier,
    String? invoiceNumber,
    bool? isProtectedByUPS,
    bool? isProtectedByRegulator,
    String? networkTopologyPosition,
    String? ipAddress,
    String? macAddress,
    Map<String, dynamic>? cameraSettings,
    String? cameraPreviewUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? lastModifiedBy,
  }) {
    return ITAsset(
      id: id ?? this.id,
      name: name ?? this.name,
      model: model ?? this.model,
      brand: brand ?? this.brand,
      serialNumber: serialNumber ?? this.serialNumber,
      type: type ?? this.type,
      status: status ?? this.status,
      description: description ?? this.description,
      location: location ?? this.location,
      assignedToEmployeeId: assignedToEmployeeId ?? this.assignedToEmployeeId,
      assignedToEmployeeName: assignedToEmployeeName ?? this.assignedToEmployeeName,
      specifications: specifications ?? this.specifications,
      imageUrls: imageUrls ?? this.imageUrls,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      warrantyExpiration: warrantyExpiration ?? this.warrantyExpiration,
      supplier: supplier ?? this.supplier,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      isProtectedByUPS: isProtectedByUPS ?? this.isProtectedByUPS,
      isProtectedByRegulator: isProtectedByRegulator ?? this.isProtectedByRegulator,
      networkTopologyPosition: networkTopologyPosition ?? this.networkTopologyPosition,
      ipAddress: ipAddress ?? this.ipAddress,
      macAddress: macAddress ?? this.macAddress,
      cameraSettings: cameraSettings ?? this.cameraSettings,
      cameraPreviewUrl: cameraPreviewUrl ?? this.cameraPreviewUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
      lastModifiedBy: lastModifiedBy ?? this.lastModifiedBy,
    );
  }

  /// Verificar si el activo necesita mantenimiento
  bool needsMaintenance() {
    if (status == AssetStatus.damaged || status == AssetStatus.maintenance) {
      return true;
    }
    
    // Verificar garantía próxima a vencer (30 días)
    if (warrantyExpiration != null) {
      final daysToExpiration = warrantyExpiration!.difference(DateTime.now()).inDays;
      if (daysToExpiration <= 30 && daysToExpiration > 0) {
        return true;
      }
    }
    
    return false;
  }

  /// Verificar si está asignado a un empleado
  bool get isAssigned => assignedToEmployeeId != null && assignedToEmployeeId!.isNotEmpty;

  /// Verificar si es una cámara
  bool get isCamera => type == ITAssetType.camera;

  /// Verificar si tiene protección eléctrica
  bool get hasElectricalProtection => isProtectedByUPS || isProtectedByRegulator;

  /// Verificar si el activo puede ser asignado
  bool get isAssignable => 
      status == AssetStatus.available && !isAssigned;

  /// Verificar si está bajo garantía
  bool get isUnderWarranty {
    if (warrantyExpiration == null) return false;
    return warrantyExpiration!.isAfter(DateTime.now());
  }

  /// Días restantes de garantía
  int? get warrantyDaysRemaining {
    if (warrantyExpiration == null) return null;
    final now = DateTime.now();
    if (warrantyExpiration!.isBefore(now)) return 0;
    return warrantyExpiration!.difference(now).inDays;
  }

  /// Verificar si tiene configuración de red
  bool get hasNetworkConfiguration =>
      ipAddress != null || macAddress != null || networkTopologyPosition != null;

  /// Verificar si tiene configuración de cámara
  bool get hasCameraConfiguration =>
      cameraSettings.isNotEmpty || cameraPreviewUrl != null;

  /// Verificar si tiene especificaciones
  bool get hasSpecifications => specifications.isNotEmpty;

  /// Verificar si tiene imágenes
  bool get hasImages => imageUrls.isNotEmpty;

  /// Verificar si puede transicionar a un estado específico
  bool canTransitionTo(AssetStatus newStatus) {
    // Reglas de transición de estados
    switch (status) {
      case AssetStatus.active:
        return [
          AssetStatus.inactive,
          AssetStatus.maintenance,
          AssetStatus.assigned,
          AssetStatus.damaged,
          AssetStatus.retired,
        ].contains(newStatus);
      
      case AssetStatus.inactive:
        return [
          AssetStatus.active,
          AssetStatus.maintenance,
          AssetStatus.retired,
        ].contains(newStatus);
      
      case AssetStatus.maintenance:
        return [
          AssetStatus.active,
          AssetStatus.inactive,
          AssetStatus.damaged,
          AssetStatus.retired,
        ].contains(newStatus);
      
      case AssetStatus.assigned:
        return [
          AssetStatus.active,
          AssetStatus.available,
          AssetStatus.maintenance,
          AssetStatus.damaged,
        ].contains(newStatus);
      
      case AssetStatus.available:
        return [
          AssetStatus.assigned,
          AssetStatus.active,
          AssetStatus.maintenance,
          AssetStatus.inactive,
        ].contains(newStatus);
      
      case AssetStatus.damaged:
        return [
          AssetStatus.maintenance,
          AssetStatus.retired,
          AssetStatus.active,
        ].contains(newStatus);
      
      case AssetStatus.retired:
        // Un activo retirado normalmente no debería volver a otros estados
        return false;
    }
  }

  @override
  List<Object?> get props => [
        id,
        name,
        model,
        brand,
        serialNumber,
        type,
        status,
        description,
        location,
        assignedToEmployeeId,
        assignedToEmployeeName,
        specifications,
        imageUrls,
        purchasePrice,
        purchaseDate,
        warrantyExpiration,
        supplier,
        invoiceNumber,
        isProtectedByUPS,
        isProtectedByRegulator,
        networkTopologyPosition,
        ipAddress,
        macAddress,
        cameraSettings,
        cameraPreviewUrl,
        createdAt,
        updatedAt,
        createdBy,
        lastModifiedBy,
      ];

  @override
  @override
  String toString() {
    return 'ITAsset(id: $id, name: $name, brand: $brand, model: $model, serialNumber: $serialNumber, type: $type, status: $status, location: $location)';
  }
}

/// Extensiones para ITAssetType
extension ITAssetTypeExtension on ITAssetType {
  String get displayName {
    switch (this) {
      case ITAssetType.computer:
        return 'Computadora';
      case ITAssetType.laptop:
        return 'Laptop';
      case ITAssetType.server:
        return 'Servidor';
      case ITAssetType.printer:
        return 'Impresora';
      case ITAssetType.camera:
        return 'Cámara';
      case ITAssetType.network:
        return 'Equipo de Red';
      case ITAssetType.mobile:
        return 'Móvil';
      case ITAssetType.tablet:
        return 'Tablet';
      case ITAssetType.monitor:
        return 'Monitor';
      case ITAssetType.ups:
        return 'UPS';
      case ITAssetType.other:
        return 'Otro';
    }
  }

  String get icon {
    switch (this) {
      case ITAssetType.computer:
        return '🖥️';
      case ITAssetType.laptop:
        return '💻';
      case ITAssetType.server:
        return '🖲️';
      case ITAssetType.printer:
        return '🖨️';
      case ITAssetType.camera:
        return '📹';
      case ITAssetType.network:
        return '🌐';
      case ITAssetType.mobile:
        return '📱';
      case ITAssetType.tablet:
        return '📱';
      case ITAssetType.monitor:
        return '🖥️';
      case ITAssetType.ups:
        return '🔋';
      case ITAssetType.other:
        return '📦';
    }
  }
}

/// Extensiones para AssetStatus
extension AssetStatusExtension on AssetStatus {
  String get displayName {
    switch (this) {
      case AssetStatus.active:
        return 'Activo';
      case AssetStatus.inactive:
        return 'Inactivo';
      case AssetStatus.maintenance:
        return 'Mantenimiento';
      case AssetStatus.damaged:
        return 'Dañado';
      case AssetStatus.retired:
        return 'Retirado';
      case AssetStatus.assigned:
        return 'Asignado';
      case AssetStatus.available:
        return 'Disponible';
    }
  }

  Color get color {
    switch (this) {
      case AssetStatus.active:
        return Colors.green;
      case AssetStatus.inactive:
        return Colors.grey;
      case AssetStatus.maintenance:
        return Colors.orange;
      case AssetStatus.damaged:
        return Colors.red;
      case AssetStatus.retired:
        return Colors.black54;
      case AssetStatus.assigned:
        return Colors.blue;
      case AssetStatus.available:
        return Colors.teal;
    }
  }

  String get icon {
    switch (this) {
      case AssetStatus.active:
        return '✅';
      case AssetStatus.inactive:
        return '⏸️';
      case AssetStatus.maintenance:
        return '🔧';
      case AssetStatus.damaged:
        return '⚠️';
      case AssetStatus.retired:
        return '🗑️';
      case AssetStatus.assigned:
        return '👤';
      case AssetStatus.available:
        return '📦';
    }
  }
}
