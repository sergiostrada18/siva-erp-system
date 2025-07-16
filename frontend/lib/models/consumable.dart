// 📋 REF: API_INTEGRATION_GUIDE.md - Frontend Models & ID Mapping
// ⚠️  CRÍTICO: Mapear _id a id, NO usar códigos de entidad para navegación

class Consumable {
  final String id;
  final String itemCode;
  final String name;
  final String? description;
  final String category;
  final String unit;
  final int currentStock;
  final int minimumStock;
  final int maximumStock;
  final double? unitPrice;
  final String? supplier;
  final String? location;
  final DateTime? lastRestockDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  Consumable({
    required this.id,
    required this.itemCode,
    required this.name,
    this.description,
    required this.category,
    required this.unit,
    required this.currentStock,
    required this.minimumStock,
    required this.maximumStock,
    this.unitPrice,
    this.supplier,
    this.location,
    this.lastRestockDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Consumable.fromJson(Map<String, dynamic> json) {
    return Consumable(
      id: json['_id'] ?? json['id'],
      itemCode: json['item_code'],
      name: json['name'],
      description: json['description'],
      category: json['category'],
      unit: json['unit'],
      currentStock: json['current_stock'],
      minimumStock: json['minimum_stock'],
      maximumStock: json['maximum_stock'],
      unitPrice: json['unit_price']?.toDouble(),
      supplier: json['supplier'],
      location: json['location'],
      lastRestockDate: json['last_restock_date'] != null
          ? DateTime.parse(json['last_restock_date'])
          : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'item_code': itemCode,
      'name': name,
      'description': description,
      'category': category,
      'unit': unit,
      'current_stock': currentStock,
      'minimum_stock': minimumStock,
      'maximum_stock': maximumStock,
      'unit_price': unitPrice,
      'supplier': supplier,
      'location': location,
      'last_restock_date': lastRestockDate?.toIso8601String(),
    };
  }

  bool get isLowStock => currentStock <= minimumStock;
  bool get isOutOfStock => currentStock <= 0;

  String get stockStatus {
    if (isOutOfStock) return 'sin_stock';
    if (isLowStock) return 'stock_bajo';
    return 'stock_normal';
  }
}
