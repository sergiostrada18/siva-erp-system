// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationAction _$NotificationActionFromJson(Map<String, dynamic> json) =>
    NotificationAction(
      label: json['label'] as String,
      actionType: json['action_type'] as String,
      actionData: json['action_data'] as Map<String, dynamic>,
      icon: json['icon'] as String?,
    );

Map<String, dynamic> _$NotificationActionToJson(NotificationAction instance) =>
    <String, dynamic>{
      'label': instance.label,
      'action_type': instance.actionType,
      'action_data': instance.actionData,
      'icon': instance.icon,
    };

NotificationModel _$NotificationModelFromJson(Map<String, dynamic> json) =>
    NotificationModel(
      id: json['id'] as String,
      notificationId: json['notification_id'] as String,
      userId: json['user_id'] as String,
      userEmail: json['user_email'] as String,
      title: json['title'] as String,
      message: json['message'] as String,
      type: $enumDecode(_$NotificationTypeEnumMap, json['type']),
      category: $enumDecode(_$NotificationCategoryEnumMap, json['category']),
      priority: $enumDecode(_$NotificationPriorityEnumMap, json['priority']),
      status: $enumDecode(_$NotificationStatusEnumMap, json['status']),
      createdAt: DateTime.parse(json['created_at'] as String),
      readAt: json['read_at'] == null
          ? null
          : DateTime.parse(json['read_at'] as String),
      archivedAt: json['archived_at'] == null
          ? null
          : DateTime.parse(json['archived_at'] as String),
      expiresAt: json['expires_at'] == null
          ? null
          : DateTime.parse(json['expires_at'] as String),
      icon: json['icon'] as String?,
      imageUrl: json['image_url'] as String?,
      actions:
          (json['actions'] as List<dynamic>?)
              ?.map(
                (e) => NotificationAction.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      context: json['context'] as Map<String, dynamic>? ?? const {},
      sourceModule: json['source_module'] as String?,
      sourceAction: json['source_action'] as String?,
    );

Map<String, dynamic> _$NotificationModelToJson(NotificationModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'notification_id': instance.notificationId,
      'user_id': instance.userId,
      'user_email': instance.userEmail,
      'title': instance.title,
      'message': instance.message,
      'type': _$NotificationTypeEnumMap[instance.type]!,
      'category': _$NotificationCategoryEnumMap[instance.category]!,
      'priority': _$NotificationPriorityEnumMap[instance.priority]!,
      'status': _$NotificationStatusEnumMap[instance.status]!,
      'created_at': instance.createdAt.toIso8601String(),
      'read_at': instance.readAt?.toIso8601String(),
      'archived_at': instance.archivedAt?.toIso8601String(),
      'expires_at': instance.expiresAt?.toIso8601String(),
      'icon': instance.icon,
      'image_url': instance.imageUrl,
      'actions': instance.actions,
      'context': instance.context,
      'source_module': instance.sourceModule,
      'source_action': instance.sourceAction,
    };

const _$NotificationTypeEnumMap = {
  NotificationType.info: 'info',
  NotificationType.warning: 'warning',
  NotificationType.error: 'error',
  NotificationType.success: 'success',
  NotificationType.urgent: 'urgent',
};

const _$NotificationCategoryEnumMap = {
  NotificationCategory.system: 'system',
  NotificationCategory.procurement: 'procurement',
  NotificationCategory.inventory: 'inventory',
  NotificationCategory.hr: 'hr',
  NotificationCategory.it: 'it',
  NotificationCategory.finance: 'finance',
  NotificationCategory.general: 'general',
};

const _$NotificationPriorityEnumMap = {
  NotificationPriority.low: 'low',
  NotificationPriority.medium: 'medium',
  NotificationPriority.high: 'high',
  NotificationPriority.urgent: 'urgent',
};

const _$NotificationStatusEnumMap = {
  NotificationStatus.unread: 'unread',
  NotificationStatus.read: 'read',
  NotificationStatus.archived: 'archived',
};

NotificationListResponse _$NotificationListResponseFromJson(
  Map<String, dynamic> json,
) => NotificationListResponse(
  notifications: (json['notifications'] as List<dynamic>)
      .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  total: (json['total'] as num).toInt(),
  unreadCount: (json['unread_count'] as num).toInt(),
  page: (json['page'] as num).toInt(),
  perPage: (json['per_page'] as num).toInt(),
  totalPages: (json['total_pages'] as num).toInt(),
);

Map<String, dynamic> _$NotificationListResponseToJson(
  NotificationListResponse instance,
) => <String, dynamic>{
  'notifications': instance.notifications,
  'total': instance.total,
  'unread_count': instance.unreadCount,
  'page': instance.page,
  'per_page': instance.perPage,
  'total_pages': instance.totalPages,
};

NotificationStats _$NotificationStatsFromJson(Map<String, dynamic> json) =>
    NotificationStats(
      totalNotifications: (json['total_notifications'] as num).toInt(),
      unreadCount: (json['unread_count'] as num).toInt(),
      readCount: (json['read_count'] as num).toInt(),
      archivedCount: (json['archived_count'] as num).toInt(),
      byCategory: Map<String, int>.from(json['by_category'] as Map),
      byType: Map<String, int>.from(json['by_type'] as Map),
      byPriority: Map<String, int>.from(json['by_priority'] as Map),
    );

Map<String, dynamic> _$NotificationStatsToJson(NotificationStats instance) =>
    <String, dynamic>{
      'total_notifications': instance.totalNotifications,
      'unread_count': instance.unreadCount,
      'read_count': instance.readCount,
      'archived_count': instance.archivedCount,
      'by_category': instance.byCategory,
      'by_type': instance.byType,
      'by_priority': instance.byPriority,
    };

NotificationSettings _$NotificationSettingsFromJson(
  Map<String, dynamic> json,
) => NotificationSettings(
  userId: json['user_id'] as String,
  userEmail: json['user_email'] as String,
  categoriesEnabled: Map<String, bool>.from(json['categories_enabled'] as Map),
  typesEnabled: Map<String, bool>.from(json['types_enabled'] as Map),
  prioritiesEnabled: Map<String, bool>.from(json['priorities_enabled'] as Map),
  pushEnabled: json['push_enabled'] as bool,
  emailEnabled: json['email_enabled'] as bool,
  browserEnabled: json['browser_enabled'] as bool,
  quietHoursEnabled: json['quiet_hours_enabled'] as bool,
  quietHoursStart: json['quiet_hours_start'] as String?,
  quietHoursEnd: json['quiet_hours_end'] as String?,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$NotificationSettingsToJson(
  NotificationSettings instance,
) => <String, dynamic>{
  'user_id': instance.userId,
  'user_email': instance.userEmail,
  'categories_enabled': instance.categoriesEnabled,
  'types_enabled': instance.typesEnabled,
  'priorities_enabled': instance.prioritiesEnabled,
  'push_enabled': instance.pushEnabled,
  'email_enabled': instance.emailEnabled,
  'browser_enabled': instance.browserEnabled,
  'quiet_hours_enabled': instance.quietHoursEnabled,
  'quiet_hours_start': instance.quietHoursStart,
  'quiet_hours_end': instance.quietHoursEnd,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
};

CreateNotificationRequest _$CreateNotificationRequestFromJson(
  Map<String, dynamic> json,
) => CreateNotificationRequest(
  userId: json['user_id'] as String,
  title: json['title'] as String,
  message: json['message'] as String,
  type:
      $enumDecodeNullable(_$NotificationTypeEnumMap, json['type']) ??
      NotificationType.info,
  category:
      $enumDecodeNullable(_$NotificationCategoryEnumMap, json['category']) ??
      NotificationCategory.general,
  priority:
      $enumDecodeNullable(_$NotificationPriorityEnumMap, json['priority']) ??
      NotificationPriority.medium,
  icon: json['icon'] as String?,
  imageUrl: json['image_url'] as String?,
  actions:
      (json['actions'] as List<dynamic>?)
          ?.map((e) => NotificationAction.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  context: json['context'] as Map<String, dynamic>? ?? const {},
  sourceModule: json['source_module'] as String?,
  sourceAction: json['source_action'] as String?,
  expiresAt: json['expires_at'] == null
      ? null
      : DateTime.parse(json['expires_at'] as String),
);

Map<String, dynamic> _$CreateNotificationRequestToJson(
  CreateNotificationRequest instance,
) => <String, dynamic>{
  'user_id': instance.userId,
  'title': instance.title,
  'message': instance.message,
  'type': _$NotificationTypeEnumMap[instance.type]!,
  'category': _$NotificationCategoryEnumMap[instance.category]!,
  'priority': _$NotificationPriorityEnumMap[instance.priority]!,
  'icon': instance.icon,
  'image_url': instance.imageUrl,
  'actions': instance.actions,
  'context': instance.context,
  'source_module': instance.sourceModule,
  'source_action': instance.sourceAction,
  'expires_at': instance.expiresAt?.toIso8601String(),
};

NotificationFilters _$NotificationFiltersFromJson(Map<String, dynamic> json) =>
    NotificationFilters(
      status: $enumDecodeNullable(_$NotificationStatusEnumMap, json['status']),
      category: $enumDecodeNullable(
        _$NotificationCategoryEnumMap,
        json['category'],
      ),
      type: $enumDecodeNullable(_$NotificationTypeEnumMap, json['type']),
      priority: $enumDecodeNullable(
        _$NotificationPriorityEnumMap,
        json['priority'],
      ),
      dateFrom: json['date_from'] == null
          ? null
          : DateTime.parse(json['date_from'] as String),
      dateTo: json['date_to'] == null
          ? null
          : DateTime.parse(json['date_to'] as String),
      sourceModule: json['source_module'] as String?,
      page: (json['page'] as num?)?.toInt() ?? 1,
      perPage: (json['per_page'] as num?)?.toInt() ?? 20,
      includeArchived: json['include_archived'] as bool? ?? false,
      includeExpired: json['include_expired'] as bool? ?? false,
    );

Map<String, dynamic> _$NotificationFiltersToJson(
  NotificationFilters instance,
) => <String, dynamic>{
  'status': _$NotificationStatusEnumMap[instance.status],
  'category': _$NotificationCategoryEnumMap[instance.category],
  'type': _$NotificationTypeEnumMap[instance.type],
  'priority': _$NotificationPriorityEnumMap[instance.priority],
  'date_from': instance.dateFrom?.toIso8601String(),
  'date_to': instance.dateTo?.toIso8601String(),
  'source_module': instance.sourceModule,
  'page': instance.page,
  'per_page': instance.perPage,
  'include_archived': instance.includeArchived,
  'include_expired': instance.includeExpired,
};
