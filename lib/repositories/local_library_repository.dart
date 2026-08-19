// =============================================================================
// LocalLibraryRepository — couche d'accès aux données de la bibliothèque.
// Toutes les opérations CRUD sur : livres, utilisateurs, emprunts,
// réservations, commentaires, catégories, favoris, notifications,
// extensions, activités, votes.
// Pattern Repository : isole la logique de persistance (Hive) des providers.
// =============================================================================

import 'package:uuid/uuid.dart';

import '../models/app_user.dart';
import '../models/activity_log.dart';
import '../models/book.dart';
import '../models/category.dart';
import '../models/comment.dart';
import '../models/extension_request.dart';
import '../models/internal_notification.dart';
import '../models/loan.dart';
import '../models/reservation.dart';
import '../services/local_database.dart';

/// Repository de la bibliothèque. Contient toute la logique d'accès
/// aux données Hive. Chaque méthode correspond à une opération métier
/// (emprunter, réserver, retourner, etc.) et met à jour les boxes.
class LocalLibraryRepository {
  LocalLibraryRepository(this._database);

  final LocalDatabase _database;
  final _uuid = const Uuid();

  Future<List<Book>> getBooks() async =>
      _database.values(_database.booksBox).map(Book.fromMap).toList();

  Future<List<AppUser>> getUsers() async =>
      _database.values(_database.usersBox).map(AppUser.fromMap).toList();

  Future<List<Loan>> getLoans() async =>
      _database.values(_database.loansBox).map(Loan.fromMap).toList();

