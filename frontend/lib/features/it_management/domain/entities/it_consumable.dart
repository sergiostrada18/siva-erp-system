// 📦 IT Management Module - IT Consumable Domain Entity
// Entidad para consumibles de TI como tóners, cartuchos, etc.

import 'package:equatable/equatable.dart';

/// Tipos de consumibles
enum ConsumableType {
  toner,
  inkCartridge,
  paper,
  battery,
  thermalPaste,
  cleaningSupplies,
  cables,
  screws,
  memoryCard,
  usbDrive,
  dvd,
  cd,
  labels,
  other
}

/// Estados del consumible
enum ConsumableStatus {
  inStock,
  lowStock,
  outOfStock,
  expired,
  reserved,
  used,
  damaged
}

/// Unidades de medida
enum MeasurementUnit {
  piece,
  box,
  pack,
  liter,
  kilogram,
  meter,
  set,
  roll
}

/// Entidad principal del consumible IT
class ITConsumable extends Equatable {
  final String id;
  final String name;
  final String sku;
  final String? barcode;
  final ConsumableType type;
  final ConsumableStatus status;
  final String brand;
  final String model;
  final String description;
  final MeasurementUnit unit;
  final int currentStock;
  final int minimumStock;
  final int maximumStock;
  final int reservedStock;
  final double unitCost;
  final String? supplier;
  final String? supplierPartNumber;
  final List<String> compatibleAssetIds;
  final List<String> compatibleAssetTypes;
  final String? storageLocation;
  final DateTime? expirationDate;
  final List<ConsumableMovement> movements;
  final List<String> imageUrls;
  final Map<String, dynamic> specifications;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String createdBy;
  final String? lastModifiedBy;

  const ITConsumable({
    required this.id,
    required this.name,
    required this.sku,
    this.barcode,
    required this.type,
    required this.status,
    required this.brand,
    required this.model,
    required this.description,
    required this.unit,
    required this.currentStock,
    required this.minimumStock,
    required this.maximumStock,
    this.reservedStock = 0,
    required this.unitCost,
    this.supplier,
    this.supplierPartNumber,
    this.compatibleAssetIds = const [],
    this.compatibleAssetTypes = const [],
    this.storageLocation,
    this.expirationDate,
    this.movements = const [],
    this.imageUrls = const [],
    this.specifications = const {},
    required this.createdAt,
    required this.updatedAt,
    required this.createdBy,
    this.lastModifiedBy,
  });

  /// Factory para crear un tóner
  factory ITConsumable.toner({
    required String id,
    required String name,
    required String sku,
    required String brand,
    required String model,
    required List<String> compatiblePrinters,
    required int currentStock,
    required int minimumStock,
    required double unitCost,
    required String createdBy,
    String? supplier,
    String? storageLocation,
  }) {
    return ITConsumable(
      id: id,
      name: name,
      sku: sku,
      type: ConsumableType.toner,
      status: _getStockStatus(currentStock, minimumStock),
      brand: brand,
      model: model,
      description: 'Tóner $brand $model',
      unit: MeasurementUnit.piece,
      currentStock: currentStock,
      minimumStock: minimumStock,
      maximumStock: minimumStock * 3,
      unitCost: unitCost,
      supplier: supplier,
      compatibleAssetIds: compatiblePrinters,
      storageLocation: storageLocation,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      createdBy: createdBy,
    );
  }

  /// Factory para crear cartucho de tinta
  factory ITConsumable.inkCartridge({
    required String id,
    required String name,
    required String sku,
    required String brand,
    required String model,
    required String color,
    required List<String> compatiblePrinters,
    required int currentStock,
    required int minimumStock,
    required double unitCost,
    required String createdBy,
    DateTime? expirationDate,
    String? supplier,
    String? storageLocation,
  }) {
    return ITConsumable(
      id: id,
      name: name,
      sku: sku,
      type: ConsumableType.inkCartridge,
      status: _getStockStatus(currentStock, minimumStock),
      brand: brand,
      model: model,
      description: 'Cartucho de tinta $color $brand $model',
      unit: MeasurementUnit.piece,
      currentStock: currentStock,
      minimumStock: minimumStock,
      maximumStock: minimumStock * 3,
      unitCost: unitCost,
      supplier: supplier,
      compatibleAssetIds: compatiblePrinters,
      storageLocation: storageLocation,
      expirationDate: expirationDate,
      specifications: {'color': color},
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      createdBy: createdBy,
    );
  }

  /// Factory para crear batería UPS
  factory ITConsumable.upsBattery({
    required String id,
    required String name,
    required String sku,
    required String brand,
    required String model,
    required String voltage,
    required String capacity,
    required List<String> compatibleUPS,
    required int currentStock,
    required int minimumStock,
    required double unitCost,
    required String createdBy,
    String? supplier,
    String? storageLocation,
  }) {
    return ITConsumable(
      id: id,
      name: name,
      sku: sku,
      type: ConsumableType.battery,
      status: _getStockStatus(currentStock, minimumStock),
      brand: brand,
      model: model,
      description: 'Batería UPS $voltage $capacity',
      unit: MeasurementUnit.piece,
      currentStock: currentStock,
      minimumStock: minimumStock,
      maximumStock: minimumStock * 2,
      unitCost: unitCost,
      supplier: supplier,
      compatibleAssetIds: compatibleUPS,
      storageLocation: storageLocation,
      specifications: {
        'voltage': voltage,
        'capacity': capacity,
      },
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      createdBy: createdBy,
    );
  }

