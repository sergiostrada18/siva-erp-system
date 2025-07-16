// 📋 REF: API_INTEGRATION_GUIDE.md - Frontend Models & ID Mapping
// ⚠️  CRÍTICO: Mapear _id a id, NO usar códigos de entidad para navegación

class Asset {
  final String id;
  final String assetCode;
  final String name;
  final String? description;
  final String assetType;
  final String? brand;
  final String? model;
  final String? serialNumber;
  final String status;
  final String? location;
  final String? assignedTo;
  final double? purchasePrice;
  final DateTime? purchaseDate;
  final String? supplier;
  final DateTime? lastMaintenance;
  final DateTime? nextMaintenance;
  final DateTime createdAt;
  final DateTime updatedAt;

  Asset({
    required this.id,
    required this.assetCode,
    required this.name,
    this.description,
    required this.assetType,
    this.brand,
    this.model,
    this.serialNumber,
    required this.status,
    this.location,
    this.assignedTo,
    this.purchasePrice,
    this.purchaseDate,
    this.supplier,
    this.lastMaintenance,
    this.nextMaintenance,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Asset.fromJson(Map<String, dynamic> json) {
    return Asset(
      id: json['_id'] ?? json['id'],
      assetCode: json['asset_code'],
      name: json['name'],
      description: json['description'],
      assetType: json['asset_type'],
      brand: json['brand'],
      model: json['model'],
      serialNumber: json['serial_number'],
      status: json['status'],
      location: json['location'],
      assignedTo: json['assigned_to'],
      purchasePrice: json['purchase_price']?.toDouble(),
      purchaseDate: json['purchase_date'] != null 
          ? DateTime.parse(json['purchase_date']) 
          : null,
      supplier: json['supplier'],
      lastMaintenance: json['last_maintenance'] != null 
          ? DateTime.parse(json['last_maintenance']) 
          : null,
      nextMaintenance: json['next_maintenance'] != null 
          ? DateTime.parse(json['next_maintenance']) 
          : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'asset_code': assetCode,
      'name': name,
      'description': description,
      'asset_type': assetType,
      'brand': brand,
      'model': model,
      'serial_number': serialNumber,
      'status': status,
      'location': location,
      'assigned_to': assignedTo,
      'purchase_price': purchasePrice,
      'purchase_date': purchaseDate?.toIso8601String(),
      'supplier': supplier,
      'last_maintenance': lastMaintenance?.toIso8601String(),
      'next_maintenance': nextMaintenance?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
