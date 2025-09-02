import 'package:flutter/foundation.dart';
import '../models/asset.dart';
import '../services/api_service.dart';

class AssetProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Asset> _assets = [];
  Asset? _currentAsset;
  bool _isLoading = false;
  String? _error;

  List<Asset> get assets => _assets;
  Asset? get currentAsset => _currentAsset;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Asset> get availableAssets {
    return _assets.where((asset) => asset.status == 'disponible').toList();
  }

  Future<void> fetchAssets() async {
    _setLoading(true);
    _setError(null);

    try {
      // Obtener todos los activos sin límite
      final response = await _apiService.getAssets(skip: 0, limit: 1000);
      _assets = response.map((json) => Asset.fromJson(json)).toList();
      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<void> refreshAssets() async {
    await fetchAssets();
  }

  Future<Asset?> getAsset(String assetId) async {
    try {
      final response = await _apiService.getAsset(assetId);
      if (response == null) {
        return null;
      }
      return Asset.fromJson(response);
    } catch (e) {
      _setError(e.toString());
      notifyListeners();
      return null;
    }
  }

  Future<void> fetchAssetById(String assetId) async {
    _setLoading(true);
    _setError(null);

    try {
      final response = await _apiService.getAsset(assetId);
      if (response != null) {
        _currentAsset = Asset.fromJson(response);
      } else {
        _currentAsset = null;
        _setError('Activo no encontrado');
      }
      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<bool> createAsset(Asset asset) async {
    try {
      final assetData = asset.toJson();
      await _apiService.createAsset(assetData);
      await fetchAssets(); // Refresh the list
      return true;
    } catch (e) {
      _setError(e.toString());
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateAsset(Asset asset) async {
    try {
      final assetData = asset.toJson();
      await _apiService.updateAsset(asset.id, assetData);
      await fetchAssets(); // Refresh the list
      return true;
    } catch (e) {
      _setError(e.toString());
      notifyListeners();
      return false;
    }
  }

  List<Asset> filterAssets(String query) {
    if (query.isEmpty) {
      return _assets;
    }
    
    return _assets.where((asset) {
      return asset.name.toLowerCase().contains(query.toLowerCase()) ||
             asset.assetCode.toLowerCase().contains(query.toLowerCase()) ||
             asset.assetType.toLowerCase().contains(query.toLowerCase()) ||
             (asset.brand?.toLowerCase().contains(query.toLowerCase()) ?? false) ||
             (asset.location?.toLowerCase().contains(query.toLowerCase()) ?? false);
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
