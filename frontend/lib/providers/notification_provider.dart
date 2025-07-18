import 'package:flutter/material.dart';
import '../models/notification.dart';
import '../services/notification_service.dart';

class NotificationProvider with ChangeNotifier {
  List<NotificationModel> _notifications = [];
  NotificationStats? _stats;
  NotificationSettings? _settings;
  bool _isLoading = false;
  String? _errorMessage;
  int _currentPage = 1;
  int _totalPages = 1;
  int _unreadCount = 0;
  NotificationFilters? _currentFilters;

  // Getters
  List<NotificationModel> get notifications => _notifications;
  NotificationStats? get stats => _stats;
  NotificationSettings? get settings => _settings;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get unreadCount => _unreadCount;
  NotificationFilters? get currentFilters => _currentFilters;

  // Obtener notificaciones con filtros
  Future<void> fetchNotifications({
    NotificationFilters? filters,
    bool refresh = false,
  }) async {
    if (_isLoading && !refresh) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await NotificationService.getNotifications(filters: filters);
      
      if (refresh || (filters != null && filters != _currentFilters)) {
        _notifications = response.notifications;
        _currentPage = response.page;
      } else {
        // Agregar más notificaciones (paginación)
        _notifications.addAll(response.notifications);
        _currentPage = response.page;
      }
      
      _totalPages = response.totalPages;
      _unreadCount = response.unreadCount;
      _currentFilters = filters;
      
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error fetching notifications: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Obtener estadísticas
  Future<void> fetchStats() async {
    try {
      _stats = await NotificationService.getStats();
      _unreadCount = _stats?.unreadCount ?? 0;
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching notification stats: $e');
    }
  }

  // Obtener configuración
  Future<void> fetchSettings() async {
    try {
      _settings = await NotificationService.getSettings();
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching notification settings: $e');
    }
  }

  // Actualizar configuración
  Future<bool> updateSettings(Map<String, dynamic> newSettings) async {
    try {
      _settings = await NotificationService.updateSettings(newSettings);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error updating notification settings: $e');
      notifyListeners();
      return false;
    }
  }

  // Marcar notificaciones como leídas
  Future<bool> markAsRead(List<String> notificationIds) async {
    try {
      await NotificationService.markAsRead(notificationIds);
      
      // Actualizar localmente
      for (final id in notificationIds) {
        final index = _notifications.indexWhere((n) => n.notificationId == id);
        if (index != -1) {
          _notifications[index] = _notifications[index].copyWith(
            status: NotificationStatus.read,
            readAt: DateTime.now(),
          );
        }
      }
      
      // Actualizar contador de no leídas
      _unreadCount = (_unreadCount - notificationIds.length).clamp(0, _unreadCount);
      
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error marking notifications as read: $e');
      notifyListeners();
      return false;
    }
  }

  // Marcar notificaciones como archivadas
  Future<bool> markAsArchived(List<String> notificationIds) async {
    try {
      await NotificationService.markAsArchived(notificationIds);
      
      // Actualizar localmente
      for (final id in notificationIds) {
        final index = _notifications.indexWhere((n) => n.notificationId == id);
        if (index != -1) {
          _notifications[index] = _notifications[index].copyWith(
            status: NotificationStatus.archived,
            archivedAt: DateTime.now(),
          );
        }
      }
      
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error archiving notifications: $e');
      notifyListeners();
      return false;
    }
  }

  // Eliminar notificación
  Future<bool> deleteNotification(String notificationId) async {
    try {
      await NotificationService.deleteNotification(notificationId);
      
      // Actualizar localmente
      final index = _notifications.indexWhere((n) => n.notificationId == notificationId);
      if (index != -1) {
        final notification = _notifications[index];
        _notifications.removeAt(index);
        
        // Actualizar contador si era no leída
        if (notification.status == NotificationStatus.unread) {
          _unreadCount = (_unreadCount - 1).clamp(0, _unreadCount);
        }
      }
      
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error deleting notification: $e');
      notifyListeners();
      return false;
    }
  }

  // Crear notificación
  Future<bool> createNotification(CreateNotificationRequest request) async {
    try {
      final newNotification = await NotificationService.createNotification(request);
      
      // Agregar al principio de la lista
      _notifications.insert(0, newNotification);
      
      // Actualizar contador si es no leída
      if (newNotification.status == NotificationStatus.unread) {
        _unreadCount++;
      }
      
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error creating notification: $e');
      notifyListeners();
      return false;
    }
  }

  // Obtener notificaciones no leídas
  Future<void> fetchUnreadNotifications() async {
    await fetchNotifications(
      filters: NotificationFilters(status: NotificationStatus.unread),
      refresh: true,
    );
  }

  // Obtener notificaciones por categoría
  Future<void> fetchNotificationsByCategory(NotificationCategory category) async {
    await fetchNotifications(
      filters: NotificationFilters(category: category),
      refresh: true,
    );
  }

  // Obtener notificaciones por prioridad
  Future<void> fetchNotificationsByPriority(NotificationPriority priority) async {
    await fetchNotifications(
      filters: NotificationFilters(priority: priority),
      refresh: true,
    );
  }

  // Obtener notificaciones archivadas
  Future<void> fetchArchivedNotifications() async {
    await fetchNotifications(
      filters: NotificationFilters(
        status: NotificationStatus.archived,
        includeArchived: true,
      ),
      refresh: true,
    );
  }

  // Marcar todas las notificaciones como leídas
  Future<bool> markAllAsRead() async {
    final unreadIds = _notifications
        .where((n) => n.status == NotificationStatus.unread)
        .map((n) => n.notificationId)
        .toList();
    
    if (unreadIds.isEmpty) return true;
    
    return await markAsRead(unreadIds);
  }

  // Limpiar notificaciones
  void clearNotifications() {
    _notifications.clear();
    _currentPage = 1;
    _totalPages = 1;
    _unreadCount = 0;
    _currentFilters = null;
    notifyListeners();
  }

  // Cargar más notificaciones (paginación)
  Future<void> loadMoreNotifications() async {
    if (_isLoading || _currentPage >= _totalPages) return;
    
    final nextPage = _currentPage + 1;
    final filters = _currentFilters?.copyWith(page: nextPage) ?? 
                   NotificationFilters(page: nextPage);
    
    await fetchNotifications(filters: filters);
  }

  // Refrescar notificaciones
  Future<void> refreshNotifications() async {
    await fetchNotifications(filters: _currentFilters, refresh: true);
  }

  // Obtener notificación específica
  Future<NotificationModel?> getNotification(String notificationId) async {
    try {
      return await NotificationService.getNotification(notificationId);
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error getting notification: $e');
      notifyListeners();
      return null;
    }
  }

  // Limpiar error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Métodos auxiliares para filtros
  void applyFilters(NotificationFilters filters) {
    _currentFilters = filters;
    fetchNotifications(filters: filters, refresh: true);
  }

  void clearFilters() {
    _currentFilters = null;
    fetchNotifications(refresh: true);
  }

  // Obtener notificaciones por estado
  List<NotificationModel> getNotificationsByStatus(NotificationStatus status) {
    return _notifications.where((n) => n.status == status).toList();
  }

  // Obtener notificaciones por tipo
  List<NotificationModel> getNotificationsByType(NotificationType type) {
    return _notifications.where((n) => n.type == type).toList();
  }

  // Obtener notificaciones urgentes
  List<NotificationModel> getUrgentNotifications() {
    return _notifications.where((n) => 
      n.priority == NotificationPriority.urgent || 
      n.type == NotificationType.urgent
    ).toList();
  }

  // Verificar si hay notificaciones no leídas
  bool get hasUnreadNotifications => _unreadCount > 0;

  // Obtener conteo por categoría
  Map<NotificationCategory, int> getCountByCategory() {
    final counts = <NotificationCategory, int>{};
    
    for (final category in NotificationCategory.values) {
      counts[category] = _notifications.where((n) => n.category == category).length;
    }
    
    return counts;
  }

  // Obtener conteo por prioridad
  Map<NotificationPriority, int> getCountByPriority() {
    final counts = <NotificationPriority, int>{};
    
    for (final priority in NotificationPriority.values) {
      counts[priority] = _notifications.where((n) => n.priority == priority).length;
    }
    
    return counts;
  }
}

// Extensión para NotificationFilters.copyWith
extension NotificationFiltersExtension on NotificationFilters {
  NotificationFilters copyWith({
    NotificationStatus? status,
    NotificationCategory? category,
    NotificationType? type,
    NotificationPriority? priority,
    DateTime? dateFrom,
    DateTime? dateTo,
    String? sourceModule,
    int? page,
    int? perPage,
    bool? includeArchived,
    bool? includeExpired,
  }) {
    return NotificationFilters(
      status: status ?? this.status,
      category: category ?? this.category,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      dateFrom: dateFrom ?? this.dateFrom,
      dateTo: dateTo ?? this.dateTo,
      sourceModule: sourceModule ?? this.sourceModule,
      page: page ?? this.page,
      perPage: perPage ?? this.perPage,
      includeArchived: includeArchived ?? this.includeArchived,
      includeExpired: includeExpired ?? this.includeExpired,
    );
  }
}
