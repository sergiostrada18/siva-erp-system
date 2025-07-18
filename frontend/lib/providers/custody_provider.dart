import 'package:flutter/foundation.dart';
import '../models/custody.dart';
import '../services/api_service.dart';

class CustodyProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Custody> _custodyRecords = [];
  bool _isLoading = false;
  String? _error;
  
  List<Custody> get custodyRecords => _custodyRecords;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchCustodyRecords({
    int skip = 0,
    int limit = 100,
    String? employeeId,
    String? status,
  }) async {
    _setLoading(true);
    _setError(null);
    
    try {
      print('🔍 Fetching custody records with params: skip=$skip, limit=$limit, employeeId=$employeeId, status=$status');
      final response = await _apiService.getCustodyRecords(
        skip: skip,
        limit: limit,
        employeeId: employeeId,
        status: status,
      );
      
      print('📊 Received ${response.length} custody records');
      _custodyRecords = response.map((json) => Custody.fromJson(json)).toList();
      print('✅ Parsed ${_custodyRecords.length} custody objects');
      _setLoading(false);
      notifyListeners();
    } catch (e) {
      print('❌ Error fetching custody records: $e');
      _setError(e.toString());
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<bool> createCustody({
    required String employeeId,
    required List<String> assetCodes,
    String? custodyType,
    DateTime? expectedReturnDate,
    String? assignmentCondition,
    String? notes,
  }) async {
    _setError(null);
    
    try {
      await _apiService.createCustody(
        employeeId: employeeId,
        assetCodes: assetCodes,
        custodyType: custodyType,
        expectedReturnDate: expectedReturnDate,
        assignmentCondition: assignmentCondition,
        notes: notes,
      );
      
      // Recargar la lista de resguardos
      await fetchCustodyRecords();
      return true;
    } catch (e) {
      _setError(e.toString());
      notifyListeners();
      return false;
    }
  }

  Future<bool> returnCustody({
    required String custodyId,
    String? returnCondition,
    String? returnNotes,
  }) async {
    _setError(null);
    
    try {
      await _apiService.returnCustody(
        custodyId: custodyId,
        returnCondition: returnCondition,
        returnNotes: returnNotes,
      );
      
      // Recargar la lista de resguardos
      await fetchCustodyRecords();
      return true;
    } catch (e) {
      _setError(e.toString());
      notifyListeners();
      return false;
    }
  }

  Future<bool> partialReturnCustody({
    required String custodyId,
    required List<String> returnedAssetIds,
    String? notes,
  }) async {
    _setError(null);
    
    try {
      await _apiService.partialReturnCustody(
        custodyId: custodyId,
        returnedAssetIds: returnedAssetIds,
        notes: notes,
      );
      
      // Recargar la lista de resguardos
      await fetchCustodyRecords();
      return true;
    } catch (e) {
      _setError(e.toString());
      notifyListeners();
      return false;
    }
  }

  Future<List<Custody>> getEmployeeCustody({
    required String employeeId,
    bool includeHistory = false,
  }) async {
    try {
      print('🔍 Getting employee custody: employeeId=$employeeId, includeHistory=$includeHistory');
      final response = await _apiService.getEmployeeCustody(
        employeeId: employeeId,
        includeHistory: includeHistory,
      );
      
      print('📊 Received ${response.length} employee custody records');
      final custodyList = response.map((json) => Custody.fromJson(json)).toList();
      print('✅ Parsed ${custodyList.length} employee custody objects');
      return custodyList;
    } catch (e) {
      print('❌ Error getting employee custody: $e');
      _setError(e.toString());
      notifyListeners();
      return [];
    }
  }

  Future<Map<String, dynamic>?> getCustodyReceipt(String custodyId) async {
    try {
      return await _apiService.getCustodyReceipt(custodyId);
    } catch (e) {
      _setError(e.toString());
      notifyListeners();
      return null;
    }
  }

  Future<Custody?> getCustodyDetails(String custodyId) async {
    _setError(null);
    
    try {
      final response = await _apiService.getCustodyDetails(custodyId);
      return Custody.fromJson(response);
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

  // Filtros útiles
  List<Custody> get activeCustodies => _custodyRecords.where((c) => c.isActive).toList();
  List<Custody> get returnedCustodies => _custodyRecords.where((c) => c.isReturned).toList();
  List<Custody> get overdueCustodies => _custodyRecords.where((c) => c.isOverdue).toList();
}
