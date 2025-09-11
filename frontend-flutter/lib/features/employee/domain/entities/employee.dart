import 'package:equatable/equatable.dart';

/// Employee entity
class Employee extends Equatable {
  const Employee({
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
    this.contractUrl,
    this.emergencyContact,
    this.emergencyPhone,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String employeeId;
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
  final String? contractUrl;
  final String? emergencyContact;
  final String? emergencyPhone;
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [
        id,
        employeeId,
        fullName,
        email,
        phone,
        address,
        position,
        department,
        hireDate,
        salary,
        paymentMethod,
        status,
        contractUrl,
        emergencyContact,
        emergencyPhone,
        createdAt,
        updatedAt,
      ];

  Employee copyWith({
    String? id,
    String? employeeId,
    String? fullName,
    String? email,
    String? phone,
    String? address,
    String? position,
    String? department,
    DateTime? hireDate,
    double? salary,
    String? paymentMethod,
    String? status,
    String? contractUrl,
    String? emergencyContact,
    String? emergencyPhone,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Employee(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      position: position ?? this.position,
      department: department ?? this.department,
      hireDate: hireDate ?? this.hireDate,
      salary: salary ?? this.salary,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      contractUrl: contractUrl ?? this.contractUrl,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      emergencyPhone: emergencyPhone ?? this.emergencyPhone,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}