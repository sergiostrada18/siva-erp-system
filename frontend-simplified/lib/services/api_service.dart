import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../core/config/environment_config.dart';

// 📋 REF: API_INTEGRATION_GUIDE.md - API Conventions
// 🔐 Incluir headers de autorización en requests protegidos

class ApiService {
  static String get baseUrl => EnvironmentConfig.apiUrl;
  late Dio _dio;
  String? _token;
  
  // Singleton pattern
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal() {
    _initializeDio();
  }

  void _initializeDio() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ));

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (_token != null) {
            options.headers['Authorization'] = 'Bearer $_token';
          }
          options.headers['Content-Type'] = 'application/json';
          if (kDebugMode) {
            print('🚀 Request: ${options.method} ${options.uri}');
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          if (kDebugMode) {
            print('✅ Response: ${response.statusCode} ${response.statusMessage}');
          }
          handler.next(response);
        },
        onError: (error, handler) {
          if (kDebugMode) {
            print('❌ Error: ${error.message}');
          }
          handler.next(error);
        },
      ),
    );
  }

  void setToken(String token) {
    _token = token;
  }
  
  String? get token => _token;

  void clearToken() {
    _token = null;
  }

  // Getter para exponer dio
  Dio get dio => _dio;

  // Auth methods
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: FormData.fromMap({
          'username': email,
          'password': password,
        }),
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> register(String email, String password, String fullName) async {
    try {
      final response = await _dio.post(
        '/auth/register',
        data: {
          'email': email,
          'password': password,
          'full_name': fullName,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      final response = await _dio.get('/auth/me');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Employee methods
  Future<List<Map<String, dynamic>>> getEmployees({int skip = 0, int limit = 100}) async {
    try {
      final response = await _dio.get('/hr/employees', queryParameters: {
        'skip': skip,
        'limit': limit,
      });
      return List<Map<String, dynamic>>.from(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getEmployee(String employeeId) async {
    try {
      final response = await _dio.get('/hr/employees/$employeeId');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> createEmployee(Map<String, dynamic> employeeData) async {
    try {
      final response = await _dio.post('/hr/employees', data: employeeData);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> updateEmployee(String employeeId, Map<String, dynamic> employeeData) async {
    try {
      final response = await _dio.put('/hr/employees/$employeeId', data: employeeData);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteEmployee(String employeeId) async {
    try {
      await _dio.delete('/hr/employees/$employeeId');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Asset methods
  Future<List<Map<String, dynamic>>> getAssets({
    int skip = 0,
    int limit = 100,
    String? assetType,
    String? status,
    String? location,
    String? assignedTo,
    String? search,
  }) async {
    try {
      Map<String, dynamic> params = {
        'skip': skip,
        'limit': limit,
      };
      if (assetType != null) params['asset_type'] = assetType;
      if (status != null) params['status'] = status;
      if (location != null) params['location'] = location;
      if (assignedTo != null) params['assigned_to'] = assignedTo;
      if (search != null) params['search'] = search;

      final response = await _dio.get('/inventory/assets', queryParameters: params);
      
      if (response.data is List) {
        return List<Map<String, dynamic>>.from(response.data);
      } else if (response.data is Map && response.data.containsKey('items')) {
        return List<Map<String, dynamic>>.from(response.data['items']);
      } else {
        throw Exception('Formato de respuesta inesperado para activos');
      }
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>?> getAsset(String assetId) async {
    try {
      final response = await _dio.get('/inventory/assets/$assetId');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return null;
      }
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> createAsset(Map<String, dynamic> assetData) async {
    try {
      final response = await _dio.post('/inventory/assets', data: assetData);
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> updateAsset(String assetId, Map<String, dynamic> assetData) async {
    try {
      final response = await _dio.put('/inventory/assets/$assetId', data: assetData);
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteAsset(String assetId) async {
    try {
      await _dio.delete('/inventory/assets/$assetId');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Tool loan methods
  Future<List<Map<String, dynamic>>> getToolLoans({int skip = 0, int limit = 100}) async {
    try {
      final response = await _dio.get('/inventory/tool-loans', queryParameters: {
        'skip': skip,
        'limit': limit,
      });
      return List<Map<String, dynamic>>.from(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> createToolLoan(Map<String, dynamic> loanData) async {
    try {
      final response = await _dio.post('/inventory/tool-loans', data: loanData);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Attendance methods
  Future<List<Map<String, dynamic>>> getAttendance({
    String? employeeId,
    DateTime? startDate,
    DateTime? endDate,
    int skip = 0,
    int limit = 100,
  }) async {
    try {
      Map<String, dynamic> params = {
        'skip': skip,
        'limit': limit,
      };
      if (employeeId != null) params['employee_id'] = employeeId;
      if (startDate != null) params['start_date'] = startDate.toIso8601String();
      if (endDate != null) params['end_date'] = endDate.toIso8601String();

      final response = await _dio.get('/hr/attendance', queryParameters: params);
      return List<Map<String, dynamic>>.from(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> recordAttendance(String employeeId, String status, {String? notes}) async {
    try {
      final response = await _dio.post('/hr/attendance', data: {
        'employee_id': employeeId,
        'status': status,
        'notes': notes,
        'date': DateTime.now().toIso8601String().split('T')[0],
      });
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> updateAttendance(String attendanceId, Map<String, dynamic> updates) async {
    try {
      final response = await _dio.patch('/hr/attendance/$attendanceId', data: updates);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Consumable/Inventory methods
  Future<List<Map<String, dynamic>>> getConsumables({int skip = 0, int limit = 100}) async {
    try {
      final response = await _dio.get('/inventory/consumables', queryParameters: {
        'skip': skip,
        'limit': limit,
      });
      return List<Map<String, dynamic>>.from(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getConsumable(String consumableId) async {
    try {
      final response = await _dio.get('/inventory/consumables/$consumableId');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> createConsumable(Map<String, dynamic> consumableData) async {
    try {
      final response = await _dio.post('/inventory/consumables', data: consumableData);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> updateConsumableStock(String consumableId, int newStock, String reason) async {
    try {
      final response = await _dio.patch('/inventory/consumables/$consumableId/stock', data: {
        'new_stock': newStock,
        'reason': reason,
      });
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Custody methods
  Future<List<Map<String, dynamic>>> getCustodyRecords({
    int skip = 0,
    int limit = 100,
    String? employeeId,
    String? status,
    bool includeAssetDetails = true,
  }) async {
    try {
      Map<String, dynamic> params = {
        'skip': skip,
        'limit': limit,
        'include_asset_details': includeAssetDetails,
      };
      if (employeeId != null) params['employee_id'] = employeeId;
      if (status != null) params['status'] = status;

      final response = await _dio.get('/custody/', queryParameters: params);
      return List<Map<String, dynamic>>.from(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> createCustody({
    required String employeeId,
    required List<String> assetCodes,
    String? custodyType,
    DateTime? expectedReturnDate,
    String? assignmentCondition,
    String? notes,
  }) async {
    try {
      // Según la API, los parámetros van en query string y asset_codes en body
      Map<String, dynamic> params = {
        'employee_id': employeeId,
      };
      
      if (custodyType != null) params['custody_type'] = custodyType;
      if (expectedReturnDate != null) params['expected_return_date'] = expectedReturnDate.toIso8601String();
      if (assignmentCondition != null) params['assignment_condition'] = assignmentCondition;
      if (notes != null) params['notes'] = notes;

      final response = await _dio.post('/custody/', 
        queryParameters: params,
        data: assetCodes  // asset_codes van en el body
      );
      
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> returnCustody({
    required String custodyId,
    String? returnCondition,
    String? returnNotes,
  }) async {
    try {
      // Según la API, los parámetros van en query string
      Map<String, dynamic> params = {};
      if (returnCondition != null) params['return_condition'] = returnCondition;
      if (returnNotes != null) params['return_notes'] = returnNotes;

      final response = await _dio.post('/custody/$custodyId/return', 
        queryParameters: params
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> partialReturnCustody({
    required String custodyId,
    required List<String> returnedAssetIds,
    String? notes,
  }) async {
    try {
      final response = await _dio.post('/custody/$custodyId/partial-return', 
        data: {
          'returned_asset_ids': returnedAssetIds,
          if (notes != null) 'notes': notes,
        }
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getEmployeeCustody({
    required String employeeId,
    bool includeHistory = false,
  }) async {
    try {
      final response = await _dio.get('/custody/employee/$employeeId', queryParameters: {
        'include_history': includeHistory,
      });
      return List<Map<String, dynamic>>.from(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getCustodyReceipt(String custodyId) async {
    try {
      final response = await _dio.get('/custody/$custodyId/receipt');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getCustodyDetails(String custodyId) async {
    try {
      final response = await _dio.get('/custody/$custodyId');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return 'Tiempo de conexión agotado';
      case DioExceptionType.sendTimeout:
        return 'Tiempo de envío agotado';
      case DioExceptionType.receiveTimeout:
        return 'Tiempo de recepción agotado';
      case DioExceptionType.badResponse:
        if (e.response?.data != null && e.response?.data['detail'] != null) {
          return e.response!.data['detail'];
        }
        return 'Error del servidor: ${e.response?.statusCode}';
      case DioExceptionType.cancel:
        return 'Solicitud cancelada';
      case DioExceptionType.unknown:
        return 'Error de conexión';
      default:
        return 'Error desconocido';
    }
  }

  // 📋 AUDIT MODULE - Métodos para auditoría
  
  /// Obtener logs de auditoría con filtros
  Future<Map<String, dynamic>> getAuditLogs({
    DateTime? startDate,
    DateTime? endDate,
    String? module,
    String? action,
    String? severity,
    String? userId,
    String? search,
    int page = 1,
    int limit = 20,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    
    if (startDate != null) queryParams['start_date'] = startDate.toIso8601String();
    if (endDate != null) queryParams['end_date'] = endDate.toIso8601String();
    if (module != null) queryParams['module'] = module;
    if (action != null) queryParams['action'] = action;
    if (severity != null) queryParams['severity'] = severity;
    if (userId != null) queryParams['user_id'] = userId;
    if (search != null && search.isNotEmpty) queryParams['search'] = search;

    try {
      final response = await _dio.get('/audit/logs', queryParameters: queryParams);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Crear un nuevo log de auditoría
  Future<Map<String, dynamic>> createAuditLog(Map<String, dynamic> logData) async {
    try {
      final response = await _dio.post('/audit/logs', data: logData);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Obtener un log de auditoría específico por ID
  Future<Map<String, dynamic>> getAuditLogById(String id) async {
    try {
      final response = await _dio.get('/audit/logs/$id');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Obtener estadísticas de auditoría
  Future<Map<String, dynamic>> getAuditStats({
    DateTime? startDate,
    DateTime? endDate,
    String? module,
  }) async {
    final queryParams = <String, dynamic>{};
    
    if (startDate != null) queryParams['start_date'] = startDate.toIso8601String();
    if (endDate != null) queryParams['end_date'] = endDate.toIso8601String();
    if (module != null) queryParams['module'] = module;

    try {
      final response = await _dio.get('/audit/stats', queryParameters: queryParams);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Exportar logs de auditoría
  Future<Map<String, dynamic>> exportAuditLogs({
    required String format,
    DateTime? startDate,
    DateTime? endDate,
    String? module,
    String? action,
    String? severity,
  }) async {
    final queryParams = <String, dynamic>{
      'format': format,
    };
    
    if (startDate != null) queryParams['start_date'] = startDate.toIso8601String();
    if (endDate != null) queryParams['end_date'] = endDate.toIso8601String();
    if (module != null) queryParams['module'] = module;
    if (action != null) queryParams['action'] = action;
    if (severity != null) queryParams['severity'] = severity;

    try {
      final response = await _dio.get('/audit/export', queryParameters: queryParams);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Obtener actividad reciente de un usuario
  Future<Map<String, dynamic>> getUserActivity(String userId, {int limit = 10}) async {
    try {
      final response = await _dio.get(
        '/audit/users/$userId/activity',
        queryParameters: {'limit': limit},
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Obtener usuarios más activos
  Future<Map<String, dynamic>> getTopActiveUsers({
    DateTime? startDate,
    DateTime? endDate,
    int limit = 10,
  }) async {
    final queryParams = <String, dynamic>{
      'limit': limit,
    };
    
    if (startDate != null) queryParams['start_date'] = startDate.toIso8601String();
    if (endDate != null) queryParams['end_date'] = endDate.toIso8601String();

    try {
      final response = await _dio.get('/audit/top-users', queryParameters: queryParams);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Verificar permisos de auditoría para un usuario
  Future<Map<String, dynamic>> hasAuditPermissions(String userId) async {
    try {
      final response = await _dio.get('/audit/permissions/$userId');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }
}
