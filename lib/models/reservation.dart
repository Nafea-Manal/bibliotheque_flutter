// =============================================================================
// Modèle Reservation — file d'attente pour un livre indisponible.
// Chaque réservation a une position dans la file (queuePosition).
// Le gérant peut accepter, rejeter ou annuler une réservation.
// =============================================================================

import '../utils/firestore_json.dart';

enum ReservationStatus { waiting, accepted, rejected, cancelled, expired }

extension ReservationStatusLabel on ReservationStatus {
  String get label => switch (this) {
        ReservationStatus.waiting => 'En attente',
        ReservationStatus.accepted => 'Acceptée',
        ReservationStatus.rejected => 'Refusée',
        ReservationStatus.cancelled => 'Annulée',
        ReservationStatus.expired => 'Expirée',
      };
}

class Reservation {
  const Reservation({
    required this.id,
    required this.bookId,
    required this.bookTitle,
    required this.userId,
    required this.userName,
    required this.reservedAt,
    required this.queuePosition,
    this.bookCode = '',
    this.userEmail = '',
    this.status = ReservationStatus.waiting,
    this.processedAt,
    this.processedBy = '',
    this.managerNote = '',
  });

  final String id;
  final String bookId;
  final String bookTitle;
  final String bookCode;
  final String userId;
  final String userName;
  final String userEmail;
  final DateTime reservedAt;
  final int queuePosition;
  final ReservationStatus status;
  final DateTime? processedAt;
  final String processedBy;
  final String managerNote;

  bool get isWaiting => status == ReservationStatus.waiting;
  bool get isActive => isWaiting;
  bool get isProcessed => processedAt != null || !isWaiting;

  Reservation copyWith({
    int? queuePosition,
    ReservationStatus? status,
    DateTime? processedAt,
    String? processedBy,
    String? managerNote,
    bool clearProcessedAt = false,
  }) {
    return Reservation(
      id: id,
      bookId: bookId,
      bookTitle: bookTitle,
      bookCode: bookCode,
      userId: userId,
      userName: userName,
      userEmail: userEmail,
      reservedAt: reservedAt,
      queuePosition: queuePosition ?? this.queuePosition,
      status: status ?? this.status,
      processedAt: clearProcessedAt ? null : processedAt ?? this.processedAt,
      processedBy: processedBy ?? this.processedBy,
      managerNote: managerNote ?? this.managerNote,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'bookId': bookId,
        'bookTitle': bookTitle,
        'bookCode': bookCode,
        'userId': userId,
        'userName': userName,
        'userEmail': userEmail,
        'reservedAt': writeDate(reservedAt),
        'queuePosition': queuePosition,
        'status': status.name,
        'isActive': isActive,
        'processedAt': processedAt == null ? null : writeDate(processedAt!),
        'processedBy': processedBy,
        'managerNote': managerNote,
      };

  Map<String, dynamic> toMap() => toJson();

  factory Reservation.fromJson(Map<dynamic, dynamic> map) {
    final legacyActive = map['isActive'] as bool?;
    final parsedStatus = ReservationStatus.values.firstWhere(
      (status) => status.name == map['status'],
      orElse: () {
        final active = legacyActive ?? true;
        return active ? ReservationStatus.waiting : ReservationStatus.cancelled;
      },
    );
    final status =
        parsedStatus == ReservationStatus.waiting && legacyActive == false
            ? ReservationStatus.cancelled
            : parsedStatus;
    return Reservation(
      id: map['id'] as String,
      bookId: map['bookId'] as String,
      bookTitle: map['bookTitle'] as String? ?? '',
      bookCode: map['bookCode'] as String? ?? '',
      userId: map['userId'] as String,
      userName: map['userName'] as String? ?? '',
      userEmail: map['userEmail'] as String? ?? '',
      reservedAt: readDate(map['reservedAt']),
      queuePosition: map['queuePosition'] as int? ?? 1,
      status: status,
      processedAt:
          map['processedAt'] == null ? null : readDate(map['processedAt']),
      processedBy: map['processedBy'] as String? ?? '',
      managerNote: map['managerNote'] as String? ?? '',
    );
  }

  factory Reservation.fromMap(Map<dynamic, dynamic> map) =>
      Reservation.fromJson(map);
}
