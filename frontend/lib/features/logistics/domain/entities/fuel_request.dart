/// 🏗️ CLEAN ARCHITECTURE - Domain Layer
/// 📋 Entidades de Solicitud de Combustible - SIVA ERP

import 'asset.dart';

/// Solicitud principal de combustible
class FuelRequest {
  final String id;
  final String requestCode;
  final DateTime requestDate;
  final String requestedBy;
  final FuelRequestStatus status;
  final List<FuelRequestAsset> assets;
  final String? notes;
  final double totalLiters;
  final String? authorizedBy;
  final DateTime? authorizedDate;
  final String? rejectionReason;
  final DateTime? completedDate;

  const FuelRequest({
    required this.id,
    required this.requestCode,
    required this.requestDate,
    required this.requestedBy,
    required this.status,
    required this.assets,
    this.notes,
    required this.totalLiters,
    this.authorizedBy,
    this.authorizedDate,
    this.rejectionReason,
    this.completedDate,
  });

  /// Crea una copia con campos modificados
  FuelRequest copyWith({
    String? id,
    String? requestCode,
    DateTime? requestDate,
    String? requestedBy,
    FuelRequestStatus? status,
    List<FuelRequestAsset>? assets,
    String? notes,
    double? totalLiters,
    String? authorizedBy,
    DateTime? authorizedDate,
    String? rejectionReason,
    DateTime? completedDate,
  }) {
    return FuelRequest(
      id: id ?? this.id,
      requestCode: requestCode ?? this.requestCode,
      requestDate: requestDate ?? this.requestDate,
      requestedBy: requestedBy ?? this.requestedBy,
      status: status ?? this.status,
      assets: assets ?? this.assets,
      notes: notes ?? this.notes,
      totalLiters: totalLiters ?? this.totalLiters,
      authorizedBy: authorizedBy ?? this.authorizedBy,
      authorizedDate: authorizedDate ?? this.authorizedDate,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      completedDate: completedDate ?? this.completedDate,
    );
  }

  /// Convierte a Map para serialización
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'requestCode': requestCode,
      'requestDate': requestDate.toIso8601String(),
      'requestedBy': requestedBy,
      'status': status.name,
      'assets': assets.map((asset) => asset.toMap()).toList(),
      'notes': notes,
      'totalLiters': totalLiters,
      'authorizedBy': authorizedBy,
      'authorizedDate': authorizedDate?.toIso8601String(),
      'rejectionReason': rejectionReason,
      'completedDate': completedDate?.toIso8601String(),
    };
  }

  /// Crea desde Map
  factory FuelRequest.fromMap(Map<String, dynamic> map) {
    return FuelRequest(
      id: map['id'] ?? '',
      requestCode: map['requestCode'] ?? '',
      requestDate: DateTime.parse(map['requestDate']),
      requestedBy: map['requestedBy'] ?? '',
      status: FuelRequestStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => FuelRequestStatus.pending,
      ),
      assets: (map['assets'] as List<dynamic>? ?? [])
          .map((asset) => FuelRequestAsset.fromMap(asset))
          .toList(),
      notes: map['notes'],
      totalLiters: map['totalLiters']?.toDouble() ?? 0.0,
      authorizedBy: map['authorizedBy'],
      authorizedDate: map['authorizedDate'] != null
          ? DateTime.parse(map['authorizedDate'])
          : null,
      rejectionReason: map['rejectionReason'],
      completedDate: map['completedDate'] != null
          ? DateTime.parse(map['completedDate'])
          : null,
    );
  }
}

/// Activo dentro de una solicitud de combustible
class FuelRequestAsset {
  final Asset asset;
  final String operatorId;
  final String operatorName;
  final double quantity;
  final FuelType fuelType;
  final String purpose;
  final String? notes;

  const FuelRequestAsset({
    required this.asset,
    required this.operatorId,
    required this.operatorName,
    required this.quantity,
    required this.fuelType,
    required this.purpose,
    this.notes,
  });

  /// Convierte a Map para serialización
  Map<String, dynamic> toMap() {
    return {
      'asset': asset.toMap(),
      'operatorId': operatorId,
      'operatorName': operatorName,
      'quantity': quantity,
      'fuelType': fuelType.name,
      'purpose': purpose,
      'notes': notes,
    };
  }

  /// Crea desde Map
  factory FuelRequestAsset.fromMap(Map<String, dynamic> map) {
    return FuelRequestAsset(
      asset: Asset.fromMap(map['asset']),
      operatorId: map['operatorId'] ?? '',
      operatorName: map['operatorName'] ?? '',
      quantity: map['quantity']?.toDouble() ?? 0.0,
      fuelType: FuelType.values.firstWhere(
        (e) => e.name == map['fuelType'],
        orElse: () => FuelType.gasoline,
      ),
      purpose: map['purpose'] ?? '',
      notes: map['notes'],
    );
  }
}

enum FuelRequestStatus {
  pending('pending', 'Pendiente'),
  approved('approved', 'Aprobada'),
  rejected('rejected', 'Rechazada'),
  completed('completed', 'Completada'),
  cancelled('cancelled', 'Cancelada');

  const FuelRequestStatus(this.value, this.displayName);

  final String value;
  final String displayName;

  static FuelRequestStatus fromString(String value) {
    return FuelRequestStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => FuelRequestStatus.pending,
    );
  }
}

/// Tipos de combustible disponibles
enum FuelType {
  gasoline('gasoline', 'Gasolina'),
  diesel('diesel', 'Diésel'),
  gas('gas', 'Gas Natural'),
  electric('electric', 'Eléctrico');

  const FuelType(this.value, this.displayName);

  final String value;
  final String displayName;

  static FuelType fromString(String value) {
    return FuelType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => FuelType.gasoline,
    );
  }
}
