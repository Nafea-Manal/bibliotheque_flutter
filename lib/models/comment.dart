// =============================================================================
// Modèle Comment — avis laissé par un utilisateur sur un livre.
// Utilisé dans la section "Avis et commentaires" du détail livre.
// Review est une sous-classe qui hérite de Comment.
// =============================================================================

import '../utils/firestore_json.dart';

class Comment {
  const Comment({
    required this.id,
    required this.bookId,
    required this.userId,
    required this.userName,
    required this.comment,
    required this.createdAt,
  });

  final String id;
  final String bookId;
  final String userId;
  final String userName;
  final String comment;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'bookId': bookId,
        'userId': userId,
        'userName': userName,
        'comment': comment,
        'rating': 5,
        'createdAt': writeDate(createdAt),
      };

  Map<String, dynamic> toMap() => toJson();

  factory Comment.fromJson(Map<dynamic, dynamic> map) {
    return Comment(
      id: map['id'] as String? ?? '',
      bookId: map['bookId'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      userName: map['userName'] as String? ?? 'Utilisateur',
      comment: map['comment'] as String? ?? '',
      createdAt: readDate(map['createdAt']),
    );
  }

  factory Comment.fromMap(Map<dynamic, dynamic> map) => Comment.fromJson(map);
}
