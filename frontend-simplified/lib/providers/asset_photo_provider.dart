import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import '../services/asset_photo_service.dart';
import '../services/api_service.dart';
import '../models/asset_extensions.dart';

class AssetPhotoProvider with ChangeNotifier {
  final AssetPhotoService _photoService;
  
  List<AssetPhoto> _photos = [];
  bool _isLoading = false;
  String? _error;

  AssetPhotoProvider() : _photoService = AssetPhotoService(ApiService().dio);

  List<AssetPhoto> get photos => _photos;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Cargar fotos de un activo
  Future<void> loadAssetPhotos(String assetId) async {
    _setLoading(true);
    _setError(null);

    try {
      final photosData = await _photoService.getAssetPhotos(assetId);
      _photos = photosData.map((json) => AssetPhoto.fromJson(json)).toList();
      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      notifyListeners();
    }
  }

  /// Subir foto desde archivo seleccionado
  Future<bool> uploadPhotoFromFile({
    required String assetId,
    required PlatformFile file,
    String? description,
    String category = 'general',
  }) async {
    _setError(null);

    try {
      await _photoService.uploadAssetPhoto(
        assetId: assetId,
        file: file,
        description: description,
        category: category,
      );

      // Recargar fotos después de subir
      await loadAssetPhotos(assetId);
      return true;
    } catch (e) {
      _setError(e.toString());
      notifyListeners();
      return false;
    }
  }

  /// Subir foto desde cámara/galería
  Future<bool> uploadPhotoFromCamera({
    required String assetId,
    required XFile file,
    String? description,
    String category = 'general',
  }) async {
    _setError(null);

    try {
      await _photoService.uploadAssetPhotoFromXFile(
        assetId: assetId,
        file: file,
        description: description,
        category: category,
      );

      // Recargar fotos después de subir
      await loadAssetPhotos(assetId);
      return true;
    } catch (e) {
      _setError(e.toString());
      notifyListeners();
      return false;
    }
  }

  /// Eliminar foto
  Future<bool> deletePhoto({
    required String assetId,
    required String photoId,
  }) async {
    _setError(null);

    try {
      await _photoService.deleteAssetPhoto(
        assetId: assetId,
        photoId: photoId,
      );

      // Recargar fotos después de eliminar
      await loadAssetPhotos(assetId);
      return true;
    } catch (e) {
      _setError(e.toString());
      notifyListeners();
      return false;
    }
  }

  /// Actualizar información de foto
  Future<bool> updatePhoto({
    required String assetId,
    required String photoId,
    String? description,
    String? category,
  }) async {
    _setError(null);

    try {
      await _photoService.updateAssetPhoto(
        assetId: assetId,
        photoId: photoId,
        description: description,
        category: category,
      );

      // Recargar fotos después de actualizar
      await loadAssetPhotos(assetId);
      return true;
    } catch (e) {
      _setError(e.toString());
      notifyListeners();
      return false;
    }
  }

  /// Obtener URL de descarga de foto
  String getPhotoDownloadUrl({
    required String assetId,
    required String photoId,
  }) {
    return _photoService.getPhotoDownloadUrl(
      assetId: assetId,
      photoId: photoId,
    );
  }

  /// Obtener URL de miniatura de foto
  String getPhotoThumbnailUrl({
    required String assetId,
    required String photoId,
  }) {
    return _photoService.getPhotoThumbnailUrl(
      assetId: assetId,
      photoId: photoId,
    );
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
