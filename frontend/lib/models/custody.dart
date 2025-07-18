// 📋 REF: API_INTEGRATION_GUIDE.md - Frontend Models & ID Mapping
// ⚠️  CRÍTICO: Mapear _id a id, NO usar códigos de entidad para navegación
class Custody {
  final String id;                // ← MongoDB _id from backend
  final String custodyId;         // ← Human readable code
  final String employeeId;
  final List<String> assetCodes;
  final String custodyType;
  final String status;
  final DateTime assignmentDate;
  final DateTime? expectedReturnDate;
  final DateTime? actualReturnDate;
  final String assignedBy;
  final String? receivedBy;
  final String? assignmentCondition;
  final String? assignmentNotes;
  final String? returnCondition;
  final String? returnNotes;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // Información enriquecida del backend
  final String? employeeName;
  final String? employeeDepartment;
  final List<CustodyAsset>? assets;
  final int? daysInCustody;

  Custody({
    required this.id,
    required this.custodyId,
    required this.employeeId,
    required this.assetCodes,
    required this.custodyType,
    required this.status,
    required this.assignmentDate,
    this.expectedReturnDate,
    this.actualReturnDate,
    required this.assignedBy,
    this.receivedBy,
    this.assignmentCondition,
    this.assignmentNotes,
    this.returnCondition,
    this.returnNotes,
    required this.createdAt,
    required this.updatedAt,
    this.employeeName,
    this.employeeDepartment,
    this.assets,
    this.daysInCustody,
  });

  factory Custody.fromJson(Map<String, dynamic> json) {
    try {
      // 📋 REF: API_INTEGRATION_GUIDE.md - ID Mapping Convention
      return Custody(
        id: json['_id'] ?? json['id'] ?? '',                    // ✅ MongoDB ObjectId
        custodyId: json['custody_id'] ?? '',                   // ✅ Human code
        employeeId: json['employee_id'] ?? '',
        assetCodes: List<String>.from(json['asset_codes'] ?? []),
        custodyType: json['custody_type'] ?? 'asignacion',
        status: json['status'] ?? 'activo',
        assignmentDate: DateTime.parse(json['assignment_date']),
        expectedReturnDate: json['expected_return_date'] != null 
            ? DateTime.parse(json['expected_return_date']) 
            : null,
        actualReturnDate: json['actual_return_date'] != null 
            ? DateTime.parse(json['actual_return_date']) 
            : null,
        assignedBy: json['assigned_by'] ?? '',
        receivedBy: json['received_by'],
        assignmentCondition: json['assignment_condition'],
        assignmentNotes: json['assignment_notes'],
        returnCondition: json['return_condition'],
        returnNotes: json['return_notes'],
        createdAt: DateTime.parse(json['created_at']),
        updatedAt: DateTime.parse(json['updated_at']),
        employeeName: json['employee_name'],
        employeeDepartment: json['employee_department'],
        assets: json['assets'] != null 
            ? (json['assets'] as List).map((asset) => CustodyAsset.fromJson(asset)).toList()
            : null,
        daysInCustody: json['days_in_custody'],
      );
    } catch (e) {
      print('❌ Error parsing Custody from JSON: $e');
      print('📋 JSON data: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,                     // ← MongoDB ObjectId
      'custody_id': custodyId,       // ← Human readable code
      'employee_id': employeeId,
      'asset_codes': assetCodes,
      'custody_type': custodyType,
      'status': status,
      'assignment_date': assignmentDate.toIso8601String(),
      'expected_return_date': expectedReturnDate?.toIso8601String(),
      'actual_return_date': actualReturnDate?.toIso8601String(),
      'assigned_by': assignedBy,
      'received_by': receivedBy,
      'assignment_condition': assignmentCondition,
      'assignment_notes': assignmentNotes,
      'return_condition': returnCondition,
      'return_notes': returnNotes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'employee_name': employeeName,
      'employee_department': employeeDepartment,
      'assets': assets?.map((asset) => asset.toJson()).toList(),
      'days_in_custody': daysInCustody,
    };
  }

  bool get isActive => status == 'activo';
  bool get isReturned => status == 'devuelto';
  bool get isOverdue => expectedReturnDate != null && 
                       DateTime.now().isAfter(expectedReturnDate!) && 
                       isActive;

  String get statusDisplayName {
    switch (status) {
      case 'activo':
        return 'Activo';
      case 'devuelto':
        return 'Devuelto';
      case 'perdido':
        return 'Perdido';
      case 'dañado':
        return 'Dañado';
      default:
        return status;
    }
  }

  String get custodyTypeDisplayName {
    switch (custodyType) {
      case 'asignacion':
        return 'Asignación';
      case 'prestamo_temporal':
        return 'Préstamo Temporal';
      case 'asignacion_permanente':
        return 'Asignación Permanente';
      default:
        return custodyType;
    }
  }
}

class CustodyAsset {
  final String assetCode;
  final String name;
  final String assetType;
  final String? description;
  final double? purchasePrice;
  final String status;
  final DateTime? returnedDate;
  final String? returnNotes;

  CustodyAsset({
    required this.assetCode,
    required this.name,
    required this.assetType,
    this.description,
    this.purchasePrice,
    this.status = 'activo',
    this.returnedDate,
    this.returnNotes,
  });

  factory CustodyAsset.fromJson(Map<String, dynamic> json) {
    return CustodyAsset(
      assetCode: json['asset_code'] ?? '',
      name: json['name'] ?? '',
      assetType: json['asset_type'] ?? '',
      description: json['description'],
      purchasePrice: json['purchase_price']?.toDouble(),
      status: json['status'] ?? 'activo',
      returnedDate: json['returned_date'] != null 
          ? DateTime.parse(json['returned_date']) 
          : null,
      returnNotes: json['return_notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'asset_code': assetCode,
      'name': name,
      'asset_type': assetType,
      'description': description,
      'purchase_price': purchasePrice,
      'status': status,
      'returned_date': returnedDate?.toIso8601String(),
      'return_notes': returnNotes,
    };
  }

  bool get isReturned => status == 'devuelto';
  bool get isActive => status == 'activo';
  
  String get statusDisplayName {
    switch (status) {
      case 'activo':
        return 'En Resguardo';
      case 'devuelto':
        return 'Devuelto';
      case 'perdido':
        return 'Perdido';
      case 'dañado':
        return 'Dañado';
      default:
        return status;
    }
  }
}
