class AssetHistory {
  final String id;
  final String assetId;
  final String eventType;
  final String description;
  final String? userId;
  final String? userName;
  final DateTime eventDate;
  final Map<String, dynamic>? metadata;

  AssetHistory({
    required this.id,
    required this.assetId,
    required this.eventType,
    required this.description,
    this.userId,
    this.userName,
    required this.eventDate,
    this.metadata,
  });

  // 📋 REF: API_INTEGRATION_GUIDE.md - Frontend Models & ID Mapping
  factory AssetHistory.fromJson(Map<String, dynamic> json) {
    return AssetHistory(
      id: json['_id'] ?? json['id'],
      assetId: json['asset_id'],
      eventType: json['event_type'],
      description: json['description'],
      userId: json['user_id'],
      userName: json['user_name'],
      eventDate: DateTime.parse(json['event_date']),
      metadata: json['metadata'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'asset_id': assetId,
      'event_type': eventType,
      'description': description,
      'user_id': userId,
      'user_name': userName,
      'event_date': eventDate.toIso8601String(),
      'metadata': metadata,
    };
  }
}

class AssetPhoto {
  final String id;
  final String assetId;
  final String filename;
  final String? originalName;
  final String? description;
  final String category;
  final String? mimeType;
  final int? fileSize;
  final DateTime uploadDate;
  final String? uploadedBy;
  final String? thumbnailUrl;
  final String? downloadUrl;

  AssetPhoto({
    required this.id,
    required this.assetId,
    required this.filename,
    this.originalName,
    this.description,
    required this.category,
    this.mimeType,
    this.fileSize,
    required this.uploadDate,
    this.uploadedBy,
    this.thumbnailUrl,
    this.downloadUrl,
  });

  factory AssetPhoto.fromJson(Map<String, dynamic> json) {
    return AssetPhoto(
      id: json['_id'] ?? json['id'],
      assetId: json['asset_id'],
      filename: json['filename'],
      originalName: json['original_name'],
      description: json['description'],
      category: json['category'] ?? 'general',
      mimeType: json['mime_type'],
      fileSize: json['file_size'] != null ? int.tryParse(json['file_size'].toString()) : null,
      uploadDate: DateTime.parse(json['upload_date']),
      uploadedBy: json['uploaded_by'],
      thumbnailUrl: json['thumbnail_url'],
      downloadUrl: json['download_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'asset_id': assetId,
      'filename': filename,
      'original_name': originalName,
      'description': description,
      'category': category,
      'mime_type': mimeType,
      'file_size': fileSize,
      'upload_date': uploadDate.toIso8601String(),
      'uploaded_by': uploadedBy,
      'thumbnail_url': thumbnailUrl,
      'download_url': downloadUrl,
    };
  }
}

class AssetDocument {
  final String id;
  final String assetId;
  final String documentType;
  final String filename;
  final String? originalName;
  final String? description;
  final String? mimeType;
  final int? fileSize;
  final DateTime uploadDate;
  final String? uploadedBy;

  AssetDocument({
    required this.id,
    required this.assetId,
    required this.documentType,
    required this.filename,
    this.originalName,
    this.description,
    this.mimeType,
    this.fileSize,
    required this.uploadDate,
    this.uploadedBy,
  });

  factory AssetDocument.fromJson(Map<String, dynamic> json) {
    return AssetDocument(
      id: json['_id'] ?? json['id'],
      assetId: json['asset_id'],
      documentType: json['document_type'],
      filename: json['filename'],
      originalName: json['original_name'],
      description: json['description'],
      mimeType: json['mime_type'],
      fileSize: json['file_size'],
      uploadDate: DateTime.parse(json['upload_date']),
      uploadedBy: json['uploaded_by'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'asset_id': assetId,
      'document_type': documentType,
      'filename': filename,
      'original_name': originalName,
      'description': description,
      'mime_type': mimeType,
      'file_size': fileSize,
      'upload_date': uploadDate.toIso8601String(),
      'uploaded_by': uploadedBy,
    };
  }
}

class AssetMaintenance {
  final String id;
  final String assetId;
  final String maintenanceType;
  final String description;
  final DateTime scheduledDate;
  final DateTime? completedDate;
  final String status;
  final String? technician;
  final double? cost;
  final String? notes;
  final DateTime createdAt;

  AssetMaintenance({
    required this.id,
    required this.assetId,
    required this.maintenanceType,
    required this.description,
    required this.scheduledDate,
    this.completedDate,
    required this.status,
    this.technician,
    this.cost,
    this.notes,
    required this.createdAt,
  });

  factory AssetMaintenance.fromJson(Map<String, dynamic> json) {
    return AssetMaintenance(
      id: json['_id'] ?? json['id'],
      assetId: json['asset_id'],
      maintenanceType: json['maintenance_type'],
      description: json['description'],
      scheduledDate: DateTime.parse(json['scheduled_date']),
      completedDate: json['completed_date'] != null 
          ? DateTime.parse(json['completed_date'])
          : null,
      status: json['status'],
      technician: json['technician'],
      cost: json['cost']?.toDouble(),
      notes: json['notes'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'asset_id': assetId,
      'maintenance_type': maintenanceType,
      'description': description,
      'scheduled_date': scheduledDate.toIso8601String(),
      'completed_date': completedDate?.toIso8601String(),
      'status': status,
      'technician': technician,
      'cost': cost,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class AssetAssignment {
  final String id;
  final String assetId;
  final String employeeId;
  final String? employeeName;
  final String? department;
  final DateTime assignedDate;
  final DateTime? returnedDate;
  final String status;
  final String? assignedBy;
  final String? returnCondition;
  final String? notes;

  AssetAssignment({
    required this.id,
    required this.assetId,
    required this.employeeId,
    this.employeeName,
    this.department,
    required this.assignedDate,
    this.returnedDate,
    required this.status,
    this.assignedBy,
    this.returnCondition,
    this.notes,
  });

  factory AssetAssignment.fromJson(Map<String, dynamic> json) {
    return AssetAssignment(
      id: json['_id'] ?? json['id'],
      assetId: json['asset_id'],
      employeeId: json['employee_id'],
      employeeName: json['employee_name'],
      department: json['department'],
      assignedDate: DateTime.parse(json['assigned_date']),
      returnedDate: json['returned_date'] != null
          ? DateTime.parse(json['returned_date'])
          : null,
      status: json['status'],
      assignedBy: json['assigned_by'],
      returnCondition: json['return_condition'],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'asset_id': assetId,
      'employee_id': employeeId,
      'employee_name': employeeName,
      'department': department,
      'assigned_date': assignedDate.toIso8601String(),
      'returned_date': returnedDate?.toIso8601String(),
      'status': status,
      'assigned_by': assignedBy,
      'return_condition': returnCondition,
      'notes': notes,
    };
  }
}
