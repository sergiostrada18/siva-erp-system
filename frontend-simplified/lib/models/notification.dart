import 'package:json_annotation/json_annotation.dart';

part 'notification.g.dart';

enum NotificationType {
  @JsonValue('info')
  info,
  @JsonValue('warning')
  warning,
  @JsonValue('error')
  error,
  @JsonValue('success')
  success,
  @JsonValue('urgent')
  urgent,
}

enum NotificationCategory {
  @JsonValue('system')
  system,
  @JsonValue('procurement')
  procurement,
  @JsonValue('inventory')
  inventory,
  @JsonValue('hr')
  hr,
  @JsonValue('it')
  it,
  @JsonValue('finance')
  finance,
  @JsonValue('general')
  general,
}

enum NotificationPriority {
  @JsonValue('low')
  low,
  @JsonValue('medium')
  medium,
  @JsonValue('high')
  high,
  @JsonValue('urgent')
  urgent,
}

enum NotificationStatus {
  @JsonValue('unread')
  unread,
  @JsonValue('read')
  read,
  @JsonValue('archived')
  archived,
}

@JsonSerializable()
class NotificationAction {
  final String label;
  @JsonKey(name: 'action_type')
  final String actionType;
  @JsonKey(name: 'action_data')
  final Map<String, dynamic> actionData;
  final String? icon;

  NotificationAction({
    required this.label,
    required this.actionType,
    required this.actionData,
    this.icon,
  });

  // 📋 REF: API_INTEGRATION_GUIDE.md - Frontend Models & ID Mapping
  factory NotificationAction.fromJson(Map<String, dynamic> json) =>
      _$NotificationActionFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationActionToJson(this);
}

@JsonSerializable()
class NotificationModel {
  final String id;  // MongoDB _id
  @JsonKey(name: 'notification_id')
  final String notificationId;
  @JsonKey(name: 'user_id')
  final String userId;
  @JsonKey(name: 'user_email')
  final String userEmail;
  final String title;
  final String message;
  final NotificationType type;
  final NotificationCategory category;
  final NotificationPriority priority;
  final NotificationStatus status;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'read_at')
  final DateTime? readAt;
  @JsonKey(name: 'archived_at')
  final DateTime? archivedAt;
  @JsonKey(name: 'expires_at')
  final DateTime? expiresAt;
  final String? icon;
  @JsonKey(name: 'image_url')
  final String? imageUrl;
  final List<NotificationAction> actions;
  final Map<String, dynamic> context;
  @JsonKey(name: 'source_module')
  final String? sourceModule;
  @JsonKey(name: 'source_action')
  final String? sourceAction;

  NotificationModel({
    required this.id,
    required this.notificationId,
    required this.userId,
    required this.userEmail,
    required this.title,
    required this.message,
    required this.type,
    required this.category,
    required this.priority,
    required this.status,
    required this.createdAt,
    this.readAt,
    this.archivedAt,
    this.expiresAt,
    this.icon,
    this.imageUrl,
    this.actions = const [],
    this.context = const {},
    this.sourceModule,
    this.sourceAction,
  });

  // 📋 REF: API_INTEGRATION_GUIDE.md - Frontend Models & ID Mapping
  // ⚠️  CRÍTICO: Mapear _id a id, NO usar códigos de entidad para navegación
  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final notification = _$NotificationModelFromJson(json);
    return NotificationModel(
      id: json['_id'] ?? json['id'] ?? '',
      notificationId: notification.notificationId,
      userId: notification.userId,
      userEmail: notification.userEmail,
      title: notification.title,
      message: notification.message,
      type: notification.type,
      category: notification.category,
      priority: notification.priority,
      status: notification.status,
      createdAt: notification.createdAt,
      readAt: notification.readAt,
      archivedAt: notification.archivedAt,
      expiresAt: notification.expiresAt,
      icon: notification.icon,
      imageUrl: notification.imageUrl,
      actions: notification.actions,
      context: notification.context,
      sourceModule: notification.sourceModule,
      sourceAction: notification.sourceAction,
    );
  }

  Map<String, dynamic> toJson() => _$NotificationModelToJson(this);

  NotificationModel copyWith({
    String? id,
    String? notificationId,
    String? userId,
    String? userEmail,
    String? title,
    String? message,
    NotificationType? type,
    NotificationCategory? category,
    NotificationPriority? priority,
    NotificationStatus? status,
    DateTime? createdAt,
    DateTime? readAt,
    DateTime? archivedAt,
    DateTime? expiresAt,
    String? icon,
    String? imageUrl,
    List<NotificationAction>? actions,
    Map<String, dynamic>? context,
    String? sourceModule,
    String? sourceAction,
  }) {
    return NotificationModel(
      id: this.id,
      notificationId: notificationId ?? this.notificationId,
      userId: userId ?? this.userId,
      userEmail: userEmail ?? this.userEmail,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
      archivedAt: archivedAt ?? this.archivedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      icon: icon ?? this.icon,
      imageUrl: imageUrl ?? this.imageUrl,
      actions: actions ?? this.actions,
      context: context ?? this.context,
      sourceModule: sourceModule ?? this.sourceModule,
      sourceAction: sourceAction ?? this.sourceAction,
    );
  }
}

@JsonSerializable()
class NotificationListResponse {
  final List<NotificationModel> notifications;
  final int total;
  @JsonKey(name: 'unread_count')
  final int unreadCount;
  final int page;
  @JsonKey(name: 'per_page')
  final int perPage;
  @JsonKey(name: 'total_pages')
  final int totalPages;

