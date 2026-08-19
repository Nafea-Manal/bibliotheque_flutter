// =============================================================================
// Modèle ActivityLog — journal d'activité pour le suivi des actions du gérant.
// Chaque action (ajout/suppression de livre, changement de catégorie, etc.)
// est enregistrée avec l'acteur, la date et une description.
// =============================================================================

import '../utils/firestore_json.dart';

enum ActivityType {
  bookAdded,
  bookUpdated,
  bookDeleted,
  categoryChanged,
  reservationChanged,
  borrowChanged,
  seedDatabase
}

class ActivityLog {
  const ActivityLog({
    required this.id,
    required this.actorId,
    required this.actorName,
    required this.actorRole,
    required this.actionType,
    required this.title,
    required this.description,
    required this.createdAt,
    this.targetId = '',
    this.targetType = '',
  });

  final String id;
  final String actorId;
  final String actorName;
  final String actorRole;
  final ActivityType actionType;
  final String title;
  final String description;
  final DateTime createdAt;
  final String targetId;
  final String targetType;

  ActivityLog copyWith({String? title, String? description}) => ActivityLog(
        id: id,
        actorId: actorId,
        actorName: actorName,
        actorRole: actorRole,
        actionType: actionType,
        title: title ?? this.title,
        description: description ?? this.description,
        createdAt: createdAt,
        targetId: targetId,
        targetType: targetType,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'actorId': actorId,
        'actorName': actorName,
        'actorRole': actorRole,
        'actionType': actionType.name,
        'title': title,
        'description': description,
        'createdAt': writeDate(createdAt),
        'targetId': targetId,
        'targetType': targetType,
      };

  factory ActivityLog.fromJson(Map<dynamic, dynamic> json) => ActivityLog(
        id: json['id'] as String? ?? '',
        actorId: json['actorId'] as String? ?? '',
        actorName: json['actorName'] as String? ?? '',
        actorRole: json['actorRole'] as String? ?? '',
        actionType: ActivityType.values.firstWhere(
            (type) => type.name == (json['actionType'] ?? json['type']),
            orElse: () => ActivityType.bookUpdated),
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        createdAt: readDate(json['createdAt']),
        targetId: json['targetId'] as String? ?? '',
        targetType: json['targetType'] as String? ?? '',
      );
}
