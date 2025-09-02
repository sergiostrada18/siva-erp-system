import 'package:flutter/material.dart';

class AuditProvider extends ChangeNotifier {
  List<dynamic> _logs = [];
  bool _isLoading = false;
  String? _error;

  List<dynamic> get logs => _logs;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadLogs() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      // Simulación de datos
      await Future.delayed(const Duration(seconds: 1));
      _logs = [
        {'id': 1, 'action': 'Login', 'user': 'admin', 'timestamp': DateTime.now().toString()},
        {'id': 2, 'action': 'Create Asset', 'user': 'user1', 'timestamp': DateTime.now().toString()},
      ];
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
