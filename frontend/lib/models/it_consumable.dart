// 📋 REF: API_INTEGRATION_GUIDE.md - Frontend Models & ID Mapping
// ⚠️  CRÍTICO: Mapear _id a id, NO usar códigos de entidad para navegación

class ITConsumable {
  final String? id;
  final String name;
  final String description;
  final String category;
  final String brand;
  final String model;
  final int currentStock;
  final int minimumStock;
  final String unit;
  final double unitPrice;
  final String? location;
  final Map<String, dynamic>? metadata;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ITConsumable({
    this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.brand,
    required this.model,
    required this.currentStock,
    required this.minimumStock,
    required this.unit,
    required this.unitPrice,
    this.location,
    this.metadata,
    this.createdAt,
    this.updatedAt,
  });

  factory ITConsumable.fromJson(Map<String, dynamic> json) {
    return ITConsumable(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      category: json['category'],
      brand: json['brand'],
      model: json['model'],
      currentStock: json['current_stock'],
      minimumStock: json['minimum_stock'],
      unit: json['unit'],
      unitPrice: json['unit_price']?.toDouble() ?? 0.0,
      location: json['location'],
      metadata: json['metadata'],
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'description': description,
      'category': category,
      'brand': brand,
      'model': model,
      'current_stock': currentStock,
      'minimum_stock': minimumStock,
      'unit': unit,
      'unit_price': unitPrice,
      if (location != null) 'location': location,
      if (metadata != null) 'metadata': metadata,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  ITConsumable copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
    String? brand,
    String? model,
    int? currentStock,
    int? minimumStock,
    String? unit,
    double? unitPrice,
    String? location,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ITConsumable(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      currentStock: currentStock ?? this.currentStock,
      minimumStock: minimumStock ?? this.minimumStock,
      unit: unit ?? this.unit,
      unitPrice: unitPrice ?? this.unitPrice,
      location: location ?? this.location,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'ITConsumable(id: $id, name: $name, category: $category, currentStock: $currentStock)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ITConsumable && 
           other.id == id &&
           other.name == name;
  }

  @override
  int get hashCode => id.hashCode ^ name.hashCode;
}
