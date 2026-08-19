// =============================================================================
// LibraryProvider — ChangeNotifier central pour la gestion de la bibliothèque.
// C'est le provider le plus important de l'application.
// Gère : livres, utilisateurs, emprunts, réservations, commentaires,
// catégories, favoris, notifications, activités, votes, extensions.
// Expose des getters calculés (filteredBooks, popularBooks, etc.).
// =============================================================================

import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../models/app_user.dart';
import '../models/activity_log.dart';
import '../models/book.dart';
import '../models/category.dart';
import '../models/comment.dart';
import '../models/extension_request.dart';
import '../models/internal_notification.dart';
import '../models/loan.dart';
import '../models/reservation.dart';
import '../repositories/local_library_repository.dart';

/// Options de tri pour les livres (titre, auteur, catégorie).
/// Utilisées dans le DropdownButtonFormField de l'écran étudiant.
enum BookSortOption { title, author, category }

extension BookSortOptionLabel on BookSortOption {
  String get label => switch (this) {
        BookSortOption.title => 'Titre A-Z',
        BookSortOption.author => 'Auteur',
        BookSortOption.category => 'Categorie',
      };
}

/// Provider principal de la bibliothèque. Contient toute la logique métier :
/// filtrage, tri, calcul des scores de popularité, gestion des emprunts,
/// réservations, favoris, commentaires, etc.
class LibraryProvider extends ChangeNotifier {
  LibraryProvider(this._repository);

  final LocalLibraryRepository _repository;
  List<Book> books = [];
  List<AppUser> users = [];
  List<Loan> loans = [];
  List<Comment> comments = [];
  List<Category> managedCategories = [];
  List<Reservation> reservations = [];
  List<InternalNotification> notifications = [];
  List<ActivityLog> activities = [];
  List<ExtensionRequest> extensionRequests = [];
  Set<String> favoriteBookIds = {};
  Map<String, String> bookVotes = {};
  bool isLoading = false;
  String? errorMessage;
  String query = '';
  String selectedCategory = 'Tous';
  bool availableOnly = false;
  BookSortOption sortOption = BookSortOption.title;
  String? _lastUserId;
  bool _lastIsManager = false;

  List<String> get categories {
    final set = {
      ...managedCategories.map((category) => category.name),
      ...books.map((book) => book.category),
    }.where((value) => value.isNotEmpty).toSet();
    return ['Tous', ...set.toList()..sort()];
  }

  List<Book> get filteredBooks {
    final search = query.trim().toLowerCase();
    final filtered = books.where((book) {
      final categoryOk =
          selectedCategory == 'Tous' || book.category == selectedCategory;
      final availabilityOk = !availableOnly || book.isAvailable;
      final searchOk = search.isEmpty ||
          book.title.toLowerCase().contains(search) ||
          book.author.toLowerCase().contains(search) ||
          book.category.toLowerCase().contains(search) ||
          book.code.toLowerCase().contains(search);
      return categoryOk && availabilityOk && searchOk;
    }).toList();
    filtered.sort((a, b) => switch (sortOption) {
          BookSortOption.title => a.title.compareTo(b.title),
          BookSortOption.author => a.author.compareTo(b.author),
          BookSortOption.category => a.category.compareTo(b.category),
        });
    return filtered;
  }

