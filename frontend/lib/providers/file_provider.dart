import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import '../models/employee_file.dart';
import '../services/file_service.dart';
import '../services/api_service.dart';

class FileProvider with ChangeNotifier {
  final FileService _fileService;
  
  List<EmployeeFile> _employeeFiles = [];
  bool _isLoading = false;
  String? _error;

  List<EmployeeFile> get employeeFiles => _employeeFiles;
  bool get isLoading => _isLoading;
  String? get error => _error;

  FileProvider() : _fileService = FileService(ApiService().dio);

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  /// Cargar archivos de un empleado
  Future<void> loadEmployeeFiles(String employeeId) async {
    _setLoading(true);
    _setError(null);

    try {
      final filesData = await _fileService.getEmployeeFiles(employeeId);
      _employeeFiles = filesData.map((json) => EmployeeFile.fromJson(json)).toList();
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  /// Subir archivo para un empleado
  Future<bool> uploadFile({
    required String employeeId,
    required PlatformFile file,
    String? description,
    String category = 'general',
  }) async {
    _setError(null);

    try {
      await _fileService.uploadEmployeeFile(
        employeeId: employeeId,
        file: file,
        description: description,
        category: category,
      );

      // Recargar archivos después de subir
      await loadEmployeeFiles(employeeId);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  /// Eliminar archivo
  Future<bool> deleteFile({
    required String employeeId,
    required String fileId,
  }) async {
    _setError(null);

    try {
      await _fileService.deleteEmployeeFile(
        employeeId: employeeId,
        fileId: fileId,
      );

      // Recargar archivos después de eliminar
      await loadEmployeeFiles(employeeId);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  /// Actualizar información de archivo
  Future<bool> updateFile({
    required String employeeId,
    required String fileId,
    String? description,
    String? category,
  }) async {
    _setError(null);

    try {
      await _fileService.updateEmployeeFile(
        employeeId: employeeId,
        fileId: fileId,
        description: description,
        category: category,
      );

      // Recargar archivos después de actualizar
      await loadEmployeeFiles(employeeId);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  /// Descargar archivo
  Future<bool> downloadFile({
    required String employeeId,
    required String fileId,
    required String savePath,
    Function(int, int)? onProgress,
  }) async {
    _setError(null);

    try {
      await _fileService.downloadEmployeeFile(
        employeeId: employeeId,
        fileId: fileId,
        savePath: savePath,
        onProgress: onProgress,
      );
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  /// Seleccionar archivo del dispositivo
  Future<PlatformFile?> pickFile() async {
    try {
      return await FileService.pickFile();
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  /// Limpiar errores
  void clearError() {
    _setError(null);
  }

  /// Obtener archivos por categoría
  List<EmployeeFile> getFilesByCategory(String category) {
    return _employeeFiles.where((file) => file.category == category).toList();
  }

  /// Obtener categorías disponibles
  List<String> getAvailableCategories() {
    final categories = _employeeFiles.map((file) => file.category).toSet().toList();
    categories.sort();
    return categories;
  }
}
