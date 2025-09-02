// 📋 REF: API_INTEGRATION_GUIDE.md - Logistics Module
// 📋 REF: DEVELOPMENT_STANDARDS.md - Service Template

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/logistics_models.dart';
import '../utils/constants.dart';
import '../utils/storage_util.dart';

/// Servicio para gestión de logística y mantenimiento
class LogisticsService {
  final String _baseUrl = '${Constants.apiUrl}/logistics';
  
  /// Obtener headers con token de autenticación
  Future<Map<String, String>> _getHeaders() async {
    final token = await StorageUtil.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  /// Obtener todos los activos de logística
  Future<List<LogisticsAsset>> getAssets({
    String? assetType,
    String? status,
    String? location,
    String? search,
    int page = 0,
    int size = 20,
  }) async {
    final headers = await _getHeaders();
    
    // Construir query parameters
    final params = <String, String>{
      'page': page.toString(),
      'size': size.toString(),
    };
    
    if (assetType != null) params['asset_type'] = assetType;
    if (status != null) params['status'] = status;
    if (location != null) params['location'] = location;
    if (search != null) params['search'] = search;
    
    final uri = Uri.parse('$_baseUrl/assets').replace(queryParameters: params);
    
    final response = await http.get(uri, headers: headers);
    
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((item) => LogisticsAsset.fromJson(item)).toList();
    } else {
      throw Exception('Error al obtener activos: ${response.statusCode}');
    }
  }

