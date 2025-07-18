/// Entidad de dominio para resguardos de activos
/// Implementa Clean Architecture siguiendo el patrón establecido en logistics
library;

import 'package:equatable/equatable.dart';

/// Estados posibles de un resguardo
enum CustodyStatus {
  active('activo'),
  returned('devuelto'),
  lost('perdido'),
  damaged('dañado');

  const CustodyStatus(this.value);
  final String value;

  static CustodyStatus fromString(String value) {
    return CustodyStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => CustodyStatus.active,
    );
  }
}

/// Tipos de resguardo
enum CustodyType {
  assignment('asignacion'),
  temporaryLoan('prestamo_temporal'),
  permanentAssignment('asignacion_permanente');

  const CustodyType(this.value);
  final String value;

  static CustodyType fromString(String value) {
    return CustodyType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => CustodyType.assignment,
    );
  }
}

/// Estados de activos dentro del resguardo
enum AssetCustodyStatus {
  active('activo'),
  returned('devuelto'),
  lost('perdido'),
  damaged('dañado');

  const AssetCustodyStatus(this.value);
  final String value;

  static AssetCustodyStatus fromString(String value) {
    return AssetCustodyStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => AssetCustodyStatus.active,
    );
  }
}

/// Detalle de un activo dentro del resguardo
class CustodyAssetDetail extends Equatable {
  final String assetCode;
  final String assetName;
  final String assetType;
  final String? assetDescription;
  final AssetCustodyStatus status;
  final DateTime? returnedDate;
  final String? returnNotes;

  const CustodyAssetDetail({
    required this.assetCode,
    required this.assetName,
    required this.assetType,
    this.assetDescription,
    required this.status,
    this.returnedDate,
    this.returnNotes,
  });

  @override
  List<Object?> get props => [
        assetCode,
        assetName,
        assetType,
        assetDescription,
        status,
        returnedDate,
        returnNotes,
      ];

  CustodyAssetDetail copyWith({
    String? assetCode,
    String? assetName,
    String? assetType,
    String? assetDescription,
    AssetCustodyStatus? status,
    DateTime? returnedDate,
    String? returnNotes,
  }) {
    return CustodyAssetDetail(
      assetCode: assetCode ?? this.assetCode,
      assetName: assetName ?? this.assetName,
      assetType: assetType ?? this.assetType,
      assetDescription: assetDescription ?? this.assetDescription,
      status: status ?? this.status,
      returnedDate: returnedDate ?? this.returnedDate,
      returnNotes: returnNotes ?? this.returnNotes,
    );
  }
}

/// Entidad principal de resguardo
class Custody extends Equatable {
  final String id;
  final String custodyId;
  final String employeeId;
  final String? employeeName;
  final String? employeeDepartment;
  final String? employeePosition;
  final List<String> assetCodes;
  final List<CustodyAssetDetail> assetsDetail;
  final CustodyType custodyType;
  final CustodyStatus status;
  final DateTime assignmentDate;
  final DateTime? expectedReturnDate;
  final DateTime? actualReturnDate;
  final String? assignmentCondition;
  final String? returnCondition;
  final String? assignmentNotes;
  final String? returnNotes;
  final String assignedBy;
  final String? receivedBy;
  final String? digitalSignature;
  final String? receiptUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? daysInCustody;

  const Custody({
    required this.id,
    required this.custodyId,
    required this.employeeId,
    this.employeeName,
    this.employeeDepartment,
    this.employeePosition,
    required this.assetCodes,
    required this.assetsDetail,
    required this.custodyType,
    required this.status,
    required this.assignmentDate,
    this.expectedReturnDate,
    this.actualReturnDate,
    this.assignmentCondition,
    this.returnCondition,
    this.assignmentNotes,
    this.returnNotes,
    required this.assignedBy,
    this.receivedBy,
    this.digitalSignature,
    this.receiptUrl,
    required this.createdAt,
    required this.updatedAt,
    this.daysInCustody,
  });

  @override
  List<Object?> get props => [
        id,
        custodyId,
        employeeId,
        employeeName,
        employeeDepartment,
        employeePosition,
        assetCodes,
        assetsDetail,
        custodyType,
        status,
        assignmentDate,
        expectedReturnDate,
        actualReturnDate,
        assignmentCondition,
        returnCondition,
        assignmentNotes,
        returnNotes,
        assignedBy,
        receivedBy,
        digitalSignature,
        receiptUrl,
        createdAt,
        updatedAt,
        daysInCustody,
      ];

