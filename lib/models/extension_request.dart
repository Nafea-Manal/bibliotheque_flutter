// =============================================================================
// Modèle ExtensionRequest — demande de prolongation de prêt par un étudiant.
// L'étudiant peut demander +7 jours. Le gérant accepte ou refuse.
// =============================================================================

import '../utils/firestore_json.dart';

enum ExtensionRequestStatus { pending, accepted, refused }

class ExtensionRequest {
  const ExtensionRequest({
    required this.id,
    required this.loanId,
    required this.bookId,
    required this.bookTitle,
    required this.userId,
    required this.userName,
    required this.requestedAt,
    this.status = ExtensionRequestStatus.pending,
    this.days = 7,
    this.resolvedAt,
  });

  final String id;
  final String loanId;
  final String bookId;
  final String bookTitle;
  final String userId;
  final String userName;
  final DateTime requestedAt;
  final ExtensionRequestStatus status;
  final int days;
  final DateTime? resolvedAt;

  bool get isPending => status == ExtensionRequestStatus.pending;

  ExtensionRequest copyWith({
    ExtensionRequestStatus? status,
    DateTime? resolvedAt,
  }) {
    return ExtensionRequest(
      id: id,
      loanId: loanId,
      bookId: bookId,
      bookTitle: bookTitle,
      userId: userId,
      userName: userName,
      requestedAt: requestedAt,
      status: status ?? this.status,
      days: days,
      resolvedAt: resolvedAt ?? this.resolvedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'loanId': loanId,
        'bookId': bookId,
        'bookTitle': bookTitle,
        'userId': userId,
        'userName': userName,
        'requestedAt': writeDate(requestedAt),
        'status': status.name,
        'days': days,
        'resolvedAt': resolvedAt == null ? null : writeDate(resolvedAt!),
      };

  factory ExtensionRequest.fromJson(Map<dynamic, dynamic> map) {
    return ExtensionRequest(
      id: map['id'] as String? ?? '',
      loanId: map['loanId'] as String? ?? '',
      bookId: map['bookId'] as String? ?? '',
      bookTitle: map['bookTitle'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      userName: map['userName'] as String? ?? '',
      requestedAt: readDate(map['requestedAt']),
      status: ExtensionRequestStatus.values.firstWhere(
        (status) => status.name == map['status'],
        orElse: () => ExtensionRequestStatus.pending,
      ),
      days: map['days'] as int? ?? 7,
      resolvedAt:
          map['resolvedAt'] == null ? null : readDate(map['resolvedAt']),
    );
  }
}