  Future<List<ActivityLog>> getActivities() async {
    final items = _database
        .values(_database.activitiesBox)
        .map(ActivityLog.fromJson)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  Future<List<ExtensionRequest>> getExtensionRequests() async {
    final items = _database
        .values(_database.extensionRequestsBox)
        .map(ExtensionRequest.fromJson)
        .toList()
      ..sort((a, b) => b.requestedAt.compareTo(a.requestedAt));
    return items;
  }

  Future<List<Comment>> getComments() async =>
      _database.values(_database.reviewsBox).map(Comment.fromMap).toList();

  Future<List<Category>> getCategories() async =>
      _database.values(_database.categoriesBox).map(Category.fromMap).toList();

  Future<List<Reservation>> getReservations() async => _database
      .values(_database.reservationsBox)
      .map(Reservation.fromMap)
      .toList();

  Future<List<Reservation>> getReservationsByUser(String userId) async =>
      (await getReservations())
          .where((reservation) => reservation.userId == userId)
          .toList();

  Future<List<Reservation>> getReservationsByBook(String bookId) async =>
      (await getReservations())
          .where((reservation) => reservation.bookId == bookId)
          .toList();

  Future<List<Reservation>> getWaitingReservations([String? bookId]) async {
    final reservations = (await getReservations()).where((reservation) {
      return reservation.status == ReservationStatus.waiting &&
          (bookId == null || reservation.bookId == bookId);
    }).toList()
      ..sort((a, b) => a.reservedAt.compareTo(b.reservedAt));
    return reservations;
  }

  Future<bool> hasActiveReservation(String userId, String bookId) async {
    return (await getReservations()).any((reservation) {
      return reservation.userId == userId &&
          reservation.bookId == bookId &&
          reservation.status == ReservationStatus.waiting;
    });
  }

  Future<List<InternalNotification>> getNotifications({
    String? userId,
    bool includeManagers = false,
  }) async {
    await refreshReturnAlerts();
    final all = _database
        .values(_database.notificationsBox)
        .map(InternalNotification.fromMap)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (userId == null) return all;
    return all.where((item) {
      return item.userId == userId ||
          item.userId == 'all_students' ||
          (includeManagers && item.userId == 'managers');
    }).toList();
  }

  Future<Map<String, String>> getVotesForUser(String userId) async {
    final result = <String, String>{};
    for (final item in _database.values(_database.votesBox)) {
      if (item['userId'] == userId) {
        result[item['bookId'] as String] = item['vote'] as String? ?? '';
      }
    }
    return result;
  }

  Future<Set<String>> getFavoriteBookIds(String userId) async {
    return _database
        .values(_database.favoritesBox)
        .where((item) => item['userId'] == userId)
        .map((item) => item['bookId'] as String)
        .toSet();
  }

  Future<void> seedAll() async {
    await _database.seedIfNeeded(force: true);
    await _notify(
      userId: 'managers',
      title: 'Donnees locales initialisees',
      message: 'Le catalogue Hive a ete recharge avec les donnees demo.',
      type: NotificationType.management,
    );
  }

  Future<void> saveBook(Book book) async {
    final now = DateTime.now();
    await _database.putMap(_database.booksBox, book.id, {
      ...book.copyWith(updatedAt: now).toJson(),
      'updatedAt': now.toIso8601String(),
    });
    await _notify(
      userId: 'all_students',
      title: 'Livre modifie : ${book.title}',
      message: 'Un ouvrage du catalogue a ete mis a jour.',
      type: NotificationType.management,
      relatedBookId: book.id,
    );
    await _activity('Livre modifie', book.title);
  }

  Future<void> addAvailableCopy(Book book) async {
    final latest = _bookById(book.id) ?? book;
    final updated = latest.copyWith(
      totalCopies: latest.totalCopies + 1,
      availableCopies: latest.availableCopies + 1,
      clearBorrower: latest.availableCopies <= 0,
      updatedAt: DateTime.now(),
    );
    await _database.putMap(_database.booksBox, latest.id, updated.toJson());
    await _activity('Copie ajoutee', latest.title);
  }

  Future<void> createBook(Book draft) async {
    final id = _uuid.v4();
    final number = (await getBooks()).length + 1;
    final categoryId = await _categoryIdFor(draft.category);
    final now = DateTime.now();
    final code = draft.code.trim().isEmpty
        ? 'BOOK-${number.toString().padLeft(3, '0')}'
        : draft.code.trim();
    final book = draft.copyWith(
      id: id,
      code: code,
      title: draft.title.trim(),
      author: draft.author.trim(),
      category: draft.category.trim(),
      categoryId: categoryId,
      createdAt: now,
      updatedAt: now,
    );
    await _database.putMap(_database.booksBox, id, book.toJson());
    await _notify(
      userId: 'all_students',
      title: 'Nouveau livre ajoute : ${book.title}',
      message: 'Un nouvel ouvrage est disponible dans la bibliotheque.',
      type: NotificationType.management,
      relatedBookId: book.id,
    );
    await _activity('Livre ajoute', book.title);
  }

  Future<void> deleteBook(String bookId) async {
    final activeLoan = (await getLoans())
        .any((loan) => loan.bookId == bookId && loan.isActive);
    if (activeLoan) {
      throw LibraryException(
          'Impossible de supprimer un ouvrage actuellement emprunte.');
    }
    final activeReservation = (await getReservations()).any(
        (reservation) => reservation.bookId == bookId && reservation.isActive);
    if (activeReservation) {
      throw LibraryException(
          'Impossible de supprimer un ouvrage avec reservation active.');
    }
    final book = _bookById(bookId);
    await _database.booksBox.delete(bookId);
    await _notify(
      userId: 'managers',
      title: 'Livre supprime',
      message: book?.title ?? 'Un ouvrage a ete supprime du catalogue.',
      type: NotificationType.management,
      relatedBookId: bookId,
    );
    await _activity('Livre supprime', book?.title ?? bookId);
  }

  Future<void> borrowBook(Book book, AppUser user) async {
    final latest = _bookById(book.id) ?? book;
    if (latest.availableCopies <= 0) {
      throw LibraryException('Aucun exemplaire disponible.');
    }
    final nextCopies = latest.availableCopies - 1;
    await _database.putMap(
      _database.booksBox,
      latest.id,
      latest
          .copyWith(
            availableCopies: nextCopies,
            borrowedByUserId: user.id,
            updatedAt: DateTime.now(),
          )
          .toJson(),
    );
    final now = DateTime.now();
    final loan = Loan(
      id: _uuid.v4(),
      bookId: latest.id,
      bookTitle: latest.title,
      userId: user.id,
      userName: user.name,
      borrowedAt: now,
      dueAt: now.add(const Duration(days: 14)),
    );
    await _database.putMap(_database.loansBox, loan.id, loan.toJson());
    await _notify(
      userId: user.id,
      title: 'Livre emprunte avec succes',
      message: '${latest.title} doit etre retourne sous 14 jours.',
      type: NotificationType.borrow,
      relatedBookId: latest.id,
    );
  }

  Future<void> reserveBook(Book book, AppUser user) async {
    await createReservation(book: book, user: user);
  }

  Future<Reservation> createReservation({
    required Book book,
    required AppUser user,
  }) async {
    if (await hasActiveReservation(user.id, book.id)) {
      throw LibraryException(
          'Vous avez deja une reservation active pour ce livre.');
    }
    final waiting = await getWaitingReservations(book.id);
    final reservation = Reservation(
      id: _uuid.v4(),
      bookId: book.id,
      bookTitle: book.title,
      bookCode: book.code,
      userId: user.id,
      userName: user.name,
      userEmail: user.email,
      reservedAt: DateTime.now(),
      queuePosition: waiting.length + 1,
    );
    await _database.putMap(
        _database.reservationsBox, reservation.id, reservation.toJson());
    await recalculateReservationQueue(book.id);
    await _database.putMap(
      _database.booksBox,
      book.id,
      book
          .copyWith(reservedByUserId: user.id, updatedAt: DateTime.now())
          .toJson(),
    );
    await _notify(
      userId: user.id,
      title: 'Votre réservation est enregistrée',
      message: 'Position dans la file : ${reservation.queuePosition}',
      type: NotificationType.reservation,
      relatedBookId: book.id,
    );
    await _notify(
      userId: 'managers',
      title: 'Nouvelle réservation reçue',
      message: '${user.name} a reserve ${book.title}.',
      type: NotificationType.reservation,
      relatedBookId: book.id,
    );
    await _activity('Nouvelle reservation', '${user.name} - ${book.title}');
    return reservation;
  }

  Future<void> cancelReservation(
    Reservation reservation, {
    AppUser? processedBy,
    String managerNote = '',
  }) async {
    final now = DateTime.now();
    await _database.putMap(
      _database.reservationsBox,
      reservation.id,
      reservation
          .copyWith(
            status: ReservationStatus.cancelled,
            processedAt: now,
            processedBy: processedBy?.name ?? reservation.userName,
            managerNote: managerNote,
          )
          .toJson(),
    );
    await recalculateReservationQueue(reservation.bookId);
    await _notify(
      userId: reservation.userId,
      title: processedBy == null
          ? 'Réservation annulée'
          : 'Votre réservation du livre ${reservation.bookTitle} a été annulée par le gérant.',
      message: reservation.bookTitle,
      type: NotificationType.reservation,
      relatedBookId: reservation.bookId,
    );
    await _notify(
      userId: 'managers',
      title: 'Réservation annulée',
      message: '${reservation.userName} - ${reservation.bookTitle}',
      type: NotificationType.management,
      relatedBookId: reservation.bookId,
    );
    await _activity('Reservation annulee', reservation.bookTitle);
  }

  Future<void> acceptReservation(
      Reservation reservation, AppUser manager) async {
    if (reservation.status != ReservationStatus.waiting) {
      throw LibraryException('Cette reservation a deja ete traitee.');
    }
    final book = _bookById(reservation.bookId);
    if (book == null) {
      throw LibraryException('Livre introuvable.');
    }
    final bookForLoan = book.availableCopies <= 0
        ? book.copyWith(
            totalCopies: book.totalCopies + 1,
            availableCopies: 1,
            clearBorrower: true,
            updatedAt: DateTime.now(),
          )
        : book;
    final waiting = await getWaitingReservations(book.id);
    if (waiting.isEmpty || waiting.first.id != reservation.id) {
      throw LibraryException(
          'Cette réservation n’est pas la première dans la file.');
    }
    final now = DateTime.now();
    final nextCopies = bookForLoan.availableCopies - 1;
    final loan = Loan(
      id: _uuid.v4(),
      bookId: bookForLoan.id,
      bookTitle: bookForLoan.title,
      userId: reservation.userId,
      userName: reservation.userName,
      borrowedAt: now,
      dueAt: now.add(const Duration(days: 14)),
    );
    await _database.putMap(_database.loansBox, loan.id, loan.toJson());
    await _database.putMap(
      _database.booksBox,
      bookForLoan.id,
      bookForLoan
          .copyWith(
            availableCopies: nextCopies,
            borrowedByUserId: reservation.userId,
            clearReservation: true,
            updatedAt: now,
          )
          .toJson(),
    );
    await _database.putMap(
      _database.reservationsBox,
      reservation.id,
      reservation
          .copyWith(
            status: ReservationStatus.accepted,
            processedAt: now,
            processedBy: manager.name,
          )
          .toJson(),
    );
    await recalculateReservationQueue(book.id);
    await _notify(
      userId: reservation.userId,
      title:
          'Votre réservation du livre ${reservation.bookTitle} est acceptée. Vous pouvez le récupérer.',
      message: 'Retour prevu dans 14 jours.',
      type: NotificationType.reservation,
      relatedBookId: reservation.bookId,
    );
    await _notify(
      userId: 'managers',
      title: 'Réservation acceptée',
      message: '${reservation.userName} emprunte ${reservation.bookTitle}.',
      type: NotificationType.management,
      relatedBookId: reservation.bookId,
    );
    await _activity('Reservation acceptee', reservation.bookTitle);
  }

  Future<void> rejectReservation(
    Reservation reservation,
    AppUser manager, {
    String managerNote = '',
  }) async {
    if (reservation.status != ReservationStatus.waiting) {
      throw LibraryException('Cette reservation a deja ete traitee.');
    }
    final now = DateTime.now();
    await _database.putMap(
      _database.reservationsBox,
      reservation.id,
      reservation
          .copyWith(
            status: ReservationStatus.rejected,
            processedAt: now,
            processedBy: manager.name,
            managerNote: managerNote.trim(),
          )
          .toJson(),
    );
    await recalculateReservationQueue(reservation.bookId);
    await _notify(
      userId: reservation.userId,
      title: 'Votre réservation du livre ${reservation.bookTitle} est refusée.',
      message: managerNote.trim().isEmpty
          ? reservation.bookTitle
          : managerNote.trim(),
      type: NotificationType.reservation,
      relatedBookId: reservation.bookId,
    );
    await _notify(
      userId: 'managers',
      title: 'Réservation refusée',
      message: '${reservation.userName} - ${reservation.bookTitle}',
      type: NotificationType.management,
      relatedBookId: reservation.bookId,
    );
    await _activity('Reservation refusee', reservation.bookTitle);
  }

  Future<void> returnLoan(Loan loan) async {
    await _database.putMap(
      _database.loansBox,
      loan.id,
      loan.copyWith(returnedAt: DateTime.now()).toJson(),
    );
    final book = _bookById(loan.bookId);
    if (book != null) {
      final nextCopies = (book.availableCopies + 1).clamp(0, book.totalCopies);
      await _database.putMap(
        _database.booksBox,
        book.id,
        book
            .copyWith(
              clearBorrower: true,
              availableCopies: nextCopies,
              updatedAt: DateTime.now(),
            )
            .toJson(),
      );
    }
    await _notify(
      userId: loan.userId,
      title: 'Livre retourne avec succes',
      message: loan.bookTitle,
      type: NotificationType.borrow,
      relatedBookId: loan.bookId,
    );
    final waiting = await getWaitingReservations(loan.bookId);
    if (waiting.isNotEmpty) {
      final first = waiting.first;
      await _notify(
        userId: 'managers',
        title: 'Une copie est disponible pour une réservation en attente.',
        message: loan.bookTitle,
        type: NotificationType.management,
        relatedBookId: loan.bookId,
        notificationKey: 'reservation-available-manager-${loan.id}',
      );
      await _notify(
        userId: first.userId,
        title:
            'Le livre ${loan.bookTitle} est maintenant disponible. Votre réservation peut être traitée.',
        message: 'Vous etes premier dans la file.',
        type: NotificationType.reservation,
        relatedBookId: loan.bookId,
        notificationKey: 'reservation-available-${first.id}',
      );
    }
    await _activity('Livre retourne', loan.bookTitle);
  }

  Future<void> react(Book book, String userId, {required bool like}) async {
    final voteId = '$userId-${book.id}';
    final previous = _database.votesBox.get(voteId);
    final previousVote = previous is Map ? previous['vote'] as String? : null;
    final nextVote = like ? 'like' : 'dislike';
    var likes = book.likes;
    var dislikes = book.dislikes;

    if (previousVote == 'like') likes--;
    if (previousVote == 'dislike') dislikes--;

    if (previousVote == nextVote) {
      await _database.votesBox.delete(voteId);
    } else {
      if (nextVote == 'like') likes++;
      if (nextVote == 'dislike') dislikes++;
      await _database.putMap(_database.votesBox, voteId, {
        'id': voteId,
        'userId': userId,
        'bookId': book.id,
        'vote': nextVote,
        'createdAt': DateTime.now().toIso8601String(),
      });
    }

    return _database.putMap(
      _database.booksBox,
      book.id,
      book
          .copyWith(
            likes: likes < 0 ? 0 : likes,
            dislikes: dislikes < 0 ? 0 : dislikes,
            updatedAt: DateTime.now(),
          )
          .toJson(),
    );
  }

  Future<void> addReview({
    required Book book,
    required AppUser user,
    required String comment,
  }) async {
    if (comment.trim().isEmpty) {
      throw LibraryException('Le commentaire ne peut pas etre vide.');
    }
    final review = Comment(
      id: _uuid.v4(),
      bookId: book.id,
      userId: user.id,
      userName: user.name,
      comment: comment.trim(),
      createdAt: DateTime.now(),
    );
    await _database.putMap(_database.reviewsBox, review.id, review.toJson());
  }

  Future<void> markBorrowedByManager(Book book, AppUser manager) =>
      borrowBook(book, manager);

  Future<void> markAvailable(Book book) async {
    final activeLoans = (await getLoans())
        .where((loan) => loan.bookId == book.id && loan.isActive);
    for (final loan in activeLoans) {
      await _database.putMap(
        _database.loansBox,
        loan.id,
        loan.copyWith(returnedAt: DateTime.now()).toJson(),
      );
    }
    await _database.putMap(
      _database.booksBox,
      book.id,
      book
          .copyWith(
            clearBorrower: true,
            clearReservation: true,
            availableCopies: book.totalCopies,
            updatedAt: DateTime.now(),
          )
          .toJson(),
    );
    await _activity('Disponibilite modifiee', book.title);
  }

  Future<void> recalculateReservationQueue(String bookId) async {
    final waiting = await getWaitingReservations(bookId);
    for (var index = 0; index < waiting.length; index++) {
      final reservation = waiting[index];
      final nextPosition = index + 1;
      if (reservation.queuePosition != nextPosition) {
        await _database.putMap(
          _database.reservationsBox,
          reservation.id,
          reservation.copyWith(queuePosition: nextPosition).toJson(),
        );
      }
    }
  }

  Future<void> requestExtension(Loan loan) async {
    final existing = (await getExtensionRequests()).any(
      (request) => request.loanId == loan.id && request.isPending,
    );
    if (existing) {
      throw LibraryException(
          'Une demande de prolongation est deja en attente.');
    }
    final request = ExtensionRequest(
      id: _uuid.v4(),
      loanId: loan.id,
      bookId: loan.bookId,
      bookTitle: loan.bookTitle,
      userId: loan.userId,
      userName: loan.userName,
      requestedAt: DateTime.now(),
    );
    await _database.putMap(
        _database.extensionRequestsBox, request.id, request.toJson());
    await _notify(
      userId: 'managers',
      title: 'Demande de prolongation',
      message: '${loan.userName} demande +7 jours pour ${loan.bookTitle}.',
      type: NotificationType.management,
      relatedBookId: loan.bookId,
    );
    await _activity('Prolongation demandee', loan.bookTitle);
  }

  Future<void> resolveExtensionRequest(
    ExtensionRequest request, {
    required bool accepted,
  }) async {
    final now = DateTime.now();
    if (accepted) {
      final rawLoan = _database.loansBox.get(request.loanId);
      if (rawLoan is Map) {
        final loan = Loan.fromMap(rawLoan);
        await _database.putMap(
          _database.loansBox,
          loan.id,
          loan
              .copyWith(dueAt: loan.dueAt.add(Duration(days: request.days)))
              .toJson(),
        );
      }
    }
    final nextStatus = accepted
        ? ExtensionRequestStatus.accepted
        : ExtensionRequestStatus.refused;
    await _database.putMap(
      _database.extensionRequestsBox,
      request.id,
      request.copyWith(status: nextStatus, resolvedAt: now).toJson(),
    );
    await _notify(
      userId: request.userId,
      title: accepted
          ? 'Votre demande de prolongation est acceptée'
          : 'Votre demande de prolongation est refusée',
      message: request.bookTitle,
      type: NotificationType.borrow,
      relatedBookId: request.bookId,
    );
    await _activity(
      accepted ? 'Prolongation acceptee' : 'Prolongation refusee',
      request.bookTitle,
    );
  }

  Future<void> deleteUser(String userId) async {
    if (userId == 'manager-demo' || userId == 'student-demo') {
      throw LibraryException('Les comptes demo ne peuvent pas etre supprimes.');
    }
    await _database.usersBox.delete(userId);
  }

  Future<void> toggleFavorite(String userId, String bookId) async {
    final favoriteId = '$userId-$bookId';
    if (_database.favoritesBox.containsKey(favoriteId)) {
      await _database.favoritesBox.delete(favoriteId);
    } else {
      await _database.putMap(_database.favoritesBox, favoriteId, {
        'id': favoriteId,
        'userId': userId,
        'bookId': bookId,
        'createdAt': DateTime.now().toIso8601String(),
      });
    }
  }

  Future<void> createCategory(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw LibraryException('Nom de categorie obligatoire.');
    }
    final exists = (await getCategories()).any(
        (category) => category.name.toLowerCase() == trimmed.toLowerCase());
    if (exists) throw LibraryException('Cette categorie existe deja.');
    final now = DateTime.now();
    final category = Category(
      id: _uuid.v4(),
      name: trimmed,
      description: 'Categorie ajoutee localement.',
      createdAt: now,
      updatedAt: now,
    );
    await _database.putMap(
        _database.categoriesBox, category.id, category.toJson());
    await _notify(
      userId: 'all_students',
      title: 'Categorie ajoutee : ${category.name}',
      message: 'Une nouvelle categorie est disponible.',
      type: NotificationType.management,
      relatedCategoryId: category.id,
    );
    await _activity('Categorie ajoutee', category.name);
  }

