import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as path;

// 📋 REF: API_INTEGRATION_GUIDE.md - API Conventions
// 🔐 Incluir headers de autorización en requests protegidos

class FileService {
  final Dio _dio;

  FileService(this._dio);

  // Configuración de archivos permitidos
  static const List<String> allowedExtensions = [
    'pdf', 'png', 'jpg', 'jpeg', 'doc', 'docx', 'txt'
  ];
  static const int maxFileSize = 10 * 1024 * 1024; // 10 MB

  /// Validar archivo antes de subir
  static String? validateFile(PlatformFile file) {
    // Verificar extensión
    final extension = path.extension(file.name).toLowerCase().replaceAll('.', '');
    if (!allowedExtensions.contains(extension)) {
      return 'Tipo de archivo no permitido. Extensiones permitidas: ${allowedExtensions.join(', ')}';
    }

    // Verificar tamaño
    if (file.size > maxFileSize) {
      return 'El archivo es demasiado grande. Tamaño máximo: ${(maxFileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
    }

    return null; // Archivo válido
  }

  /// Subir archivo para un empleado
  Future<Map<String, dynamic>> uploadEmployeeFile({
    required String employeeId,
    required PlatformFile file,
    String? description,
    String category = 'general',
  }) async {
    try {
      // Validar archivo
      final validationError = validateFile(file);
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
        '/files/employee/$employeeId/files/upload',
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

  /// Obtener lista de archivos de un empleado
  Future<List<Map<String, dynamic>>> getEmployeeFiles(String employeeId) async {
    try {
      final response = await _dio.get('/files/employee/$employeeId/files');
      return List<Map<String, dynamic>>.from(response.data['files']);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Descargar archivo de un empleado
  Future<void> downloadEmployeeFile({
    required String employeeId,
    required String fileId,
    required String savePath,
    Function(int, int)? onProgress,
  }) async {
    try {
      await _dio.download(
        '/files/employee/$employeeId/files/$fileId/download',
        savePath,
        onReceiveProgress: onProgress,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Eliminar archivo de un empleado
  Future<Map<String, dynamic>> deleteEmployeeFile({
    required String employeeId,
    required String fileId,
  }) async {
    try {
      final response = await _dio.delete('/files/employee/$employeeId/files/$fileId');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Actualizar información de un archivo
  Future<Map<String, dynamic>> updateEmployeeFile({
    required String employeeId,
    required String fileId,
    String? description,
    String? category,
  }) async {
    try {
      final formData = FormData.fromMap({
        if (description != null) 'description': description,
        if (category != null) 'category': category,
      });

      final response = await _dio.put(
        '/files/employee/$employeeId/files/$fileId',
        data: formData,
      );

      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Seleccionar archivo del dispositivo
  static Future<PlatformFile?> pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedExtensions,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        
        // Validar archivo seleccionado
        final validationError = validateFile(file);
        if (validationError != null) {
          throw Exception(validationError);
        }

        return file;
      }

      return null;
    } catch (e) {
      throw Exception('Error al seleccionar archivo: $e');
    }
  }

  /// Formatear tamaño de archivo
  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  /// Obtener icono basado en la extensión del archivo
  static String getFileIcon(String filename) {
    final extension = path.extension(filename).toLowerCase();
    switch (extension) {
      case '.pdf':
        return '📄';
      case '.png':
      case '.jpg':
      case '.jpeg':
        return '🖼️';
      case '.doc':
      case '.docx':
        return '📝';
      case '.txt':
        return '📃';
      default:
        return '📁';
    }
  }

  String _handleError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      if (data is Map && data.containsKey('detail')) {
        return data['detail'];
      }
      return 'Error del servidor: ${e.response!.statusCode}';
    }
    return 'Error de conexión: ${e.message}';
  }
}
