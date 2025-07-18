import 'package:flutter/foundation.dart';
import '../models/consumable.dart';
import '../services/api_service.dart';

class InventoryProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Consumable> _consumables = [];
  bool _isLoading = false;
  String? _error;

  List<Consumable> get consumables => _consumables;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Consumable> get lowStockItems => 
      _consumables.where((item) => item.isLowStock).toList();
  
  List<Consumable> get outOfStockItems => 
      _consumables.where((item) => item.isOutOfStock).toList();

  Future<void> fetchConsumables() async {
    _setLoading(true);
    _setError(null);

    try {
      final response = await _apiService.getConsumables();
      _consumables = response.map((json) => Consumable.fromJson(json)).toList();
      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<Consumable?> getConsumable(String consumableId) async {
    try {
      final response = await _apiService.getConsumable(consumableId);
      return Consumable.fromJson(response);
    } catch (e) {
      _setError(e.toString());
      notifyListeners();
      return null;
    }
  }

  Future<bool> createConsumable(Consumable consumable) async {
    try {
      final consumableData = consumable.toJson();
      await _apiService.createConsumable(consumableData);
      await fetchConsumables(); // Refresh the list
      return true;
    } catch (e) {
      _setError(e.toString());
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateStock(String consumableId, int newStock, String reason) async {
    try {
      await _apiService.updateConsumableStock(consumableId, newStock, reason);
      await fetchConsumables(); // Refresh the list
      return true;
    } catch (e) {
      _setError(e.toString());
      notifyListeners();
      return false;
    }
  }

  List<Consumable> filterConsumables(String query) {
    if (query.isEmpty) {
      return _consumables;
    }
    
    return _consumables.where((consumable) {
      return consumable.name.toLowerCase().contains(query.toLowerCase()) ||
             consumable.itemCode.toLowerCase().contains(query.toLowerCase()) ||
             consumable.category.toLowerCase().contains(query.toLowerCase()) ||
             (consumable.supplier?.toLowerCase().contains(query.toLowerCase()) ?? false);
    }).toList();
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
