// =============================================================================
// Modèle InternalNotification — notification interne envoyée aux étudiants
// par le gérant (alertes, infos, rappels de retard).
// =============================================================================

import '../utils/firestore_json.dart';

enum NotificationType { info, reservation, borrow, overdue, management }

class InternalNotification {
  const InternalNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
    this.userId = 'all_students',
    this.type = NotificationType.info,
    this.actionBy = '',
    this.relatedBookId = '',
    this.relatedCategoryId = '',
    this.read = false,
  });

  final String id;
  final String title;
  final String message;
  final DateTime createdAt;
  final String userId;
  final NotificationType type;
  final String actionBy;
  final String relatedBookId;
  final String relatedCategoryId;
  final bool read;

  InternalNotification copyWith({bool? read}) {
    return InternalNotification(
      id: id,
      title: title,
      message: message,
      createdAt: createdAt,
      userId: userId,
      type: type,
      actionBy: actionBy,
      relatedBookId: relatedBookId,
      relatedCategoryId: relatedCategoryId,
      read: read ?? this.read,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'message': message,
        'userId': userId,
        'type': type.name,
        'isRead': read,
        'createdAt': writeDate(createdAt),
        'read': read,
        'actionBy': actionBy,
        'relatedBookId': relatedBookId,
        'relatedCategoryId': relatedCategoryId,
      };

  Map<String, dynamic> toMap() => toJson();

  factory InternalNotification.fromJson(Map<dynamic, dynamic> map) {
    return InternalNotification(
      id: map['id'] as String,
      title: map['title'] as String? ?? '',
      message: map['message'] as String? ?? '',
      createdAt: readDate(map['createdAt']),
      userId: map['userId'] as String? ?? 'all_students',
      type: NotificationType.values.firstWhere(
          (type) => type.name == map['type'],
          orElse: () => NotificationType.info),
      actionBy: map['actionBy'] as String? ?? '',
      relatedBookId: map['relatedBookId'] as String? ?? '',
      relatedCategoryId: map['relatedCategoryId'] as String? ?? '',
      read: map['isRead'] as bool? ?? map['read'] as bool? ?? false,
    );
  }

  factory InternalNotification.fromMap(Map<dynamic, dynamic> map) =>
      InternalNotification.fromJson(map);
}