  /// Determinar estado basado en stock
  static ConsumableStatus _getStockStatus(int currentStock, int minimumStock) {
    if (currentStock == 0) return ConsumableStatus.outOfStock;
    if (currentStock <= minimumStock) return ConsumableStatus.lowStock;
    return ConsumableStatus.inStock;
  }

  /// Copia con modificaciones
  ITConsumable copyWith({
    String? id,
    String? name,
    String? sku,
    String? barcode,
    ConsumableType? type,
    ConsumableStatus? status,
    String? brand,
    String? model,
    String? description,
    MeasurementUnit? unit,
    int? currentStock,
    int? minimumStock,
    int? maximumStock,
    int? reservedStock,
    double? unitCost,
    String? supplier,
    String? supplierPartNumber,
    List<String>? compatibleAssetIds,
    List<String>? compatibleAssetTypes,
    String? storageLocation,
    DateTime? expirationDate,
    List<ConsumableMovement>? movements,
    List<String>? imageUrls,
    Map<String, dynamic>? specifications,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? lastModifiedBy,
  }) {
    return ITConsumable(
      id: id ?? this.id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      barcode: barcode ?? this.barcode,
      type: type ?? this.type,
      status: status ?? this.status,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      description: description ?? this.description,
      unit: unit ?? this.unit,
      currentStock: currentStock ?? this.currentStock,
      minimumStock: minimumStock ?? this.minimumStock,
      maximumStock: maximumStock ?? this.maximumStock,
      reservedStock: reservedStock ?? this.reservedStock,
      unitCost: unitCost ?? this.unitCost,
      supplier: supplier ?? this.supplier,
      supplierPartNumber: supplierPartNumber ?? this.supplierPartNumber,
      compatibleAssetIds: compatibleAssetIds ?? this.compatibleAssetIds,
      compatibleAssetTypes: compatibleAssetTypes ?? this.compatibleAssetTypes,
      storageLocation: storageLocation ?? this.storageLocation,
      expirationDate: expirationDate ?? this.expirationDate,
      movements: movements ?? this.movements,
      imageUrls: imageUrls ?? this.imageUrls,
      specifications: specifications ?? this.specifications,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
      lastModifiedBy: lastModifiedBy ?? this.lastModifiedBy,
    );
  }

  /// Verificar si está en stock bajo
  bool get isLowStock => currentStock <= minimumStock;

  /// Verificar si está agotado
  bool get isOutOfStock => currentStock == 0;

  /// Verificar si está vencido
  bool get isExpired => 
      expirationDate != null && DateTime.now().isAfter(expirationDate!);

  /// Verificar si está próximo a vencer (30 días)
  bool get isExpiringSoon => 
      expirationDate != null && 
      DateTime.now().add(const Duration(days: 30)).isAfter(expirationDate!) &&
      !isExpired;

  /// Obtener stock disponible (actual - reservado)
  int get availableStock => currentStock - reservedStock;

  /// Verificar si necesita reorden
  bool get needsReorder => availableStock <= minimumStock;

  /// Obtener cantidad sugerida para reorden
  int get suggestedReorderQuantity => maximumStock - currentStock;

  /// Obtener valor total del stock
  double get totalStockValue => currentStock * unitCost;

  /// Obtener porcentaje de stock disponible
  double get stockPercentage {
    if (maximumStock == 0) return 0.0;
    return (currentStock / maximumStock) * 100;
  }

  @override
  List<Object?> get props => [
        id,
        name,
        sku,
        barcode,
        type,
        status,
        brand,
        model,
        description,
        unit,
        currentStock,
        minimumStock,
        maximumStock,
        reservedStock,
        unitCost,
        supplier,
        supplierPartNumber,
        compatibleAssetIds,
        compatibleAssetTypes,
        storageLocation,
        expirationDate,
        movements,
        imageUrls,
        specifications,
        createdAt,
        updatedAt,
        createdBy,
        lastModifiedBy,
      ];

  @override
  String toString() {
    return 'ITConsumable(sku: $sku, name: $name, currentStock: $currentStock, status: $status)';
  }
}

/// Movimiento de inventario de consumibles
class ConsumableMovement extends Equatable {
  final String id;
  final String consumableId;
  final ConsumableMovementType type;
  final int quantity;
  final String reason;
  final String? fromLocation;
  final String? toLocation;
  final String? relatedAssetId;
  final String? relatedTicketId;
  final String? relatedMaintenanceId;
  final double? unitCost;
  final String performedById;
  final String performedByName;
  final DateTime performedAt;
  final String? notes;

  const ConsumableMovement({
    required this.id,
    required this.consumableId,
    required this.type,
    required this.quantity,
    required this.reason,
    this.fromLocation,
    this.toLocation,
    this.relatedAssetId,
    this.relatedTicketId,
    this.relatedMaintenanceId,
    this.unitCost,
    required this.performedById,
    required this.performedByName,
    required this.performedAt,
    this.notes,
  });

  @override
  List<Object?> get props => [
        id,
        consumableId,
        type,
        quantity,
        reason,
        fromLocation,
        toLocation,
        relatedAssetId,
        relatedTicketId,
        relatedMaintenanceId,
        unitCost,
        performedById,
        performedByName,
        performedAt,
        notes,
      ];
}

/// Tipos de movimiento de consumibles
enum ConsumableMovementType {
  purchase,
  usage,
  returned,
  transfer,
  adjustment,
  disposal,
  reservation,
  unreservation
}