  Future<void> updateCategory(Category category, String name) async {
    final updated =
        category.copyWith(name: name.trim(), updatedAt: DateTime.now());
    await _database.putMap(
        _database.categoriesBox, category.id, updated.toJson());
    await _notify(
      userId: 'all_students',
      title: 'Categorie modifiee : ${updated.name}',
      message: 'Le catalogue a ete reorganise.',
      type: NotificationType.management,
      relatedCategoryId: updated.id,
    );
  }

  Future<void> deleteCategory(Category category) async {
    final used =
        (await getBooks()).any((book) => book.category == category.name);
    if (used) {
      throw LibraryException(
          'Impossible de supprimer une categorie utilisee par des livres.');
    }
    await _database.categoriesBox.delete(category.id);
    await _notify(
      userId: 'managers',
      title: 'Categorie supprimee : ${category.name}',
      message: 'La categorie a ete retiree de la base locale.',
      type: NotificationType.management,
      relatedCategoryId: category.id,
    );
  }

  Future<void> markNotificationRead(InternalNotification notification) {
    return _database.putMap(
      _database.notificationsBox,
      notification.id,
      notification.copyWith(read: true).toJson(),
    );
  }

  Future<void> deleteNotification(String id) =>
      _database.notificationsBox.delete(id);

  Future<void> deleteReadManagerNotifications() async {
    final notifications = await getNotifications(includeManagers: true);
    for (final notification in notifications.where((item) => item.read)) {
      await _database.notificationsBox.delete(notification.id);
    }
  }

