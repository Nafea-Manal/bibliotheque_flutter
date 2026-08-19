// =============================================================================
// Modèle Category — catégorie thématique pour classer les livres.
// Utilisé dans le filtre par catégorie et la gestion par le manager.
// =============================================================================

import '../utils/firestore_json.dart';

class Category {
  const Category({
    required this.id,
    required this.name,
    required this.createdAt,
    this.description = '',
    this.updatedAt,
  });

  final String id;
  final String name;
  final String description;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Category copyWith({String? name, String? description, DateTime? updatedAt}) {
    return Category(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'createdAt': writeDate(createdAt),
        'updatedAt': writeDate(updatedAt ?? createdAt),
      };

  Map<String, dynamic> toMap() => toJson();

  factory Category.fromJson(Map<dynamic, dynamic> map) {
    return Category(
      id: map['id'] as String,
      name: map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      createdAt: readDate(map['createdAt']),
      updatedAt: map['updatedAt'] == null ? null : readDate(map['updatedAt']),
    );
  }

  factory Category.fromMap(Map<dynamic, dynamic> map) => Category.fromJson(map);
}
