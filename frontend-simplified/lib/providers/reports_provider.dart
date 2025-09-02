import 'package:flutter/material.dart';

class ReportsProvider extends ChangeNotifier {
  List<dynamic> _reports = [];
  bool _isLoading = false;
  String? _error;

  List<dynamic> get reports => _reports;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadReports() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      // Simulación de datos
      await Future.delayed(const Duration(seconds: 1));
      _reports = [
        {'id': 1, 'name': 'Reporte Mensual', 'type': 'Financiero'},
        {'id': 2, 'name': 'Reporte de Activos', 'type': 'Inventario'},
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
