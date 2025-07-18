import 'package:dio/dio.dart';
import '../models/notification.dart';
import 'api_service.dart';

class NotificationService {
  static final ApiService _apiService = ApiService();
  
  // Obtener notificaciones del usuario con filtros
  static Future<NotificationListResponse> getNotifications({
    NotificationFilters? filters,
  }) async {
    try {
      final queryParams = filters?.toQueryParameters() ?? {};
      
      final response = await _apiService.dio.get('/notifications', queryParameters: queryParams);
      return NotificationListResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception('Error al obtener notificaciones: ${e.message}');
    }
  }

  // Obtener notificación específica
  static Future<NotificationModel> getNotification(String notificationId) async {
    try {
      final response = await _apiService.dio.get('/notifications/$notificationId');
      return NotificationModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception('Error al obtener notificación: ${e.message}');
    }
  }

  // Crear notificación
  static Future<NotificationModel> createNotification(CreateNotificationRequest request) async {
    try {
      final response = await _apiService.dio.post('/notifications', data: request.toJson());
      return NotificationModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception('Error al crear notificación: ${e.message}');
    }
  }

  // Marcar notificaciones como leídas
  static Future<Map<String, dynamic>> markAsRead(List<String> notificationIds) async {
    try {
      final response = await _apiService.dio.post('/notifications/mark-as-read', data: {
        'notification_ids': notificationIds,
      });
      return response.data;
    } on DioException catch (e) {
      throw Exception('Error al marcar como leídas: ${e.message}');
    }
  }

  // Marcar notificaciones como archivadas
  static Future<Map<String, dynamic>> markAsArchived(List<String> notificationIds) async {
    try {
      final response = await _apiService.dio.post('/notifications/mark-as-archived', data: {
        'notification_ids': notificationIds,
      });
      return response.data;
    } on DioException catch (e) {
      throw Exception('Error al archivar: ${e.message}');
    }
  }

  // Eliminar notificación
  static Future<void> deleteNotification(String notificationId) async {
    try {
      await _apiService.dio.delete('/notifications/$notificationId');
    } on DioException catch (e) {
      throw Exception('Error al eliminar notificación: ${e.message}');
    }
  }

  // Obtener estadísticas de notificaciones
  static Future<NotificationStats> getStats() async {
    try {
      final response = await _apiService.dio.get('/notifications/stats');
      return NotificationStats.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception('Error al obtener estadísticas: ${e.message}');
    }
  }

  // Obtener configuración de notificaciones
  static Future<NotificationSettings> getSettings() async {
    try {
      final response = await _apiService.dio.get('/notifications/settings/');
      return NotificationSettings.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception('Error al obtener configuración: ${e.message}');
    }
  }

  // Actualizar configuración de notificaciones
  static Future<NotificationSettings> updateSettings(Map<String, dynamic> settings) async {
    try {
      final response = await _apiService.dio.put('/notifications/settings/', data: settings);
      return NotificationSettings.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception('Error al actualizar configuración: ${e.message}');
    }
  }

  // Métodos auxiliares para obtener notificaciones por filtros específicos
  static Future<NotificationListResponse> getUnreadNotifications({int page = 1, int perPage = 20}) async {
    final filters = NotificationFilters(
      status: NotificationStatus.unread,
      page: page,
      perPage: perPage,
    );
    return getNotifications(filters: filters);
  }

  static Future<NotificationListResponse> getNotificationsByCategory(
    NotificationCategory category, {
    int page = 1,
    int perPage = 20,
  }) async {
    final filters = NotificationFilters(
      category: category,
      page: page,
      perPage: perPage,
    );
    return getNotifications(filters: filters);
  }

  static Future<NotificationListResponse> getNotificationsByPriority(
    NotificationPriority priority, {
    int page = 1,
    int perPage = 20,
  }) async {
    final filters = NotificationFilters(
      priority: priority,
      page: page,
      perPage: perPage,
    );
    return getNotifications(filters: filters);
  }

  static Future<NotificationListResponse> getArchivedNotifications({int page = 1, int perPage = 20}) async {
    final filters = NotificationFilters(
      status: NotificationStatus.archived,
      includeArchived: true,
      page: page,
      perPage: perPage,
    );
    return getNotifications(filters: filters);
  }

  // Crear notificaciones específicas por módulo
  static Future<NotificationModel> createSystemNotification({
    required String userId,
    required String title,
    required String message,
    NotificationType type = NotificationType.info,
    NotificationPriority priority = NotificationPriority.medium,
  }) async {
    try {
      final response = await _apiService.dio.post('/notifications/system', queryParameters: {
        'user_id': userId,
        'title': title,
        'message': message,
        'type': type.name,
        'priority': priority.name,
      });
      return NotificationModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception('Error al crear notificación del sistema: ${e.message}');
    }
  }

  static Future<NotificationModel> createProcurementNotification({
    required String userId,
    required String title,
    required String message,
    NotificationType type = NotificationType.info,
    NotificationPriority priority = NotificationPriority.medium,
    Map<String, dynamic>? context,
  }) async {
    try {
      final response = await _apiService.dio.post('/notifications/procurement', queryParameters: {
        'user_id': userId,
        'title': title,
        'message': message,
        'type': type.name,
        'priority': priority.name,
        'context': context ?? {},
      });
      return NotificationModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception('Error al crear notificación de compras: ${e.message}');
    }
  }

  static Future<NotificationModel> createInventoryNotification({
    required String userId,
    required String title,
    required String message,
    NotificationType type = NotificationType.info,
    NotificationPriority priority = NotificationPriority.medium,
    Map<String, dynamic>? context,
  }) async {
    try {
      final response = await _apiService.dio.post('/notifications/inventory', queryParameters: {
        'user_id': userId,
        'title': title,
        'message': message,
        'type': type.name,
        'priority': priority.name,
        'context': context ?? {},
      });
      return NotificationModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception('Error al crear notificación de inventario: ${e.message}');
    }
  }
}