  Future<void> refreshReturnAlerts() async {
    final now = DateTime.now();
    for (final loan in await getLoans()) {
      if (!loan.isActive) continue;
      final remaining = loan.dueAt.difference(now).inDays;
      if (remaining == 1) {
        await _notify(
          userId: loan.userId,
          title: 'Le livre ${loan.bookTitle} doit être retourné demain',
          message: 'Preparez le retour pour eviter un retard.',
          type: NotificationType.borrow,
          relatedBookId: loan.bookId,
          notificationKey: 'return-tomorrow-${loan.id}',
        );
      }
      if (loan.isOverdue) {
        await _notify(
          userId: loan.userId,
          title: 'Le livre ${loan.bookTitle} est en retard',
          message: 'Livre non retourne a temps.',
          type: NotificationType.overdue,
          relatedBookId: loan.bookId,
          notificationKey: 'overdue-${loan.id}',
        );
      }
    }
  }

  Book? _bookById(String id) {
    final raw = _database.booksBox.get(id);
    return raw is Map ? Book.fromMap(raw) : null;
  }

  Future<String> _categoryIdFor(String categoryName) async {
    final categories = await getCategories();
    final category =
        categories.where((item) => item.name == categoryName).firstOrNull;
    return category?.id ?? '';
  }

  Future<void> _notify({
    required String userId,
    required String title,
    required String message,
    required NotificationType type,
    String relatedBookId = '',
    String relatedCategoryId = '',
    String notificationKey = '',
  }) async {
    if (notificationKey.isNotEmpty) {
      final exists = _database.values(_database.notificationsBox).any(
            (item) => item['notificationKey'] == notificationKey,
          );
      if (exists) return;
    }
    final notification = InternalNotification(
      id: _uuid.v4(),
      title: title,
      message: message,
      userId: userId,
      type: type,
      relatedBookId: relatedBookId,
      relatedCategoryId: relatedCategoryId,
      createdAt: DateTime.now(),
    );
    await _database.putMap(
      _database.notificationsBox,
      notification.id,
      {
        ...notification.toJson(),
        'notificationKey': notificationKey,
      },
    );
  }

  Future<void> _activity(String title, String description) {
    return _database.putActivity(title: title, description: description);
  }
}

class LibraryException implements Exception {
  LibraryException(this.message);

  final String message;

  @override
  String toString() => message;
}
