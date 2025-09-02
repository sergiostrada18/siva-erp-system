import 'package:dio/dio.dart';
import '../error/exceptions.dart';

/// Cliente HTTP centralizado para todas las comunicaciones con la API
/// Maneja autenticación, headers, timeouts y manejo de errores
class ApiClient {
  final Dio _dio;
  static const String baseUrl = 'http://localhost:8000/api/v1';

  ApiClient(this._dio) {
    _setupInterceptors();
  }

  void _setupInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Agregar headers comunes
          options.headers.addAll({
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          });
          handler.next(options);
        },
        onResponse: (response, handler) {
          // Log de respuestas exitosas en debug
          print('✅ ${response.requestOptions.method} ${response.requestOptions.path} - ${response.statusCode}');
          handler.next(response);
        },
        onError: (error, handler) {
          // Log de errores
          print('❌ ${error.requestOptions.method} ${error.requestOptions.path} - ${error.response?.statusCode}');
          print('Error: ${error.message}');
          handler.next(error);
        },
      ),
    );
  }

  // ============================================================================
  // Métodos HTTP genéricos
  // ============================================================================

  /// GET request
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// POST request
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// PUT request
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// PATCH request
  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// DELETE request
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  // ============================================================================
  // Task Management API endpoints
  // ============================================================================

  /// Obtener todas las tareas
  Future<Response> getTasks({
    String? status,
    String? priority,
    String? assignedTo,
    int? page,
    int? limit,
  }) async {
    return await get(
      '/tasks',
      queryParameters: {
        if (status != null) 'status': status,
        if (priority != null) 'priority': priority,
        if (assignedTo != null) 'assigned_to': assignedTo,
        if (page != null) 'page': page,
        if (limit != null) 'limit': limit,
      },
    );
  }

  /// Obtener tarea por ID
  Future<Response> getTask(String taskId) async {
    return await get('/tasks/$taskId');
  }

  /// Crear nueva tarea
  Future<Response> createTask(Map<String, dynamic> taskData) async {
    return await post('/tasks', data: taskData);
  }

  /// Actualizar tarea
  Future<Response> updateTask(String taskId, Map<String, dynamic> taskData) async {
    return await put('/tasks/$taskId', data: taskData);
  }

  /// Eliminar tarea
  Future<Response> deleteTask(String taskId) async {
    return await delete('/tasks/$taskId');
  }

  /// Completar tarea
  Future<Response> completeTask(String taskId) async {
    return await patch('/tasks/$taskId/complete');
  }

  /// Escalar tarea
  Future<Response> escalateTask(String taskId, Map<String, dynamic> escalationData) async {
    return await patch('/tasks/$taskId/escalate', data: escalationData);
  }

  /// Aprobar tarea
  Future<Response> approveTask(String taskId, Map<String, dynamic> approvalData) async {
    return await patch('/tasks/$taskId/approve', data: approvalData);
  }

  // ============================================================================
  // HSE (Health, Safety & Environment) API endpoints
  // ============================================================================

  /// Obtener incidentes de seguridad
  Future<Response> getSafetyIncidents({
    String? status,
    String? severity,
    int? page,
    int? limit,
  }) async {
    return await get(
      '/hse/safety-incidents',
      queryParameters: {
        if (status != null) 'status': status,
        if (severity != null) 'severity': severity,
        if (page != null) 'page': page,
        if (limit != null) 'limit': limit,
      },
    );
  }

  /// Crear incidente de seguridad
  Future<Response> createSafetyIncident(Map<String, dynamic> incidentData) async {
    return await post('/hse/safety-incidents', data: incidentData);
  }

  /// Actualizar incidente de seguridad
  Future<Response> updateSafetyIncident(String incidentId, Map<String, dynamic> incidentData) async {
    return await put('/hse/safety-incidents/$incidentId', data: incidentData);
  }

  /// Obtener asignaciones de EPP
  Future<Response> getPPEAssignments({
    String? status,
    String? employeeId,
    int? page,
    int? limit,
  }) async {
    return await get(
      '/hse/ppe-assignments',
      queryParameters: {
        if (status != null) 'status': status,
        if (employeeId != null) 'employee_id': employeeId,
        if (page != null) 'page': page,
        if (limit != null) 'limit': limit,
      },
    );
  }

  /// Crear asignación de EPP
  Future<Response> createPPEAssignment(Map<String, dynamic> assignmentData) async {
    return await post('/hse/ppe-assignments', data: assignmentData);
  }

  /// Actualizar asignación de EPP
  Future<Response> updatePPEAssignment(String assignmentId, Map<String, dynamic> assignmentData) async {
    return await put('/hse/ppe-assignments/$assignmentId', data: assignmentData);
  }

  // ============================================================================
  // Dashboard API endpoints
  // ============================================================================

  /// Obtener datos del dashboard
  Future<Response> getDashboardData() async {
    return await get('/dashboard');
  }

  /// Obtener métricas KPI
  Future<Response> getKPIMetrics({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    return await get(
      '/dashboard/kpis',
      queryParameters: {
        if (startDate != null) 'start_date': startDate.toIso8601String(),
        if (endDate != null) 'end_date': endDate.toIso8601String(),
      },
    );
  }

  // ============================================================================
  // Authentication API endpoints
  // ============================================================================

  /// Login de usuario
  Future<Response> login(String username, String password) async {
    return await post('/auth/login', data: {
      'username': username,
      'password': password,
    });
  }

  /// Refresh token
  Future<Response> refreshToken(String refreshToken) async {
    return await post('/auth/refresh', data: {
      'refresh_token': refreshToken,
    });
  }

  /// Logout
  Future<Response> logout() async {
    return await post('/auth/logout');
  }

  // ============================================================================
  // Health check
  // ============================================================================

  /// Verificar salud de la API
  Future<bool> healthCheck() async {
    try {
      final response = await get('/health');
      return response.statusCode == 200;
    } catch (e) {
      print('Health check failed: $e');
      return false;
    }
  }

  // ============================================================================
  // Error handling
  // ============================================================================

  Exception _handleDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkException(message: 'Connection timeout. Please check your internet connection.');
      
      case DioExceptionType.connectionError:
        return NetworkException(message: 'Unable to connect to server. Please check your internet connection.');
      
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final message = _getErrorMessage(e.response?.data);
        
        switch (statusCode) {
          case 400:
            return BadRequestException(message: message);
          case 401:
            return UnauthorizedException(message: 'Authentication required. Please login again.');
          case 403:
            return ForbiddenException(message: 'Access denied. You don\'t have permission for this action.');
          case 404:
            return NotFoundException(message: 'Resource not found.');
          case 422:
            return ValidationException(message: message);
          case 500:
            return ServerException(message: 'Internal server error. Please try again later.');
          default:
            return ServerException(message: 'Server error: $statusCode - $message');
        }
      
      case DioExceptionType.cancel:
        return NetworkException(message: 'Request cancelled.');
      
      case DioExceptionType.unknown:
      default:
        return NetworkException(message: 'An unexpected error occurred: ${e.message}');
    }
  }

  String _getErrorMessage(dynamic responseData) {
    if (responseData is Map<String, dynamic>) {
      return responseData['message'] ?? 
             responseData['detail'] ?? 
             responseData['error'] ?? 
             'Unknown error occurred';
    }
    return responseData?.toString() ?? 'Unknown error occurred';
  }

  // ============================================================================
  // File upload
  // ============================================================================

  /// Subir archivo
  Future<Response> uploadFile(
    String path,
    String filePath, {
    String? fileName,
    Map<String, dynamic>? extraData,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath, filename: fileName),
      if (extraData != null) ...extraData,
    });

    return await post(path, data: formData);
  }

  /// Subir múltiples archivos
  Future<Response> uploadFiles(
    String path,
    List<String> filePaths, {
    Map<String, dynamic>? extraData,
  }) async {
    final formData = FormData.fromMap({
      'files': filePaths.map((filePath) => MultipartFile.fromFileSync(filePath)).toList(),
      if (extraData != null) ...extraData,
    });

    return await post(path, data: formData);
  }
}