  List<Loan> loansForUser(String userId) =>
      loans.where((loan) => loan.userId == userId).toList();
  List<Comment> commentsForBook(String bookId) =>
      comments.where((comment) => comment.bookId == bookId).toList();
  List<Reservation> reservationsForUser(String userId) => reservations
      .where((reservation) => reservation.userId == userId)
      .toList();
  List<Reservation> reservationsForBook(String bookId) => reservations
      .where((reservation) =>
          reservation.bookId == bookId &&
          reservation.status == ReservationStatus.waiting)
      .toList();
  Book? bookById(String id) => books.where((book) => book.id == id).firstOrNull;
  List<Book> favoriteBooks() =>
      books.where((book) => favoriteBookIds.contains(book.id)).toList();
  bool isFavorite(String bookId) => favoriteBookIds.contains(bookId);
  int activeLoansCount(String userId) =>
      loansForUser(userId).where((loan) => loan.isActive).length;
  int dueSoonCount(String userId) => loansForUser(userId)
      .where((loan) =>
          loan.isActive && loan.dueAt.difference(DateTime.now()).inDays <= 3)
      .length;
  int get overdueCount => loans.where((loan) => loan.isOverdue).length;
  int get dueTodayCount => loans.where((loan) => loan.isDueToday).length;
  int get activeReservationsCount => reservations
      .where((reservation) => reservation.status == ReservationStatus.waiting)
      .length;
  int get acceptedReservationsCount => reservations
      .where((reservation) => reservation.status == ReservationStatus.accepted)
      .length;
  int get rejectedReservationsCount => reservations
      .where((reservation) => reservation.status == ReservationStatus.rejected)
      .length;
  int get reservationsProcessedTodayCount {
    final now = DateTime.now();
    return reservations.where((reservation) {
      final processedAt = reservation.processedAt;
      return processedAt != null &&
          processedAt.year == now.year &&
          processedAt.month == now.month &&
          processedAt.day == now.day;
    }).length;
  }

  int get availableBooksWithWaitingReservationsCount {
    return books.where((book) {
      return book.availableCopies > 0 &&
          reservations.any((reservation) =>
              reservation.bookId == book.id &&
              reservation.status == ReservationStatus.waiting);
    }).length;
  }

  int get unreadNotificationsCount =>
      notifications.where((notification) => !notification.read).length;
  int get borrowedBooksCount => books.where((book) => !book.isAvailable).length;
  int get reservedBooksCount =>
      books.where((book) => book.reservedByUserId != null).length;
  int get returnsThisWeekCount => loans.where((loan) {
        if (!loan.isActive) return false;
        final days = loan.dueAt.difference(DateTime.now()).inDays;
        return days >= 0 && days <= 7;
      }).length;
  List<Loan> get recentLoans =>
      [...loans]..sort((a, b) => b.borrowedAt.compareTo(a.borrowedAt));
  List<Reservation> get recentReservations =>
      [...reservations]..sort((a, b) => b.reservedAt.compareTo(a.reservedAt));
  List<Reservation> get reservationsToProcess => reservations
      .where((reservation) => reservation.status == ReservationStatus.waiting)
      .toList()
    ..sort((a, b) => a.reservedAt.compareTo(b.reservedAt));
  List<ActivityLog> get recentActivities => activities.take(6).toList();
  List<Book> get popularBooks {
    final scored = [...books];
    scored.sort((a, b) => popularityScore(b).compareTo(popularityScore(a)));
    return scored.take(5).toList();
  }

  int popularityScore(Book book) {
    final borrowCount = loans.where((loan) => loan.bookId == book.id).length;
    final reservationCount =
        reservations.where((item) => item.bookId == book.id).length;
    return book.likes + borrowCount * 2 + reservationCount;
  }

  String? voteForBook(String bookId) => bookVotes[bookId];

  bool hasPendingExtensionRequest(String loanId) => extensionRequests.any(
        (request) => request.loanId == loanId && request.isPending,
      );

  Future<void> load({String? userId, bool isManager = false}) =>
      _guard(() async {
        _lastUserId = userId;
        _lastIsManager = isManager;
        books = await _repository.getBooks();
        users = await _repository.getUsers();
        loans = await _repository.getLoans();
        comments = await _repository.getComments();
        managedCategories = await _repository.getCategories();
        reservations = await _repository.getReservations();
        activities = await _repository.getActivities();
        extensionRequests = await _repository.getExtensionRequests();
        notifications = await _repository.getNotifications(
          userId: userId,
          includeManagers: isManager,
        );
        if (userId != null) {
          favoriteBookIds = await _repository.getFavoriteBookIds(userId);
          bookVotes = await _repository.getVotesForUser(userId);
        }
      });

  void updateSearch(String value) {
    query = value;
    notifyListeners();
  }

  void updateCategory(String value) {
    selectedCategory = value;
    notifyListeners();
  }

