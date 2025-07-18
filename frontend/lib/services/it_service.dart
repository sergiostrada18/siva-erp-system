import '../models/it_asset.dart';
import '../models/it_ticket.dart';
import '../models/it_consumable.dart';
import 'api_service.dart';

// 📋 REF: API_INTEGRATION_GUIDE.md - API Conventions
// 🔐 Incluir headers de autorización en requests protegidos

class ITService {
  static final _dio = ApiService().dio;
  
  // Métodos para Activos de TI
  static Future<List<ITAsset>> getAssets({
    String? assetType,
    String? status,
    String? location,
    String? search,
    int skip = 0,
    int limit = 100,
  }) async {
    final queryParams = <String, dynamic>{
      'skip': skip,
      'limit': limit,
    };

    if (assetType != null) queryParams['asset_type'] = assetType;
    if (status != null) queryParams['status'] = status;
    if (location != null) queryParams['location'] = location;
    if (search != null) queryParams['search'] = search;

    final response = await _dio.get(
      '/it/assets/',
      queryParameters: queryParams,
    );

    final List<dynamic> data = response.data;
    return data.map((json) => ITAsset.fromJson(json)).toList();
  }

  static Future<ITAsset> getAsset(String assetId) async {
    final response = await _dio.get('/it/assets/$assetId');
    return ITAsset.fromJson(response.data);
  }

  static Future<ITAsset> createAsset(Map<String, dynamic> assetData) async {
    final response = await _dio.post('/it/assets/', data: assetData);
    return ITAsset.fromJson(response.data);
  }

  static Future<ITAsset> updateAsset(String assetId, Map<String, dynamic> assetData) async {
    final response = await _dio.put('/it/assets/$assetId', data: assetData);
    return ITAsset.fromJson(response.data);
  }

  static Future<void> deleteAsset(String assetId) async {
    await _dio.delete('/it/assets/$assetId');
  }

  // Métodos para Tickets de TI
  static Future<List<ITTicket>> getTickets({
    String? ticketType,
    String? status,
    String? priority,
    String? assignedTo,
    String? search,
    int skip = 0,
    int limit = 100,
  }) async {
    final queryParams = <String, dynamic>{
      'skip': skip,
      'limit': limit,
    };

    if (ticketType != null) queryParams['ticket_type'] = ticketType;
    if (status != null) queryParams['status'] = status;
    if (priority != null) queryParams['priority'] = priority;
    if (assignedTo != null) queryParams['assigned_to'] = assignedTo;
    if (search != null) queryParams['search'] = search;

    final response = await _dio.get(
      '/it/tickets/',
      queryParameters: queryParams,
    );

    final List<dynamic> data = response.data;
    return data.map((json) => ITTicket.fromJson(json)).toList();
  }

  static Future<ITTicket> getTicket(String ticketId) async {
    final response = await _dio.get('/it/tickets/$ticketId');
    return ITTicket.fromJson(response.data);
  }

  static Future<ITTicket> createTicket(Map<String, dynamic> ticketData) async {
    final response = await _dio.post('/it/tickets/', data: ticketData);
    return ITTicket.fromJson(response.data);
  }

  static Future<ITTicket> updateTicket(String ticketId, Map<String, dynamic> ticketData) async {
    final response = await _dio.put('/it/tickets/$ticketId', data: ticketData);
    return ITTicket.fromJson(response.data);
  }

  static Future<void> deleteTicket(String ticketId) async {
    await _dio.delete('/it/tickets/$ticketId');
  }

  // Métodos para Consumibles
  static Future<List<ITConsumable>> getConsumables({
    String? category,
    String? status,
    String? search,
    bool lowStockOnly = false,
    int skip = 0,
    int limit = 100,
  }) async {
    final queryParams = <String, dynamic>{
      'skip': skip,
      'limit': limit,
      'low_stock_only': lowStockOnly,
    };

    if (category != null) queryParams['category'] = category;
    if (status != null) queryParams['status'] = status;
    if (search != null) queryParams['search'] = search;

    final response = await _dio.get(
      '/it/consumables/',
      queryParameters: queryParams,
    );

    final List<dynamic> data = response.data;
    return data.map((json) => ITConsumable.fromJson(json)).toList();
  }

  static Future<ITConsumable> getConsumable(String consumableId) async {
    final response = await _dio.get('/it/consumables/$consumableId');
    return ITConsumable.fromJson(response.data);
  }

  static Future<ITConsumable> createConsumable(Map<String, dynamic> consumableData) async {
    final response = await _dio.post('/it/consumables/', data: consumableData);
    return ITConsumable.fromJson(response.data);
  }

  static Future<ITConsumable> updateConsumable(String consumableId, Map<String, dynamic> consumableData) async {
    final response = await _dio.put('/it/consumables/$consumableId', data: consumableData);
    return ITConsumable.fromJson(response.data);
  }

  static Future<void> deleteConsumable(String consumableId) async {
    await _dio.delete('/it/consumables/$consumableId');
  }

  // Métodos para Dashboard
  static Future<Map<String, dynamic>> getDashboardStats() async {
    final response = await _dio.get('/it/dashboard/stats');
    return response.data;
  }

  static Future<Map<String, dynamic>> getDashboardData() async {
    return await getDashboardStats();
  }

  // Métodos para Monitoreo
  static Future<Map<String, dynamic>> getCamerasStatus() async {
    final response = await _dio.get('/it/monitoring/cameras/status');
    return response.data;
  }

  static Future<Map<String, dynamic>> getNetworkScan() async {
    final response = await _dio.get('/it/monitoring/network/scan');
    return response.data;
  }
}
