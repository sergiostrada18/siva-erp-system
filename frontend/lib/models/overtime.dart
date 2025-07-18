import 'package:flutter/material.dart';

enum OvertimeStatus {
  pending,
  approved,
  paid,
  rejected,
}

// 📋 REF: API_INTEGRATION_GUIDE.md - Frontend Models & ID Mapping
// ⚠️  CRÍTICO: Mapear _id a id, NO usar códigos de entidad para navegación

class OvertimeRecord {
  final int? id;
  final int employeeId;
  final String employeeName;
  final DateTime date;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final double hours;
  final String reason;
  final OvertimeStatus status;
  final String? approvedBy;
  final DateTime? approvedDate;
  final DateTime? paidDate;
  final double rate; // Tarifa por hora
  final String? comments;

  OvertimeRecord({
    this.id,
    required this.employeeId,
    required this.employeeName,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.hours,
    required this.reason,
    this.status = OvertimeStatus.pending,
    this.approvedBy,
    this.approvedDate,
    this.paidDate,
    required this.rate,
    this.comments,
  });

  factory OvertimeRecord.fromJson(Map<String, dynamic> json) {
    return OvertimeRecord(
      id: json['id'],
      employeeId: json['employee_id'],
      employeeName: json['employee_name'] ?? '',
      date: DateTime.parse(json['date']),
      startTime: _parseTimeOfDay(json['start_time']),
      endTime: _parseTimeOfDay(json['end_time']),
      hours: (json['hours'] as num).toDouble(),
      reason: json['reason'] ?? '',
      status: _parseStatus(json['status']),
      approvedBy: json['approved_by'],
      approvedDate: json['approved_date'] != null 
          ? DateTime.parse(json['approved_date']) 
          : null,
      paidDate: json['paid_date'] != null 
          ? DateTime.parse(json['paid_date']) 
          : null,
      rate: (json['rate'] as num).toDouble(),
      comments: json['comments'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'employee_id': employeeId,
      'employee_name': employeeName,
      'date': date.toIso8601String().split('T')[0], // Solo fecha
      'start_time': _timeOfDayToString(startTime),
      'end_time': _timeOfDayToString(endTime),
      'hours': hours,
      'reason': reason,
      'status': _statusToString(status),
      'approved_by': approvedBy,
      'approved_date': approvedDate?.toIso8601String(),
      'paid_date': paidDate?.toIso8601String(),
      'rate': rate,
      'comments': comments,
    };
  }

  static TimeOfDay _parseTimeOfDay(String? timeString) {
    if (timeString == null) return const TimeOfDay(hour: 0, minute: 0);
    
    try {
      final parts = timeString.split(':');
      return TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
    } catch (e) {
      return const TimeOfDay(hour: 0, minute: 0);
    }
  }

  static String _timeOfDayToString(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  static OvertimeStatus _parseStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return OvertimeStatus.pending;
      case 'approved':
        return OvertimeStatus.approved;
      case 'paid':
        return OvertimeStatus.paid;
      case 'rejected':
        return OvertimeStatus.rejected;
      default:
        return OvertimeStatus.pending;
    }
  }

  static String _statusToString(OvertimeStatus status) {
    switch (status) {
      case OvertimeStatus.pending:
        return 'pending';
      case OvertimeStatus.approved:
        return 'approved';
      case OvertimeStatus.paid:
        return 'paid';
      case OvertimeStatus.rejected:
        return 'rejected';
    }
  }

  // Métodos de conveniencia
  String get statusDisplayName {
    switch (status) {
      case OvertimeStatus.pending:
        return 'Pendiente';
      case OvertimeStatus.approved:
        return 'Aprobada';
      case OvertimeStatus.paid:
        return 'Pagada';
      case OvertimeStatus.rejected:
        return 'Rechazada';
    }
  }

  Color get statusColor {
    switch (status) {
      case OvertimeStatus.pending:
        return Colors.orange;
      case OvertimeStatus.approved:
        return Colors.blue;
      case OvertimeStatus.paid:
        return Colors.green;
      case OvertimeStatus.rejected:
        return Colors.red;
    }
  }

  IconData get statusIcon {
    switch (status) {
      case OvertimeStatus.pending:
        return Icons.pending;
      case OvertimeStatus.approved:
        return Icons.check_circle;
      case OvertimeStatus.paid:
        return Icons.payment;
      case OvertimeStatus.rejected:
        return Icons.cancel;
    }
  }

  // Cálculos
  double get totalPayment => hours * rate;
  
  String get timeRange => 
      '${_formatTime(startTime)} - ${_formatTime(endTime)}';
      
  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  // Validaciones
  bool get canBeApproved => status == OvertimeStatus.pending;
  bool get canBePaid => status == OvertimeStatus.approved;
  bool get canBeEdited => status == OvertimeStatus.pending;
  bool get isValidTimeRange => _timeToMinutes(endTime) > _timeToMinutes(startTime);

  int _timeToMinutes(TimeOfDay time) => time.hour * 60 + time.minute;

  // Métodos de utilidad
  String get formattedDate => 
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  String get formattedAmount => '\$${totalPayment.toStringAsFixed(2)}';

  String get formattedRate => '\$${rate.toStringAsFixed(2)}/hr';

  Duration get duration {
    final startMinutes = _timeToMinutes(startTime);
    final endMinutes = _timeToMinutes(endTime);
    return Duration(minutes: endMinutes - startMinutes);
  }

  // Categorías de tiempo extra
  String get overtimeCategory {
    if (hours <= 2) return 'Corta';
    if (hours <= 4) return 'Media';
    if (hours <= 8) return 'Larga';
    return 'Extensa';
  }

  Color get categoryColor {
    switch (overtimeCategory) {
      case 'Corta':
        return Colors.green;
      case 'Media':
        return Colors.orange;
      case 'Larga':
        return Colors.red;
      case 'Extensa':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  OvertimeRecord copyWith({
    int? id,
    int? employeeId,
    String? employeeName,
    DateTime? date,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    double? hours,
    String? reason,
    OvertimeStatus? status,
    String? approvedBy,
    DateTime? approvedDate,
    DateTime? paidDate,
    double? rate,
    String? comments,
  }) {
    return OvertimeRecord(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      employeeName: employeeName ?? this.employeeName,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      hours: hours ?? this.hours,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      approvedBy: approvedBy ?? this.approvedBy,
      approvedDate: approvedDate ?? this.approvedDate,
      paidDate: paidDate ?? this.paidDate,
      rate: rate ?? this.rate,
      comments: comments ?? this.comments,
    );
  }

  @override
  String toString() {
    return 'OvertimeRecord{id: $id, employeeId: $employeeId, date: $date, hours: $hours, status: $status}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OvertimeRecord && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
