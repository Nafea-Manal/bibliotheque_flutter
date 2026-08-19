// =============================================================================
// Modèle Book — représente un ouvrage dans la bibliothèque.
// Inclut le statut (disponible, emprunté, réservé, en retard),
// les métadonnées (titre, auteur, catégorie) et le compteur de copies.
// Serialization JSON préparée pour une future migration Firestore.
// =============================================================================

enum BookStatus { available, borrowed, reserved, overdue }

extension BookStatusLabel on BookStatus {
  String get label => switch (this) {
        BookStatus.available => 'Disponible',
        BookStatus.borrowed => 'Emprunte',
        BookStatus.reserved => 'Reserve',
        BookStatus.overdue => 'En retard',
      };
}

class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.description,
    this.code = '',
    this.coverUrl = '',
    this.categoryId = '',
    this.language = 'Francais',
    this.pages = 0,
    this.publicationYear = 0,
    this.totalCopies = 1,
    this.availableCopies = 1,
    this.createdAt,
    this.updatedAt,
    this.borrowedByUserId,
    this.reservedByUserId,
    this.likes = 0,
    this.dislikes = 0,
  });

  final String id;
  final String title;
  final String author;
  final String category;
  final String description;
  final String code;
  final String coverUrl;
  final String categoryId;
  final String language;
  final int pages;
  final int publicationYear;
  final int totalCopies;
  final int availableCopies;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? borrowedByUserId;
  final String? reservedByUserId;
  final int likes;
  final int dislikes;

  BookStatus get status {
    if (reservedByUserId != null) return BookStatus.reserved;
    if (availableCopies <= 0 || borrowedByUserId != null) {
      return BookStatus.borrowed;
    }
    return BookStatus.available;
  }

  bool get isAvailable => status == BookStatus.available;

  Book copyWith({
    String? id,
    String? title,
    String? author,
    String? category,
    String? description,
    String? code,
    String? coverUrl,
    String? categoryId,
    String? language,
    int? pages,
    int? publicationYear,
    int? totalCopies,
    int? availableCopies,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? borrowedByUserId,
    String? reservedByUserId,
    bool clearBorrower = false,
    bool clearReservation = false,
    int? likes,
    int? dislikes,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      category: category ?? this.category,
      description: description ?? this.description,
      code: code ?? this.code,
      coverUrl: coverUrl ?? this.coverUrl,
      categoryId: categoryId ?? this.categoryId,
      language: language ?? this.language,
      pages: pages ?? this.pages,
      publicationYear: publicationYear ?? this.publicationYear,
      totalCopies: totalCopies ?? this.totalCopies,
      availableCopies: availableCopies ?? this.availableCopies,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      borrowedByUserId:
          clearBorrower ? null : borrowedByUserId ?? this.borrowedByUserId,
      reservedByUserId:
          clearReservation ? null : reservedByUserId ?? this.reservedByUserId,
      likes: likes ?? this.likes,
      dislikes: dislikes ?? this.dislikes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'author': author,
        'category': category,
        'categoryName': category,
        'description': description,
        'code': code,
        'coverUrl': coverUrl,
        'categoryId': categoryId,
        'language': language,
        'pages': pages,
        'publicationYear': publicationYear,
        'status': status.name,
        'totalCopies': totalCopies,
        'availableCopies': availableCopies,
        'borrowedByUserId': borrowedByUserId,
        'reservedByUserId': reservedByUserId,
        'likes': likes,
        'dislikes': dislikes,
        'likesCount': likes,
        'dislikesCount': dislikes,
        'createdAt': createdAt?.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
      };

  Map<String, dynamic> toMap() => toJson();

  factory Book.fromJson(Map<dynamic, dynamic> map) {
    return Book(
      id: map['id'] as String,
      title: map['title'] as String? ?? '',
      author: map['author'] as String? ?? '',
      category: map['categoryName'] as String? ??
          map['category'] as String? ??
          'General',
      description: map['description'] as String? ?? '',
      code: map['code'] as String? ?? '',
      coverUrl: map['coverUrl'] as String? ?? '',
      categoryId: map['categoryId'] as String? ?? '',
      language: map['language'] as String? ?? 'Francais',
      pages: map['pages'] as int? ?? 0,
      publicationYear: map['publicationYear'] as int? ?? 0,
      totalCopies: map['totalCopies'] as int? ?? 1,
      availableCopies: map['availableCopies'] as int? ??
          (map['status'] == 'borrowed' ? 0 : 1),
      createdAt: map['createdAt'] is String
          ? DateTime.tryParse(map['createdAt'] as String)
          : null,
      updatedAt: map['updatedAt'] is String
          ? DateTime.tryParse(map['updatedAt'] as String)
          : null,
      borrowedByUserId: map['borrowedByUserId'] as String?,
      reservedByUserId: map['reservedByUserId'] as String?,
      likes: map['likesCount'] as int? ?? map['likes'] as int? ?? 0,
      dislikes: map['dislikesCount'] as int? ?? map['dislikes'] as int? ?? 0,
    );
  }

  factory Book.fromMap(Map<dynamic, dynamic> map) => Book.fromJson(map);
}
