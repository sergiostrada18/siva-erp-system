import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'dart:io';

class AssetPhotoService {
  final Dio _dio;

  AssetPhotoService(this._dio);

  // Configuración de fotos permitidas
  static const List<String> allowedImageExtensions = [
    'jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'
  ];
  static const int maxImageSize = 5 * 1024 * 1024; // 5 MB

  /// Validar foto antes de subir
  static String? validatePhoto(PlatformFile file) {
    // Verificar extensión
    final extension = path.extension(file.name).toLowerCase().replaceAll('.', '');
    if (!allowedImageExtensions.contains(extension)) {
      return 'Tipo de archivo no permitido. Solo se permiten imágenes: ${allowedImageExtensions.join(', ')}';
    }

    // Verificar tamaño
    if (file.size > maxImageSize) {
      return 'La imagen es demasiado grande. Tamaño máximo: ${(maxImageSize / (1024 * 1024)).toStringAsFixed(1)} MB';
    }

    return null; // Archivo válido
  }

  /// Validar foto desde XFile (image_picker)
  static Future<String?> validatePhotoFromXFile(XFile file) async {
    // Verificar extensión
    final extension = path.extension(file.name).toLowerCase().replaceAll('.', '');
    if (!allowedImageExtensions.contains(extension)) {
      return 'Tipo de archivo no permitido. Solo se permiten imágenes: ${allowedImageExtensions.join(', ')}';
    }

    // Verificar tamaño
    final fileSize = await file.length();
    if (fileSize > maxImageSize) {
      return 'La imagen es demasiado grande. Tamaño máximo: ${(maxImageSize / (1024 * 1024)).toStringAsFixed(1)} MB';
    }

    return null; // Archivo válido
  }

  /// Subir foto para un activo
  Future<Map<String, dynamic>> uploadAssetPhoto({
    required String assetId,
    required PlatformFile file,
    String? description,
    String category = 'general',
  }) async {
    try {
      // Validar archivo
      final validationError = validatePhoto(file);
      if (validationError != null) {
        throw Exception(validationError);
      }

      // Crear FormData
      MultipartFile multipartFile;
      if (file.bytes != null) {
        // Para Flutter Web
        multipartFile = MultipartFile.fromBytes(
          file.bytes!,
          filename: file.name,
        );
      } else if (file.path != null) {
        // Para plataformas móviles/desktop
        multipartFile = await MultipartFile.fromFile(
          file.path!,
          filename: file.name,
        );
      } else {
        throw Exception('No se pudo acceder al archivo');
      }

      final formData = FormData.fromMap({
        'file': multipartFile,
        if (description != null) 'description': description,
        'category': category,
      });

      final response = await _dio.post(
        '/inventory/assets/$assetId/photos/upload',
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Subir foto desde XFile (image_picker)
  Future<Map<String, dynamic>> uploadAssetPhotoFromXFile({
    required String assetId,
    required XFile file,
    String? description,
    String category = 'general',
  }) async {
    try {
      // Validar archivo
      final validationError = await validatePhotoFromXFile(file);
      if (validationError != null) {
        throw Exception(validationError);
      }

      // Crear FormData
      MultipartFile multipartFile;
      if (Platform.isAndroid || Platform.isIOS) {
        // Para móviles
        multipartFile = await MultipartFile.fromFile(
          file.path,
          filename: file.name,
        );
      } else {
        // Para web
        final bytes = await file.readAsBytes();
        multipartFile = MultipartFile.fromBytes(
          bytes,
          filename: file.name,
        );
      }

      final formData = FormData.fromMap({
        'file': multipartFile,
        if (description != null) 'description': description,
        'category': category,
      });

      final response = await _dio.post(
        '/inventory/assets/$assetId/photos/upload',
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Obtener lista de fotos de un activo
  Future<List<Map<String, dynamic>>> getAssetPhotos(String assetId) async {
    try {
      final response = await _dio.get('/inventory/assets/$assetId/photos');
      // El backend devuelve directamente la lista de fotos, no un objeto con 'photos'
      return List<Map<String, dynamic>>.from(response.data ?? []);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Eliminar foto de un activo
  Future<void> deleteAssetPhoto({
    required String assetId,
    required String photoId,
  }) async {
    try {
      await _dio.delete('/inventory/assets/$assetId/photos/$photoId');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Actualizar información de foto
  Future<Map<String, dynamic>> updateAssetPhoto({
    required String assetId,
    required String photoId,
    String? description,
    String? category,
  }) async {
    try {
      final response = await _dio.put(
        '/inventory/assets/$assetId/photos/$photoId',
        data: {
          if (description != null) 'description': description,
          if (category != null) 'category': category,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Obtener URL de descarga de foto
  String getPhotoDownloadUrl({
    required String assetId,
    required String photoId,
  }) {
    return '/inventory/assets/$assetId/photos/$photoId/download';
  }

  /// Obtener URL de miniatura de foto
  String getPhotoThumbnailUrl({
    required String assetId,
    required String photoId,
  }) {
    return '/inventory/assets/$assetId/photos/$photoId/thumbnail';
  }

  /// Manejo de errores
  Exception _handleError(DioException e) {
    if (e.response?.statusCode == 413) {
      return Exception('El archivo es demasiado grande');
    }
    
    if (e.response?.statusCode == 415) {
      return Exception('Tipo de archivo no soportado');
    }
    
    if (e.response?.statusCode == 404) {
      return Exception('Activo no encontrado');
    }
    
    if (e.response?.data != null) {
      return Exception(e.response!.data['detail'] ?? 'Error al procesar la solicitud');
    }
    
    return Exception('Error de conexión: ${e.message}');
  }
}
