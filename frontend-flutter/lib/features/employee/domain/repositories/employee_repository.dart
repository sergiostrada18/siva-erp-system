import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/employee.dart';

/// Employee repository interface
abstract class EmployeeRepository {
  /// Get all employees
  Future<Either<Failure, List<Employee>>> getEmployees({
    int page = 1,
    int limit = 20,
    String? search,
    String? department,
    String? status,
  });

  /// Get employee by ID
  Future<Either<Failure, Employee>> getEmployeeById(String id);

  /// Create new employee
  Future<Either<Failure, Employee>> createEmployee(Employee employee);

  /// Update employee
  Future<Either<Failure, Employee>> updateEmployee(Employee employee);

  /// Delete employee
  Future<Either<Failure, void>> deleteEmployee(String id);

  /// Get employee statistics
  Future<Either<Failure, Map<String, dynamic>>> getEmployeeStats();
}