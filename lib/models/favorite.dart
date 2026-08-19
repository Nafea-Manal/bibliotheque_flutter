// =============================================================================
// Modèle Favorite — association entre un utilisateur et un livre favori.
// Permet à l'étudiant de marquer ses livres préférés pour y accéder vite.
// =============================================================================

import '../utils/firestore_json.dart';

class Favorite {
  const Favorite({
    required this.id,
    required this.userId,
    required this.bookId,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String bookId;
  final DateTime createdAt;

  Favorite copyWith({DateTime? createdAt}) => Favorite(
        id: id,
        userId: userId,
        bookId: bookId,
        createdAt: createdAt ?? this.createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'bookId': bookId,
        'createdAt': writeDate(createdAt),
      };

  factory Favorite.fromJson(Map<dynamic, dynamic> json) => Favorite(
        id: json['id'] as String? ?? '',
        userId: json['userId'] as String? ?? '',
        bookId: json['bookId'] as String? ?? '',
        createdAt: readDate(json['createdAt']),
      );
}
