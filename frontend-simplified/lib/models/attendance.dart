// 📋 REF: API_INTEGRATION_GUIDE.md - Frontend Models & ID Mapping
// ⚠️  CRÍTICO: Mapear _id a id, NO usar códigos de entidad para navegación

class Attendance {
  final String id;
  final String employeeId;
  final String employeeName;
  final DateTime date;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final Duration? workedHours;
  final String status;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Attendance({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.date,
    this.checkIn,
    this.checkOut,
    this.workedHours,
    required this.status,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Attendance.fromJson(Map<String, dynamic> json) {
    return Attendance(
      id: json['_id'] ?? json['id'],
      employeeId: json['employee_id'],
      employeeName: json['employee_name'] ?? 'N/A',
      date: DateTime.parse(json['date']),
      checkIn: json['check_in'] != null ? DateTime.parse(json['check_in']) : null,
      checkOut: json['check_out'] != null ? DateTime.parse(json['check_out']) : null,
      workedHours: json['worked_hours'] != null 
          ? Duration(seconds: json['worked_hours']) 
          : null,
      status: json['status'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'employee_id': employeeId,
      'date': date.toIso8601String().split('T')[0], // Solo la fecha
      'check_in': checkIn?.toIso8601String(),
      'check_out': checkOut?.toIso8601String(),
      'status': status,
      'notes': notes,
    };
  }

  bool get isPresent => status == 'presente';
  bool get isAbsent => status == 'ausente';
  bool get isLate => status == 'tardanza';
  bool get isOnLeave => status == 'permiso' || status == 'vacaciones';

  String get statusText {
    switch (status.toLowerCase()) {
      case 'presente':
        return 'Presente';
      case 'ausente':
        return 'Ausente';
      case 'tardanza':
        return 'Tardanza';
      case 'permiso':
        return 'Permiso';
      case 'vacaciones':
        return 'Vacaciones';
      case 'incapacidad':
        return 'Incapacidad';
      default:
        return status;
    }
  }

  String get workedHoursText {
    if (workedHours == null) return '-';
    final hours = workedHours!.inHours;
    final minutes = workedHours!.inMinutes % 60;
    return '${hours}h ${minutes}m';
  }
}
