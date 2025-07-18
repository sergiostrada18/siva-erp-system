// 📋 REF: API_INTEGRATION_GUIDE.md - Frontend Models & ID Mapping
// ⚠️  CRÍTICO: Mapear _id a id, NO usar códigos de entidad para navegación

class EmployeeFile {
  final String id;
  final String filename;
  final String storedFilename;
  final String? description;
  final String category;
  final int fileSize;
  final String? contentType;
  final String uploadedBy;
  final DateTime uploadedAt;
  final String filePath;
  final DateTime? updatedAt;
  final String? updatedBy;

  EmployeeFile({
    required this.id,
    required this.filename,
    required this.storedFilename,
    this.description,
    required this.category,
    required this.fileSize,
    this.contentType,
    required this.uploadedBy,
    required this.uploadedAt,
    required this.filePath,
    this.updatedAt,
    this.updatedBy,
  });

  factory EmployeeFile.fromJson(Map<String, dynamic> json) {
    return EmployeeFile(
      id: json['id'] ?? '',
      filename: json['filename'] ?? '',
      storedFilename: json['stored_filename'] ?? '',
      description: json['description'],
      category: json['category'] ?? 'general',
      fileSize: json['file_size'] ?? 0,
      contentType: json['content_type'],
      uploadedBy: json['uploaded_by'] ?? '',
      uploadedAt: DateTime.parse(json['uploaded_at']),
      filePath: json['file_path'] ?? '',
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
      updatedBy: json['updated_by'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'filename': filename,
      'stored_filename': storedFilename,
      'description': description,
      'category': category,
      'file_size': fileSize,
      'content_type': contentType,
      'uploaded_by': uploadedBy,
      'uploaded_at': uploadedAt.toIso8601String(),
      'file_path': filePath,
      'updated_at': updatedAt?.toIso8601String(),
      'updated_by': updatedBy,
    };
  }

  String get formattedSize {
    if (fileSize < 1024) return '$fileSize B';
    if (fileSize < 1024 * 1024) return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    if (fileSize < 1024 * 1024 * 1024) return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(fileSize / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  String get fileIcon {
    final extension = filename.split('.').last.toLowerCase();
    switch (extension) {
      case 'pdf':
        return '📄';
      case 'png':
      case 'jpg':
      case 'jpeg':
        return '🖼️';
      case 'doc':
      case 'docx':
        return '📝';
      case 'txt':
        return '📃';
      default:
        return '📁';
    }
  }

  String get categoryDisplayName {
    switch (category) {
      case 'general':
        return 'General';
      case 'contract':
        return 'Contrato';
      case 'identification':
        return 'Identificación';
      case 'education':
        return 'Educación';
      case 'medical':
        return 'Médico';
      case 'performance':
        return 'Evaluación';
      default:
        return category;
    }
  }
}
