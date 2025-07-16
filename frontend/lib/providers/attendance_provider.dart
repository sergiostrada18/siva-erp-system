import 'package:flutter/foundation.dart';
import '../models/attendance.dart';
import '../services/api_service.dart';

class AttendanceProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Attendance> _attendances = [];
  bool _isLoading = false;
  String? _error;
  DateTime _selectedDate = DateTime.now();

  List<Attendance> get attendances => _attendances;
  bool get isLoading => _isLoading;
  String? get error => _error;
  DateTime get selectedDate => _selectedDate;

  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  Future<void> fetchAttendance({
    String? employeeId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final response = await _apiService.getAttendance(
        employeeId: employeeId,
        startDate: startDate,
        endDate: endDate,
      );
      _attendances = response.map((json) => Attendance.fromJson(json)).toList();
      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<bool> recordAttendance(String employeeId, String status, {String? notes}) async {
    try {
      await _apiService.recordAttendance(employeeId, status, notes: notes);
      await fetchAttendance(); // Refresh the list
      return true;
    } catch (e) {
      _setError(e.toString());
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateAttendance(String attendanceId, Map<String, dynamic> updates) async {
    try {
      await _apiService.updateAttendance(attendanceId, updates);
      await fetchAttendance(); // Refresh the list
      return true;
    } catch (e) {
      _setError(e.toString());
      notifyListeners();
      return false;
    }
  }

  List<Attendance> getAttendanceForDate(DateTime date) {
    return _attendances.where((attendance) {
      return attendance.date.year == date.year &&
             attendance.date.month == date.month &&
             attendance.date.day == date.day;
    }).toList();
  }

  List<Attendance> getAttendanceForEmployee(String employeeId) {
    return _attendances.where((attendance) => attendance.employeeId == employeeId).toList();
  }

  Map<String, int> getAttendanceStats() {
    final today = DateTime.now();
    final thisWeek = _attendances.where((attendance) {
      final diff = today.difference(attendance.date).inDays;
      return diff >= 0 && diff < 7;
    }).toList();

    return {
      'present': thisWeek.where((a) => a.isPresent).length,
      'absent': thisWeek.where((a) => a.isAbsent).length,
      'late': thisWeek.where((a) => a.isLate).length,
      'onLeave': thisWeek.where((a) => a.isOnLeave).length,
    };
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
