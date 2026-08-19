// =============================================================================
// Modèle Loan — représente un emprunt de livre par un utilisateur.
// Durée par défaut : 14 jours. Calcule automatiquement si le prêt
// est en retard (isOverdue) ou à retourner aujourd'hui (isDueToday).
// Hérité par BorrowRecord pour la gestion des historiques.
// =============================================================================

import '../utils/firestore_json.dart';

enum BorrowStatus { active, returned, overdue }

class Loan {
  Loan({
    required this.id,
    required this.bookId,
    required this.bookTitle,
    required this.userId,
    required this.userName,
    required this.borrowedAt,
    DateTime? dueAt,
    this.returnedAt,
  }) : dueAt = dueAt ?? borrowedAt.add(const Duration(days: 14));

  final String id;
  final String bookId;
  final String bookTitle;
  final String userId;
  final String userName;
  final DateTime borrowedAt;
  final DateTime dueAt;
  final DateTime? returnedAt;

  bool get isActive => returnedAt == null;
  bool get isOverdue => isActive && DateTime.now().isAfter(dueAt);
  bool get isDueToday {
    final now = DateTime.now();
    return isActive &&
        now.year == dueAt.year &&
        now.month == dueAt.month &&
        now.day == dueAt.day;
  }

  Loan copyWith({DateTime? dueAt, DateTime? returnedAt}) {
    return Loan(
      id: id,
      bookId: bookId,
      bookTitle: bookTitle,
      userId: userId,
      userName: userName,
      borrowedAt: borrowedAt,
      dueAt: dueAt ?? this.dueAt,
      returnedAt: returnedAt ?? this.returnedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'bookId': bookId,
        'bookTitle': bookTitle,
        'userId': userId,
        'userName': userName,
        'borrowedAt': writeDate(borrowedAt),
        'dueAt': writeDate(dueAt),
        'dueDate': writeDate(dueAt),
        'returnedAt': returnedAt == null ? null : writeDate(returnedAt!),
        'status': returnedAt == null
            ? (isOverdue ? 'overdue' : 'active')
            : 'returned',
      };

  Map<String, dynamic> toMap() => toJson();

  factory Loan.fromJson(Map<dynamic, dynamic> map) {
    final borrowedAt = readDate(map['borrowedAt']);
    return Loan(
      id: map['id'] as String,
      bookId: map['bookId'] as String,
      bookTitle: map['bookTitle'] as String? ?? '',
      userId: map['userId'] as String,
      userName: map['userName'] as String? ?? '',
      borrowedAt: borrowedAt,
      dueAt: map['dueDate'] != null || map['dueAt'] != null
          ? readDate(map['dueDate'] ?? map['dueAt'])
          : borrowedAt.add(const Duration(days: 14)),
      returnedAt:
          map['returnedAt'] == null ? null : readDate(map['returnedAt']),
    );
  }

  factory Loan.fromMap(Map<dynamic, dynamic> map) => Loan.fromJson(map);
}