  void updateAvailableOnly(bool value) {
    availableOnly = value;
    notifyListeners();
  }

  void updateSortOption(BookSortOption value) {
    sortOption = value;
    notifyListeners();
  }

  Future<bool> saveBook(Book book) => _guardBool(() async {
        await _repository.saveBook(book);
        await _reloadLast();
      });

  Future<bool> addAvailableCopy(Book book) => _guardBool(() async {
        await _repository.addAvailableCopy(book);
        await _reloadLast();
      });

  Future<bool> createBook({
    required String title,
    required String author,
    required String category,
    required String description,
    String code = '',
    String language = 'Francais',
    int pages = 220,
    int publicationYear = 2026,
    int totalCopies = 3,
    int availableCopies = 3,
    BookStatus status = BookStatus.available,
  }) {
    return _guardBool(() async {
      await _repository.createBook(Book(
        id: '',
        code: code,
        title: title,
        author: author,
        category: category,
        description: description,
        language: language,
        pages: pages,
        publicationYear: publicationYear,
        totalCopies: totalCopies,
        availableCopies: status == BookStatus.available ? availableCopies : 0,
        borrowedByUserId:
            status == BookStatus.borrowed || status == BookStatus.overdue
                ? 'manual-manager'
                : null,
        reservedByUserId:
            status == BookStatus.reserved ? 'manual-reservation' : null,
      ));
      await _reloadLast();
    });
  }

  Future<bool> deleteBook(String id) => _guardBool(() async {
        await _repository.deleteBook(id);
        await _reloadLast();
      });

  Future<bool> borrowBook(Book book, AppUser user) => _guardBool(() async {
        await _repository.borrowBook(book, user);
        await load(userId: user.id);
      });

  Future<bool> reserveBook(Book book, AppUser user) => _guardBool(() async {
        await _repository.reserveBook(book, user);
        await load(userId: user.id);
      });

  Future<bool> returnLoan(Loan loan) => _guardBool(() async {
        await _repository.returnLoan(loan);
        await _reloadLast();
      });

  Future<bool> react(Book book, String userId, {required bool like}) =>
      _guardBool(() async {
        await _repository.react(book, userId, like: like);
        await load(userId: userId);
      });

  Future<bool> addReview(Book book, AppUser user, String comment) =>
      _guardBool(() async {
        await _repository.addReview(book: book, user: user, comment: comment);
        await load(userId: user.id);
      });

  Future<bool> deleteUser(String userId) => _guardBool(() async {
        await _repository.deleteUser(userId);
        await _reloadLast();
      });

  Future<bool> markBorrowedByManager(Book book, AppUser manager) =>
      _guardBool(() async {
        await _repository.markBorrowedByManager(book, manager);
        await _reloadLast();
      });

  Future<bool> markAvailable(Book book) => _guardBool(() async {
        await _repository.markAvailable(book);
        await _reloadLast();
      });

  Future<bool> toggleFavorite(String userId, String bookId) =>
      _guardBool(() async {
        await _repository.toggleFavorite(userId, bookId);
        favoriteBookIds = await _repository.getFavoriteBookIds(userId);
      });

  Future<void> removeFavoriteLocalFirst(String userId, String bookId) async {
    if (!favoriteBookIds.contains(bookId)) return;
    favoriteBookIds = {...favoriteBookIds}..remove(bookId);
    errorMessage = null;
    notifyListeners();
    try {
      await _repository.toggleFavorite(userId, bookId);
    } catch (error) {
      favoriteBookIds = {...favoriteBookIds, bookId};
      errorMessage = error.toString();
      notifyListeners();
    }
  }

  Future<bool> createCategory(String name) => _guardBool(() async {
        await _repository.createCategory(name);
        await _reloadLast();
      });

  Future<bool> updateManagedCategory(Category category, String name) =>
      _guardBool(() async {
        await _repository.updateCategory(category, name);
        await _reloadLast();
      });

  Future<bool> deleteCategory(Category category) => _guardBool(() async {
        await _repository.deleteCategory(category);
        await _reloadLast();
      });

