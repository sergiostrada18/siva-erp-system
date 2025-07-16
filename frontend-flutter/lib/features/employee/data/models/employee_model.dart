import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/employee.dart';

part 'employee_model.g.dart';

/// Employee model for data layer
@JsonSerializable()
class EmployeeModel extends Employee {
  const EmployeeModel({
    required super.id,
    required super.employeeId,
    required super.fullName,
    super.email,
    super.phone,
    super.address,
    required super.position,
    required super.department,
    required super.hireDate,
    required super.salary,
    required super.paymentMethod,
    required super.status,
    super.contractUrl,
    super.emergencyContact,
    super.emergencyPhone,
    required super.createdAt,
    required super.updatedAt,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) =>
      _$EmployeeModelFromJson(json);

  Map<String, dynamic> toJson() => _$EmployeeModelToJson(this);

  /// Convert from entity
  factory EmployeeModel.fromEntity(Employee employee) {
    return EmployeeModel(
      id: employee.id,
      employeeId: employee.employeeId,
      fullName: employee.fullName,
      email: employee.email,
      phone: employee.phone,
      address: employee.address,
      position: employee.position,
      department: employee.department,
      hireDate: employee.hireDate,
      salary: employee.salary,
      paymentMethod: employee.paymentMethod,
      status: employee.status,
      contractUrl: employee.contractUrl,
      emergencyContact: employee.emergencyContact,
      emergencyPhone: employee.emergencyPhone,
      createdAt: employee.createdAt,
      updatedAt: employee.updatedAt,
    );
  }

  /// Convert to entity
  Employee toEntity() {
    return Employee(
      id: id,
      employeeId: employeeId,
      fullName: fullName,
      email: email,
      phone: phone,
      address: address,
      position: position,
      department: department,
      hireDate: hireDate,
      salary: salary,
      paymentMethod: paymentMethod,
      status: status,
      contractUrl: contractUrl,
      emergencyContact: emergencyContact,
      emergencyPhone: emergencyPhone,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}