  /// Obtener activo por ID
  Future<LogisticsAsset> getAssetById(String id) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$_baseUrl/assets/$id'),
      headers: headers,
    );
    
    if (response.statusCode == 200) {
      return LogisticsAsset.fromJson(json.decode(response.body));
    } else {
      throw Exception('Error al obtener activo: ${response.statusCode}');
    }
  }

  /// Crear nuevo activo
  Future<LogisticsAsset> createAsset(LogisticsAsset asset) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$_baseUrl/assets'),
      headers: headers,
      body: json.encode(asset.toJson()),
    );
    
    if (response.statusCode == 201) {
      return LogisticsAsset.fromJson(json.decode(response.body));
    } else {
      throw Exception('Error al crear activo: ${response.statusCode}');
    }
  }

  /// Actualizar activo
  Future<LogisticsAsset> updateAsset(String id, LogisticsAsset asset) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$_baseUrl/assets/$id'),
      headers: headers,
      body: json.encode(asset.toJson()),
    );
    
    if (response.statusCode == 200) {
      return LogisticsAsset.fromJson(json.decode(response.body));
    } else {
      throw Exception('Error al actualizar activo: ${response.statusCode}');
    }
  }

  /// Eliminar activo
  Future<void> deleteAsset(String id) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('$_baseUrl/assets/$id'),
      headers: headers,
    );
    
    if (response.statusCode != 200) {
      throw Exception('Error al eliminar activo: ${response.statusCode}');
    }
  }

  /// Obtener registros de mantenimiento
  Future<List<MaintenanceRecord>> getMaintenanceRecords({
    String? assetId,
    String? type,
    String? status,
    int page = 0,
    int size = 20,
  }) async {
    final headers = await _getHeaders();
    
    final params = <String, String>{
      'page': page.toString(),
      'size': size.toString(),
    };
    
    if (assetId != null) params['asset_id'] = assetId;
    if (type != null) params['type'] = type;
    if (status != null) params['status'] = status;
    
    final uri = Uri.parse('$_baseUrl/maintenance').replace(queryParameters: params);
    
    final response = await http.get(uri, headers: headers);
    
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((item) => MaintenanceRecord.fromJson(item)).toList();
    } else {
      throw Exception('Error al obtener registros de mantenimiento: ${response.statusCode}');
    }
  }

  /// Crear registro de mantenimiento
  Future<MaintenanceRecord> createMaintenanceRecord(MaintenanceRecord record) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$_baseUrl/maintenance'),
      headers: headers,
      body: json.encode(record.toJson()),
    );
    
    if (response.statusCode == 201) {
      return MaintenanceRecord.fromJson(json.decode(response.body));
    } else {
      throw Exception('Error al crear registro de mantenimiento: ${response.statusCode}');
    }
  }

  /// Actualizar registro de mantenimiento
  Future<MaintenanceRecord> updateMaintenanceRecord(String id, MaintenanceRecord record) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$_baseUrl/maintenance/$id'),
      headers: headers,
      body: json.encode(record.toJson()),
    );
    
    if (response.statusCode == 200) {
      return MaintenanceRecord.fromJson(json.decode(response.body));
    } else {
      throw Exception('Error al actualizar registro de mantenimiento: ${response.statusCode}');
    }
  }

  /// Obtener registros de combustible
  Future<List<FuelRecord>> getFuelRecords({
    String? assetId,
    String? vehicleId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 0,
    int size = 20,
  }) async {
    final headers = await _getHeaders();
    
    final params = <String, String>{
      'page': page.toString(),
      'size': size.toString(),
    };
    
    if (assetId != null) params['asset_id'] = assetId;
    if (vehicleId != null) params['vehicle_id'] = vehicleId;
    if (startDate != null) params['start_date'] = startDate.toIso8601String();
    if (endDate != null) params['end_date'] = endDate.toIso8601String();
    
    final uri = Uri.parse('$_baseUrl/fuel').replace(queryParameters: params);
    
    final response = await http.get(uri, headers: headers);
    
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((item) => FuelRecord.fromJson(item)).toList();
    } else {
      throw Exception('Error al obtener registros de combustible: ${response.statusCode}');
    }
  }

  /// Crear registro de combustible
  Future<FuelRecord> createFuelRecord(FuelRecord record) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$_baseUrl/fuel'),
      headers: headers,
      body: json.encode(record.toJson()),
    );
    
    if (response.statusCode == 201) {
      return FuelRecord.fromJson(json.decode(response.body));
    } else {
      throw Exception('Error al crear registro de combustible: ${response.statusCode}');
    }
  }

  /// Actualizar registro de combustible
  Future<FuelRecord> updateFuelRecord(String id, FuelRecord record) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$_baseUrl/fuel/$id'),
      headers: headers,
      body: json.encode(record.toJson()),
    );
    
    if (response.statusCode == 200) {
      return FuelRecord.fromJson(json.decode(response.body));
    } else {
      throw Exception('Error al actualizar registro de combustible: ${response.statusCode}');
    }
  }

  /// Obtener solicitudes de combustible
  Future<List<FuelRequest>> getFuelRequests({
    String? status,
    String? requestedBy,
    DateTime? startDate,
    DateTime? endDate,
    int page = 0,
    int size = 20,
  }) async {
    final headers = await _getHeaders();
    
    final params = <String, String>{
      'page': page.toString(),
      'size': size.toString(),
    };
    
    if (status != null) params['status'] = status;
    if (requestedBy != null) params['requested_by'] = requestedBy;
    if (startDate != null) params['start_date'] = startDate.toIso8601String();
    if (endDate != null) params['end_date'] = endDate.toIso8601String();
    
    final uri = Uri.parse('$_baseUrl/fuel-requests').replace(queryParameters: params);
    
    final response = await http.get(uri, headers: headers);
    
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((item) => FuelRequest.fromJson(item)).toList();
    } else {
      throw Exception('Error al obtener solicitudes de combustible: ${response.statusCode}');
    }
  }

  /// Crear solicitud de combustible
  Future<FuelRequest> createFuelRequest(FuelRequest request) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$_baseUrl/fuel-requests'),
      headers: headers,
      body: json.encode(request.toJson()),
    );
    
    if (response.statusCode == 201) {
      return FuelRequest.fromJson(json.decode(response.body));
    } else {
      throw Exception('Error al crear solicitud de combustible: ${response.statusCode}');
    }
  }

  /// Aprobar solicitud de combustible
  Future<FuelRequest> approveFuelRequest(String id, String notes) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$_baseUrl/fuel-requests/$id/approve'),
      headers: headers,
      body: json.encode({'notes': notes}),
    );
    
    if (response.statusCode == 200) {
      return FuelRequest.fromJson(json.decode(response.body));
    } else {
      throw Exception('Error al aprobar solicitud: ${response.statusCode}');
    }
  }

  /// Rechazar solicitud de combustible
  Future<FuelRequest> rejectFuelRequest(String id, String reason) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$_baseUrl/fuel-requests/$id/reject'),
      headers: headers,
      body: json.encode({'reason': reason}),
    );
    
    if (response.statusCode == 200) {
      return FuelRequest.fromJson(json.decode(response.body));
    } else {
      throw Exception('Error al rechazar solicitud: ${response.statusCode}');
    }
  }

  /// Obtener pólizas de seguro
  Future<List<InsurancePolicy>> getInsurancePolicies({
    String? assetId,
    String? type,
    String? status,
    int page = 0,
    int size = 20,
  }) async {
    final headers = await _getHeaders();
    
    final params = <String, String>{
      'page': page.toString(),
      'size': size.toString(),
    };
    
    if (assetId != null) params['asset_id'] = assetId;
    if (type != null) params['type'] = type;
    if (status != null) params['status'] = status;
    
    final uri = Uri.parse('$_baseUrl/insurance').replace(queryParameters: params);
    
    final response = await http.get(uri, headers: headers);
    
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((item) => InsurancePolicy.fromJson(item)).toList();
    } else {
      throw Exception('Error al obtener pólizas de seguro: ${response.statusCode}');
    }
  }

  /// Crear póliza de seguro
  Future<InsurancePolicy> createInsurancePolicy(InsurancePolicy policy) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$_baseUrl/insurance'),
      headers: headers,
      body: json.encode(policy.toJson()),
    );
    
    if (response.statusCode == 201) {
      return InsurancePolicy.fromJson(json.decode(response.body));
    } else {
      throw Exception('Error al crear póliza de seguro: ${response.statusCode}');
    }
  }

  /// Actualizar póliza de seguro
  Future<InsurancePolicy> updateInsurancePolicy(String id, InsurancePolicy policy) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$_baseUrl/insurance/$id'),
      headers: headers,
      body: json.encode(policy.toJson()),
    );
    
    if (response.statusCode == 200) {
      return InsurancePolicy.fromJson(json.decode(response.body));
    } else {
      throw Exception('Error al actualizar póliza de seguro: ${response.statusCode}');
    }
  }

  /// Obtener estadísticas de logística
  Future<LogisticsStats> getLogisticsStats() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$_baseUrl/stats'),
      headers: headers,
    );
    
    if (response.statusCode == 200) {
      return LogisticsStats.fromJson(json.decode(response.body));
    } else {
      throw Exception('Error al obtener estadísticas: ${response.statusCode}');
    }
  }

  /// Obtener estadísticas de logística (alias para compatibilidad)
  Future<LogisticsStats> getStats() async {
    return await getLogisticsStats();
  }

  /// Obtener alertas de mantenimiento
  Future<List<MaintenanceAlert>> getMaintenanceAlerts() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$_baseUrl/alerts'),
      headers: headers,
    );
    
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((item) => MaintenanceAlert.fromJson(item)).toList();
    } else {
      throw Exception('Error al obtener alertas: ${response.statusCode}');
    }
  }

  /// Obtener alertas de seguros
  Future<List<InsuranceAlert>> getInsuranceAlerts() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$_baseUrl/insurance/alerts'),
      headers: headers,
    );
    
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((item) => InsuranceAlert.fromJson(item)).toList();
    } else {
      throw Exception('Error al obtener alertas de seguros: ${response.statusCode}');
    }
  }

  /// Obtener registros de llantas
  Future<List<TireRecord>> getTireRecords({
    String? assetId,
    String? status,
    int page = 0,
    int size = 20,
  }) async {
    final headers = await _getHeaders();
    
    final params = <String, String>{
      'page': page.toString(),
      'size': size.toString(),
    };
    
    if (assetId != null) params['asset_id'] = assetId;
    if (status != null) params['status'] = status;
    
    final uri = Uri.parse('$_baseUrl/tires').replace(queryParameters: params);
    
    final response = await http.get(uri, headers: headers);
    
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((item) => TireRecord.fromJson(item)).toList();
    } else {
      throw Exception('Error al obtener registros de llantas: ${response.statusCode}');
    }
  }

  /// Crear registro de llantas
  Future<TireRecord> createTireRecord(TireRecord record) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$_baseUrl/tires'),
      headers: headers,
      body: json.encode(record.toJson()),
    );
    
    if (response.statusCode == 201) {
      return TireRecord.fromJson(json.decode(response.body));
    } else {
      throw Exception('Error al crear registro de llantas: ${response.statusCode}');
    }
  }

  /// Subir archivo/imagen
  Future<String> uploadFile(File file, String type) async {
    final token = await StorageUtil.getToken();
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$_baseUrl/upload'),
    );
    
    request.headers['Authorization'] = 'Bearer $token';
    request.files.add(await http.MultipartFile.fromPath('file', file.path));
    request.fields['type'] = type;
    
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['url'] ?? data['file_url'];
    } else {
      throw Exception('Error al subir archivo: ${response.statusCode}');
    }
  }
}
