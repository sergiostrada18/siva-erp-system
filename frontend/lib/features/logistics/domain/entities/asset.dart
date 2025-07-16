/// 🏗️ CLEAN ARCHITECTURE - Domain Layer
/// 📋 Entidad Asset - SIVA ERP Logistics
/// 
/// Representa un activo logístico (vehículo o embarcación)

class Asset {
  final String id;
  final String assetCode;
  final String name;
  final AssetType type;
  final AssetStatus status;
  final String? fuelType;
  final double? fuelCapacity;
  final String? licensePlate;
  final String? location;
  final DateTime? lastMaintenance;
  final DateTime? nextMaintenance;
  final Map<String, dynamic>? metadata;

  const Asset({
    required this.id,
    required this.assetCode,
    required this.name,
    required this.type,
    required this.status,
    this.fuelType,
    this.fuelCapacity,
    this.licensePlate,
    this.location,
    this.lastMaintenance,
    this.nextMaintenance,
    this.metadata,
  });

  /// Crea una copia del asset con campos modificados
  Asset copyWith({
    String? id,
    String? assetCode,
    String? name,
    AssetType? type,
    AssetStatus? status,
    String? fuelType,
    double? fuelCapacity,
    String? licensePlate,
    String? location,
    DateTime? lastMaintenance,
    DateTime? nextMaintenance,
    Map<String, dynamic>? metadata,
  }) {
    return Asset(
      id: id ?? this.id,
      assetCode: assetCode ?? this.assetCode,
      name: name ?? this.name,
      type: type ?? this.type,
      status: status ?? this.status,
      fuelType: fuelType ?? this.fuelType,
      fuelCapacity: fuelCapacity ?? this.fuelCapacity,
      licensePlate: licensePlate ?? this.licensePlate,
      location: location ?? this.location,
      lastMaintenance: lastMaintenance ?? this.lastMaintenance,
      nextMaintenance: nextMaintenance ?? this.nextMaintenance,
      metadata: metadata ?? this.metadata,
    );
  }

  /// Convierte a Map para serialización
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'assetCode': assetCode,
      'name': name,
      'type': type.name,
      'status': status.name,
      'fuelType': fuelType,
      'fuelCapacity': fuelCapacity,
      'licensePlate': licensePlate,
      'location': location,
      'lastMaintenance': lastMaintenance?.toIso8601String(),
      'nextMaintenance': nextMaintenance?.toIso8601String(),
      'metadata': metadata,
    };
  }

  /// Crea desde Map
  factory Asset.fromMap(Map<String, dynamic> map) {
    return Asset(
      id: map['id'] ?? '',
      assetCode: map['assetCode'] ?? '',
      name: map['name'] ?? '',
      type: AssetType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => AssetType.vehicle,
      ),
      status: AssetStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => AssetStatus.available,
      ),
      fuelType: map['fuelType'],
      fuelCapacity: map['fuelCapacity']?.toDouble(),
      licensePlate: map['licensePlate'],
      location: map['location'],
      lastMaintenance: map['lastMaintenance'] != null
          ? DateTime.parse(map['lastMaintenance'])
          : null,
      nextMaintenance: map['nextMaintenance'] != null
          ? DateTime.parse(map['nextMaintenance'])
          : null,
      metadata: map['metadata'],
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Asset && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Asset(id: $id, assetCode: $assetCode, name: $name, type: $type, status: $status)';
  }
}

/// Tipos de activos logísticos
enum AssetType {
  vehicle('vehicle', 'Vehículo'),
  boat('boat', 'Embarcación'),
  equipment('equipment', 'Equipo'),
  machinery('machinery', 'Maquinaria');

  const AssetType(this.value, this.displayName);

  final String value;
  final String displayName;

  static AssetType fromString(String value) {
    return AssetType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => AssetType.vehicle,
    );
  }
}

/// Estados de los activos
enum AssetStatus {
  available('available', 'Disponible'),
  inUse('in_use', 'En Uso'),
  maintenance('maintenance', 'Mantenimiento'),
  repair('repair', 'Reparación'),
  retired('retired', 'Retirado');

  const AssetStatus(this.value, this.displayName);

  final String value;
  final String displayName;

  static AssetStatus fromString(String value) {
    return AssetStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => AssetStatus.available,
    );
  }
}
