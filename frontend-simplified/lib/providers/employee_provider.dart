import 'package:flutter/foundation.dart';
import '../models/employee.dart';
import '../services/api_service.dart';

class EmployeeProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Employee> _employees = [];
  Employee? _selectedEmployee;
  bool _isLoading = false;
  String? _error;

  List<Employee> get employees => _employees;
  Employee? get selectedEmployee => _selectedEmployee;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchEmployees({int skip = 0, int limit = 100}) async {
    _setLoading(true);
    _setError(null);

    try {
      final response = await _apiService.getEmployees(skip: skip, limit: limit);
      _employees = response.map((json) => Employee.fromJson(json)).toList();
      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<void> fetchEmployee(String employeeId) async {
    _setLoading(true);
    _setError(null);

    try {
      final response = await _apiService.getEmployee(employeeId);
      _selectedEmployee = Employee.fromJson(response);
      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<bool> createEmployee(Employee employee) async {
    _setLoading(true);
    _setError(null);

    try {
      await _apiService.createEmployee(employee.toJson());
      await fetchEmployees(); // Refresh the list
      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateEmployee(String employeeId, Employee employee) async {
    _setLoading(true);
    _setError(null);

    try {
      await _apiService.updateEmployee(employeeId, employee.toJson());
      await fetchEmployees(); // Refresh the list
      // Update selected employee if it's the one being updated
      if (_selectedEmployee?.id == employeeId) {
        _selectedEmployee = employee;
      }
      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteEmployee(String employeeId) async {
    _setLoading(true);
    _setError(null);

    try {
      await _apiService.deleteEmployee(employeeId);
      await fetchEmployees(); // Refresh the list
      // Clear selection if deleted employee was selected
      if (_selectedEmployee?.id == employeeId) {
        _selectedEmployee = null;
      }
      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      notifyListeners();
      return false;
    }
  }

  void selectEmployee(Employee employee) {
    _selectedEmployee = employee;
    notifyListeners();
  }

  void clearSelection() {
    _selectedEmployee = null;
    notifyListeners();
  }

  List<Employee> filterEmployees(String query) {
    if (query.isEmpty) return _employees;
    
    return _employees.where((employee) {
      return employee.fullName.toLowerCase().contains(query.toLowerCase()) ||
             employee.employeeId.toLowerCase().contains(query.toLowerCase()) ||
             employee.department.toLowerCase().contains(query.toLowerCase()) ||
             employee.position.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  List<Employee> getEmployeesByDepartment(String department) {
    return _employees.where((employee) => employee.department == department).toList();
  }

  List<Employee> getEmployeesByStatus(String status) {
    return _employees.where((employee) => employee.status == status).toList();
  }

  Future<Employee?> getEmployee(String employeeId) async {
    _setError(null);
    
    try {
      final response = await _apiService.getEmployee(employeeId);
      return Employee.fromJson(response);
    } catch (e) {
      _setError(e.toString());
      notifyListeners();
      return null;
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
  }

  void _setError(String? error) {
    _error = error;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
