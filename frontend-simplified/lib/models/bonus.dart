import 'package:flutter/material.dart';

enum BonusType {
  performance,
  productivity,
  attendance,
  achievement,
  holiday,
  other,
}

enum BonusStatus {
  pending,
  approved,
  paid,
  rejected,
}

// 📋 REF: API_INTEGRATION_GUIDE.md - Frontend Models & ID Mapping
// ⚠️  CRÍTICO: Mapear _id a id, NO usar códigos de entidad para navegación

class Bonus {
  final int? id;
  final int employeeId;
  final String employeeName;
  final BonusType type;
  final double amount;
  final DateTime date;
  final String reason;
  final BonusStatus status;
  final String? approvedBy;
  final DateTime? approvedDate;
  final DateTime? paidDate;
  final String? comments;

  Bonus({
    this.id,
    required this.employeeId,
    required this.employeeName,
    required this.type,
    required this.amount,
    required this.date,
    required this.reason,
    this.status = BonusStatus.pending,
    this.approvedBy,
    this.approvedDate,
    this.paidDate,
    this.comments,
  });

  factory Bonus.fromJson(Map<String, dynamic> json) {
    return Bonus(
      id: json['id'],
      employeeId: json['employee_id'],
      employeeName: json['employee_name'] ?? '',
      type: _parseType(json['type']),
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date']),
      reason: json['reason'] ?? '',
      status: _parseStatus(json['status']),
      approvedBy: json['approved_by'],
      approvedDate: json['approved_date'] != null 
          ? DateTime.parse(json['approved_date']) 
          : null,
      paidDate: json['paid_date'] != null 
          ? DateTime.parse(json['paid_date']) 
          : null,
      comments: json['comments'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'employee_id': employeeId,
      'employee_name': employeeName,
      'type': _typeToString(type),
      'amount': amount,
      'date': date.toIso8601String(),
      'reason': reason,
      'status': _statusToString(status),
      'approved_by': approvedBy,
      'approved_date': approvedDate?.toIso8601String(),
      'paid_date': paidDate?.toIso8601String(),
      'comments': comments,
    };
  }

  static BonusType _parseType(String? type) {
    switch (type?.toLowerCase()) {
      case 'performance':
        return BonusType.performance;
      case 'productivity':
        return BonusType.productivity;
      case 'attendance':
        return BonusType.attendance;
      case 'achievement':
        return BonusType.achievement;
      case 'holiday':
        return BonusType.holiday;
      default:
        return BonusType.other;
    }
  }

  static BonusStatus _parseStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return BonusStatus.pending;
      case 'approved':
        return BonusStatus.approved;
      case 'paid':
        return BonusStatus.paid;
      case 'rejected':
        return BonusStatus.rejected;
      default:
        return BonusStatus.pending;
    }
  }

  static String _typeToString(BonusType type) {
    switch (type) {
      case BonusType.performance:
        return 'performance';
      case BonusType.productivity:
        return 'productivity';
      case BonusType.attendance:
        return 'attendance';
      case BonusType.achievement:
        return 'achievement';
      case BonusType.holiday:
        return 'holiday';
      case BonusType.other:
        return 'other';
    }
  }

  static String _statusToString(BonusStatus status) {
    switch (status) {
      case BonusStatus.pending:
        return 'pending';
      case BonusStatus.approved:
        return 'approved';
      case BonusStatus.paid:
        return 'paid';
      case BonusStatus.rejected:
        return 'rejected';
    }
  }

  // Métodos de conveniencia
  String get typeDisplayName {
    switch (type) {
      case BonusType.performance:
        return 'Por Desempeño';
      case BonusType.productivity:
        return 'Por Productividad';
      case BonusType.attendance:
        return 'Por Asistencia';
      case BonusType.achievement:
        return 'Por Logros';
      case BonusType.holiday:
        return 'Aguinaldo';
      case BonusType.other:
        return 'Otra';
    }
  }

  String get statusDisplayName {
    switch (status) {
      case BonusStatus.pending:
        return 'Pendiente';
      case BonusStatus.approved:
        return 'Aprobada';
      case BonusStatus.paid:
        return 'Pagada';
      case BonusStatus.rejected:
        return 'Rechazada';
    }
  }

  Color get statusColor {
    switch (status) {
      case BonusStatus.pending:
        return Colors.orange;
      case BonusStatus.approved:
        return Colors.blue;
      case BonusStatus.paid:
        return Colors.green;
      case BonusStatus.rejected:
        return Colors.red;
    }
  }

  Color get typeColor {
    switch (type) {
      case BonusType.performance:
        return Colors.purple;
      case BonusType.productivity:
        return Colors.indigo;
      case BonusType.attendance:
        return Colors.teal;
      case BonusType.achievement:
        return Colors.amber;
      case BonusType.holiday:
        return Colors.red;
      case BonusType.other:
        return Colors.grey;
    }
  }

  IconData get typeIcon {
    switch (type) {
      case BonusType.performance:
        return Icons.trending_up;
      case BonusType.productivity:
        return Icons.speed;
      case BonusType.attendance:
        return Icons.access_time;
      case BonusType.achievement:
        return Icons.emoji_events;
      case BonusType.holiday:
        return Icons.card_giftcard;
      case BonusType.other:
        return Icons.star;
    }
  }

  bool get canBeApproved => status == BonusStatus.pending;
  bool get canBePaid => status == BonusStatus.approved;
  bool get canBeEdited => status == BonusStatus.pending;

  Bonus copyWith({
    int? id,
    int? employeeId,
    String? employeeName,
    BonusType? type,
    double? amount,
    DateTime? date,
    String? reason,
    BonusStatus? status,
    String? approvedBy,
    DateTime? approvedDate,
    DateTime? paidDate,
    String? comments,
  }) {
    return Bonus(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      employeeName: employeeName ?? this.employeeName,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      approvedBy: approvedBy ?? this.approvedBy,
      approvedDate: approvedDate ?? this.approvedDate,
      paidDate: paidDate ?? this.paidDate,
      comments: comments ?? this.comments,
    );
  }

  @override
  String toString() {
    return 'Bonus{id: $id, employeeId: $employeeId, type: $type, amount: $amount, status: $status}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Bonus && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
