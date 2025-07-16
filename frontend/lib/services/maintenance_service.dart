import '../services/api_service.dart';

class MaintenanceService {
  final ApiService _apiService = ApiService();

  Future<List<Map<String, dynamic>>> getMaintenanceRecords({
    int skip = 0,
    int limit = 100,
    String? assetCode,
    String? status,
    String? maintenanceType,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'skip': skip,
        'limit': limit,
      };
      
      if (assetCode != null) queryParams['asset_code'] = assetCode;
      if (status != null) queryParams['status'] = status;
      if (maintenanceType != null) queryParams['maintenance_type'] = maintenanceType;

      final response = await _apiService.dio.get(
        '/logistics/maintenance/',
        queryParameters: queryParams,
      );
      
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      throw Exception('Error al obtener registros de mantenimiento: $e');
    }
  }

  Future<Map<String, dynamic>> getMaintenanceStats() async {
    try {
      final response = await _apiService.dio.get('/logistics/maintenance/stats');
      return response.data;
    } catch (e) {
      throw Exception('Error al obtener estadísticas de mantenimiento: $e');
    }
  }

  Future<Map<String, dynamic>> createMaintenanceRecord(
    Map<String, dynamic> maintenanceData,
  ) async {
    try {
      final response = await _apiService.dio.post(
        '/logistics/maintenance/',
        data: maintenanceData,
      );
      return response.data;
    } catch (e) {
      throw Exception('Error al crear registro de mantenimiento: $e');
    }
  }

  Future<Map<String, dynamic>> updateMaintenanceRecord(
    String recordId,
    Map<String, dynamic> maintenanceData,
  ) async {
    try {
      final response = await _apiService.dio.put(
        '/logistics/maintenance/$recordId',
        data: maintenanceData,
      );
      return response.data;
    } catch (e) {
      throw Exception('Error al actualizar registro de mantenimiento: $e');
    }
  }
}
