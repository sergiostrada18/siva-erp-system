// 📋 REF: API_INTEGRATION_GUIDE.md - Frontend Models & Mapping
// ⚠️  CRÍTICO: id = MongoDB _id, employeeId = código human-readable (EMP001)
class Employee {
  final String id;              // ← MongoDB ObjectId (_id) from backend
  final String employeeId;      // ← Human readable code (EMP001, EMP002, etc.)
  final String fullName;
  final String? email;
  final String? phone;
  final String? address;
  final String position;
  final String department;
  final DateTime hireDate;
  final double salary;
  final String paymentMethod;
  final String status;
  final List<String> documents;
  final List<String> certificates;
  final List<String> officialDocuments;
  final String? contractUrl;
  final List<String> assignedAssets;
  final String? emergencyContact;
  final String? emergencyPhone;
  final DateTime createdAt;
  final DateTime updatedAt;

  Employee({
    required this.id,
    required this.employeeId,
    required this.fullName,
    this.email,
    this.phone,
    this.address,
    required this.position,
    required this.department,
    required this.hireDate,
    required this.salary,
    required this.paymentMethod,
    required this.status,
    required this.documents,
    required this.certificates,
    required this.officialDocuments,
    this.contractUrl,
    required this.assignedAssets,
    this.emergencyContact,
    this.emergencyPhone,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      // 📋 REF: API_INTEGRATION_GUIDE.md - ID Mapping Convention
      id: json['_id'] ?? json['id'],              // ✅ MongoDB ObjectId
      employeeId: json['employee_id'],            // ✅ Human code (EMP001)
      fullName: json['full_name'],
      email: json['email'],
      phone: json['phone'],
      address: json['address'],
      position: json['position'],
      department: json['department'],
      hireDate: DateTime.parse(json['hire_date']),
      salary: json['salary'].toDouble(),
      paymentMethod: json['payment_method'],
      status: json['status'],
      documents: List<String>.from(json['documents'] ?? []),
      certificates: List<String>.from(json['certificates'] ?? []),
      officialDocuments: List<String>.from(json['official_documents'] ?? []),
      contractUrl: json['contract_url'],
      assignedAssets: List<String>.from(json['assigned_assets'] ?? []),
      emergencyContact: json['emergency_contact'],
      emergencyPhone: json['emergency_phone'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'employee_id': employeeId,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'address': address,
      'position': position,
      'department': department,
      'hire_date': hireDate.toIso8601String(),
      'salary': salary,
      'payment_method': paymentMethod,
      'status': status,
      'documents': documents,
      'certificates': certificates,
      'official_documents': officialDocuments,
      'contract_url': contractUrl,
      'assigned_assets': assignedAssets,
      'emergency_contact': emergencyContact,
      'emergency_phone': emergencyPhone,
    };
    
    // Solo incluir id si no está vacío (para actualizaciones)
    if (id.isNotEmpty) {
      json['id'] = id;
    }
    
    return json;
  }

// Computed properties for UI compatibility
  String get firstName {
    final nameParts = fullName.split(' ');
    return nameParts.isNotEmpty ? nameParts[0] : '';
  }
  
  String get lastName {
    final nameParts = fullName.split(' ');
    return nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';
  }
  
  bool get isActive => status.toLowerCase() == 'activo' || status.toLowerCase() == 'active';
  
  String get initials {
    final nameParts = fullName.split(' ');
    if (nameParts.length >= 2) {
      return '${nameParts[0][0]}${nameParts[1][0]}';
    } else if (nameParts.isNotEmpty) {
      return nameParts[0][0];
    }
    return '';
  }
}