  /// Obtener activos activos (no devueltos)
  List<CustodyAssetDetail> get activeAssets {
    return assetsDetail
        .where((asset) => asset.status == AssetCustodyStatus.active)
        .toList();
  }

  /// Obtener activos devueltos
  List<CustodyAssetDetail> get returnedAssets {
    return assetsDetail
        .where((asset) => asset.status == AssetCustodyStatus.returned)
        .toList();
  }

  /// Verificar si el resguardo está vencido
  bool get isOverdue {
    if (expectedReturnDate == null || status != CustodyStatus.active) {
      return false;
    }
    return DateTime.now().isAfter(expectedReturnDate!);
  }

  /// Obtener días hasta el vencimiento (negativo si ya venció)
  int get daysUntilDue {
    if (expectedReturnDate == null) return 0;
    return expectedReturnDate!.difference(DateTime.now()).inDays;
  }

  /// Calcular duración del resguardo en días
  int get currentDuration {
    final endDate = actualReturnDate ?? DateTime.now();
    return endDate.difference(assignmentDate).inDays;
  }

  Custody copyWith({
    String? id,
    String? custodyId,
    String? employeeId,
    String? employeeName,
    String? employeeDepartment,
    String? employeePosition,
    List<String>? assetCodes,
    List<CustodyAssetDetail>? assetsDetail,
    CustodyType? custodyType,
    CustodyStatus? status,
    DateTime? assignmentDate,
    DateTime? expectedReturnDate,
    DateTime? actualReturnDate,
    String? assignmentCondition,
    String? returnCondition,
    String? assignmentNotes,
    String? returnNotes,
    String? assignedBy,
    String? receivedBy,
    String? digitalSignature,
    String? receiptUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? daysInCustody,
  }) {
    return Custody(
      id: id ?? this.id,
      custodyId: custodyId ?? this.custodyId,
      employeeId: employeeId ?? this.employeeId,
      employeeName: employeeName ?? this.employeeName,
      employeeDepartment: employeeDepartment ?? this.employeeDepartment,
      employeePosition: employeePosition ?? this.employeePosition,
      assetCodes: assetCodes ?? this.assetCodes,
      assetsDetail: assetsDetail ?? this.assetsDetail,
      custodyType: custodyType ?? this.custodyType,
      status: status ?? this.status,
      assignmentDate: assignmentDate ?? this.assignmentDate,
      expectedReturnDate: expectedReturnDate ?? this.expectedReturnDate,
      actualReturnDate: actualReturnDate ?? this.actualReturnDate,
      assignmentCondition: assignmentCondition ?? this.assignmentCondition,
      returnCondition: returnCondition ?? this.returnCondition,
      assignmentNotes: assignmentNotes ?? this.assignmentNotes,
      returnNotes: returnNotes ?? this.returnNotes,
      assignedBy: assignedBy ?? this.assignedBy,
      receivedBy: receivedBy ?? this.receivedBy,
      digitalSignature: digitalSignature ?? this.digitalSignature,
      receiptUrl: receiptUrl ?? this.receiptUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      daysInCustody: daysInCustody ?? this.daysInCustody,
    );
  }
}

/// Solicitud para crear un nuevo resguardo
class CreateCustodyRequest extends Equatable {
  final String employeeId;
  final List<String> assetCodes;
  final String custodyType;
  final DateTime? expectedReturnDate;
  final String? assignmentCondition;
  final String? notes;

  const CreateCustodyRequest({
    required this.employeeId,
    required this.assetCodes,
    required this.custodyType,
    this.expectedReturnDate,
    this.assignmentCondition,
    this.notes,
  });

  @override
  List<Object?> get props => [
        employeeId,
        assetCodes,
        custodyType,
        expectedReturnDate,
        assignmentCondition,
        notes,
      ];

  Map<String, dynamic> toJson() {
    return {
      'employee_id': employeeId,
      'asset_codes': assetCodes,
      'custody_type': custodyType,
      'expected_return_date': expectedReturnDate?.toIso8601String(),
      'assignment_condition': assignmentCondition,
      'notes': notes,
    };
  }
}
