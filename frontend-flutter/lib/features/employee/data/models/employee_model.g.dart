// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'employee_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EmployeeModel _$EmployeeModelFromJson(Map<String, dynamic> json) => EmployeeModel(
      id: json['_id'] as String? ?? json['id'] as String,
      employeeId: json['employee_id'] as String,
      fullName: json['full_name'] as String,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      address: json['address'] as String?,
      position: json['position'] as String,
      department: json['department'] as String,
      hireDate: DateTime.parse(json['hire_date'] as String),
      salary: (json['salary'] as num).toDouble(),
      paymentMethod: json['payment_method'] as String,
      status: json['status'] as String,
      contractUrl: json['contract_url'] as String?,
      emergencyContact: json['emergency_contact'] as String?,
      emergencyPhone: json['emergency_phone'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$EmployeeModelToJson(EmployeeModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'employee_id': instance.employeeId,
      'full_name': instance.fullName,
      'email': instance.email,
      'phone': instance.phone,
      'address': instance.address,
      'position': instance.position,
      'department': instance.department,
      'hire_date': instance.hireDate.toIso8601String(),
      'salary': instance.salary,
      'payment_method': instance.paymentMethod,
      'status': instance.status,
      'contract_url': instance.contractUrl,
      'emergency_contact': instance.emergencyContact,
      'emergency_phone': instance.emergencyPhone,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };