import 'package:flutter/material.dart';
import '../models/it_asset.dart';
import '../models/it_ticket.dart';
import '../models/it_consumable.dart';
import '../services/it_service.dart';

class ITProvider with ChangeNotifier {
  // Loading states
  bool _isLoading = false;
  bool _isLoadingAssets = false;
  bool _isLoadingTickets = false;
  bool _isLoadingConsumables = false;
  
  // Error states
  String? _errorMessage;
  
  // Data
  List<ITAsset> _assets = [];
  List<ITTicket> _tickets = [];
  List<ITConsumable> _consumables = [];
  
  // Dashboard data
  Map<String, dynamic> _dashboardData = {};
  
  // Getters
  bool get isLoading => _isLoading;
  bool get isLoadingAssets => _isLoadingAssets;
  bool get isLoadingTickets => _isLoadingTickets;
  bool get isLoadingConsumables => _isLoadingConsumables;
  
  String? get errorMessage => _errorMessage;
  
  List<ITAsset> get assets => _assets;
  List<ITTicket> get tickets => _tickets;
  List<ITConsumable> get consumables => _consumables;
  
  Map<String, dynamic> get dashboardData => _dashboardData;
  
  // Assets methods
  Future<void> loadAssets() async {
    _isLoadingAssets = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      _assets = await ITService.getAssets();
    } catch (e) {
      _errorMessage = 'Error al cargar activos: ${e.toString()}';
    } finally {
      _isLoadingAssets = false;
      notifyListeners();
    }
  }
  
  Future<void> createAsset(ITAsset asset) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      final newAsset = await ITService.createAsset(asset.toJson());
      _assets.add(newAsset);
    } catch (e) {
      _errorMessage = 'Error al crear activo: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> updateAsset(String id, ITAsset asset) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      final updatedAsset = await ITService.updateAsset(id, asset.toJson());
      final index = _assets.indexWhere((a) => a.id == id);
      if (index != -1) {
        _assets[index] = updatedAsset;
      }
    } catch (e) {
      _errorMessage = 'Error al actualizar activo: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> deleteAsset(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      await ITService.deleteAsset(id);
      _assets.removeWhere((a) => a.id == id);
    } catch (e) {
      _errorMessage = 'Error al eliminar activo: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Tickets methods
  Future<void> loadTickets() async {
    _isLoadingTickets = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      _tickets = await ITService.getTickets();
    } catch (e) {
      _errorMessage = 'Error al cargar tickets: ${e.toString()}';
    } finally {
      _isLoadingTickets = false;
      notifyListeners();
    }
  }
  
  Future<void> createTicket(ITTicket ticket) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      final newTicket = await ITService.createTicket(ticket.toJson());
      _tickets.add(newTicket);
    } catch (e) {
      _errorMessage = 'Error al crear ticket: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> updateTicket(String id, ITTicket ticket) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      final updatedTicket = await ITService.updateTicket(id, ticket.toJson());
      final index = _tickets.indexWhere((t) => t.id == id);
      if (index != -1) {
        _tickets[index] = updatedTicket;
      }
    } catch (e) {
      _errorMessage = 'Error al actualizar ticket: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Consumables methods
  Future<void> loadConsumables() async {
    _isLoadingConsumables = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      _consumables = await ITService.getConsumables();
    } catch (e) {
      _errorMessage = 'Error al cargar consumibles: ${e.toString()}';
    } finally {
      _isLoadingConsumables = false;
      notifyListeners();
    }
  }
  
  Future<void> createConsumable(ITConsumable consumable) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      final newConsumable = await ITService.createConsumable(consumable.toJson());
      _consumables.add(newConsumable);
    } catch (e) {
      _errorMessage = 'Error al crear consumible: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> updateConsumable(String id, ITConsumable consumable) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      final updatedConsumable = await ITService.updateConsumable(id, consumable.toJson());
      final index = _consumables.indexWhere((c) => c.id == id);
      if (index != -1) {
        _consumables[index] = updatedConsumable;
      }
    } catch (e) {
      _errorMessage = 'Error al actualizar consumible: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Dashboard methods
  Future<void> loadDashboardData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      _dashboardData = await ITService.getDashboardData();
    } catch (e) {
      _errorMessage = 'Error al cargar datos del dashboard: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Utility methods
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
  
  void reset() {
    _assets = [];
    _tickets = [];
    _consumables = [];
    _dashboardData = {};
    _errorMessage = null;
    _isLoading = false;
    _isLoadingAssets = false;
    _isLoadingTickets = false;
    _isLoadingConsumables = false;
    notifyListeners();
  }
}