  Future<void> removeCategoryLocalFirst(Category category) async {
    final previous = [...managedCategories];
    managedCategories =
        managedCategories.where((item) => item.id != category.id).toList();
    errorMessage = null;
    notifyListeners();
    try {
      await _repository.deleteCategory(category);
    } catch (error) {
      managedCategories = previous;
      errorMessage = error.toString();
      notifyListeners();
    }
  }

  Future<bool> seedDatabase() => _guardBool(() async {
        await _repository.seedAll();
        await _reloadLast();
      });

  Future<bool> markNotificationRead(InternalNotification notification) =>
      _guardBool(() async {
        await _repository.markNotificationRead(notification);
        await _reloadLast();
      });

  Future<bool> deleteNotification(String id) => _guardBool(() async {
        await _repository.deleteNotification(id);
        await _reloadLast();
      });

  Future<void> removeNotificationLocalFirst(String id) async {
    final previous = [...notifications];
    notifications = notifications.where((item) => item.id != id).toList();
    errorMessage = null;
    notifyListeners();
    try {
      await _repository.deleteNotification(id);
    } catch (error) {
      notifications = previous;
      errorMessage = error.toString();
      notifyListeners();
    }
  }

  Future<void> removeReservationLocalFirst(
    Reservation reservation, {
    AppUser? processedBy,
  }) async {
    final previous = [...reservations];
    reservations =
        reservations.where((item) => item.id != reservation.id).toList();
    errorMessage = null;
    notifyListeners();
    try {
      await _repository.cancelReservation(reservation,
          processedBy: processedBy);
    } catch (error) {
      reservations = previous;
      errorMessage = error.toString();
      notifyListeners();
    }
  }

  Future<bool> acceptReservation(Reservation reservation) =>
      _guardBool(() async {
        final manager =
            users.where((user) => user.role == UserRole.manager).firstOrNull;
        await _acceptReservationWithManager(
          reservation,
          manager ?? _fallbackManager,
        );
      });

  Future<bool> acceptReservationAs(
    Reservation reservation,
    AppUser manager,
  ) =>
      _guardBool(() async {
        await _acceptReservationWithManager(reservation, manager);
      });

  Future<void> _acceptReservationWithManager(
    Reservation reservation,
    AppUser manager,
  ) async {
    await _repository.acceptReservation(reservation, manager);
    await _reloadLast();
  }

  static const AppUser _fallbackManager = AppUser(
    id: 'manager-demo',
    name: 'Gerant Demo',
    email: 'gerant@biblio.ma',
    password: '',
    role: UserRole.manager,
  );

  Future<bool> cancelReservation(
    Reservation reservation, {
    AppUser? processedBy,
  }) =>
      _guardBool(() async {
        await _repository.cancelReservation(
          reservation,
          processedBy: processedBy,
        );
        await _reloadLast();
      });

  Future<bool> rejectReservation(
    Reservation reservation,
    AppUser manager, {
    String managerNote = '',
  }) =>
      _guardBool(() async {
        await _repository.rejectReservation(
          reservation,
          manager,
          managerNote: managerNote,
        );
        await _reloadLast();
      });

  Future<bool> requestExtension(Loan loan, AppUser user) =>
      _guardBool(() async {
        await _repository.requestExtension(loan);
        await load(userId: user.id);
      });

  Future<bool> resolveExtensionRequest(
    ExtensionRequest request, {
    required bool accepted,
  }) =>
      _guardBool(() async {
        await _repository.resolveExtensionRequest(request, accepted: accepted);
        await _reloadLast();
      });

  Future<bool> deleteReadNotifications(String? userId,
          {bool isManager = false}) =>
      _guardBool(() async {
        await _repository.deleteReadManagerNotifications();
        await load(userId: userId, isManager: isManager);
      });

  Future<void> _reloadLast() =>
      load(userId: _lastUserId, isManager: _lastIsManager);

  Future<void> _guard(Future<void> Function() action) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await action();
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> _guardBool(Future<void> Function() action) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (error) {
      errorMessage = error.toString();
      notifyListeners();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