  NotificationListResponse({
    required this.notifications,
    required this.total,
    required this.unreadCount,
    required this.page,
    required this.perPage,
    required this.totalPages,
  });

  factory NotificationListResponse.fromJson(Map<String, dynamic> json) =>
      _$NotificationListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationListResponseToJson(this);
}

@JsonSerializable()
class NotificationStats {
  @JsonKey(name: 'total_notifications')
  final int totalNotifications;
  @JsonKey(name: 'unread_count')
  final int unreadCount;
  @JsonKey(name: 'read_count')
  final int readCount;
  @JsonKey(name: 'archived_count')
  final int archivedCount;
  @JsonKey(name: 'by_category')
  final Map<String, int> byCategory;
  @JsonKey(name: 'by_type')
  final Map<String, int> byType;
  @JsonKey(name: 'by_priority')
  final Map<String, int> byPriority;

  NotificationStats({
    required this.totalNotifications,
    required this.unreadCount,
    required this.readCount,
    required this.archivedCount,
    required this.byCategory,
    required this.byType,
    required this.byPriority,
  });

  factory NotificationStats.fromJson(Map<String, dynamic> json) =>
      _$NotificationStatsFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationStatsToJson(this);
}

@JsonSerializable()
class NotificationSettings {
  @JsonKey(name: 'user_id')
  final String userId;
  @JsonKey(name: 'user_email')
  final String userEmail;
  @JsonKey(name: 'categories_enabled')
  final Map<String, bool> categoriesEnabled;
  @JsonKey(name: 'types_enabled')
  final Map<String, bool> typesEnabled;
  @JsonKey(name: 'priorities_enabled')
  final Map<String, bool> prioritiesEnabled;
  @JsonKey(name: 'push_enabled')
  final bool pushEnabled;
  @JsonKey(name: 'email_enabled')
  final bool emailEnabled;
  @JsonKey(name: 'browser_enabled')
  final bool browserEnabled;
  @JsonKey(name: 'quiet_hours_enabled')
  final bool quietHoursEnabled;
  @JsonKey(name: 'quiet_hours_start')
  final String? quietHoursStart;
  @JsonKey(name: 'quiet_hours_end')
  final String? quietHoursEnd;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  NotificationSettings({
    required this.userId,
    required this.userEmail,
    required this.categoriesEnabled,
    required this.typesEnabled,
    required this.prioritiesEnabled,
    required this.pushEnabled,
    required this.emailEnabled,
    required this.browserEnabled,
    required this.quietHoursEnabled,
    this.quietHoursStart,
    this.quietHoursEnd,
    required this.createdAt,
    required this.updatedAt,
  });

  factory NotificationSettings.fromJson(Map<String, dynamic> json) =>
      _$NotificationSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationSettingsToJson(this);
}

@JsonSerializable()
class CreateNotificationRequest {
  @JsonKey(name: 'user_id')
  final String userId;
  final String title;
  final String message;
  final NotificationType type;
  final NotificationCategory category;
  final NotificationPriority priority;
  final String? icon;
  @JsonKey(name: 'image_url')
  final String? imageUrl;
  final List<NotificationAction> actions;
  final Map<String, dynamic> context;
  @JsonKey(name: 'source_module')
  final String? sourceModule;
  @JsonKey(name: 'source_action')
  final String? sourceAction;
  @JsonKey(name: 'expires_at')
  final DateTime? expiresAt;

  CreateNotificationRequest({
    required this.userId,
    required this.title,
    required this.message,
    this.type = NotificationType.info,
    this.category = NotificationCategory.general,
    this.priority = NotificationPriority.medium,
    this.icon,
    this.imageUrl,
    this.actions = const [],
    this.context = const {},
    this.sourceModule,
    this.sourceAction,
    this.expiresAt,
  });

  factory CreateNotificationRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateNotificationRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateNotificationRequestToJson(this);
}

@JsonSerializable()
class NotificationFilters {
  final NotificationStatus? status;
  final NotificationCategory? category;
  final NotificationType? type;
  final NotificationPriority? priority;
  @JsonKey(name: 'date_from')
  final DateTime? dateFrom;
  @JsonKey(name: 'date_to')
  final DateTime? dateTo;
  @JsonKey(name: 'source_module')
  final String? sourceModule;
  final int page;
  @JsonKey(name: 'per_page')
  final int perPage;
  @JsonKey(name: 'include_archived')
  final bool includeArchived;
  @JsonKey(name: 'include_expired')
  final bool includeExpired;

  NotificationFilters({
    this.status,
    this.category,
    this.type,
    this.priority,
    this.dateFrom,
    this.dateTo,
    this.sourceModule,
    this.page = 1,
    this.perPage = 20,
    this.includeArchived = false,
    this.includeExpired = false,
  });

  factory NotificationFilters.fromJson(Map<String, dynamic> json) =>
      _$NotificationFiltersFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationFiltersToJson(this);

  Map<String, dynamic> toQueryParameters() {
    final params = <String, dynamic>{};
    
    if (status != null) params['status'] = status!.name;
    if (category != null) params['category'] = category!.name;
    if (type != null) params['type'] = type!.name;
    if (priority != null) params['priority'] = priority!.name;
    if (dateFrom != null) params['date_from'] = dateFrom!.toIso8601String();
    if (dateTo != null) params['date_to'] = dateTo!.toIso8601String();
    if (sourceModule != null) params['source_module'] = sourceModule!;
    
    params['page'] = page;
    params['per_page'] = perPage;
    params['include_archived'] = includeArchived;
    params['include_expired'] = includeExpired;
    
    return params;
  }
}
