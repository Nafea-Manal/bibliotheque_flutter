// =============================================================================
// LocalDatabase — service de base de données locale utilisant Hive.
// Hive est une base NoSQL légère et rapide pour Flutter (pas de SQL).
// Gère l'ouverture de toutes les boxes, le seeding initial,
// et fournit des helpers (putMap, values, sanitizeForHive).
// =============================================================================

import 'package:hive/hive.dart';

import '../data/seed_books.dart';
import '../utils/firestore_json.dart';

/// Service central de persistance. Ouvre 12 boxes Hive au démarrage,
/// insère les données de démonstration si nécessaire (seed),
/// et fournit des méthodes utilitaires pour manipuler les données.
class LocalDatabase {
  static const _seedVersion = 2;
  static const usersBoxName = 'users';
  static const booksBoxName = 'books';
  static const categoriesBoxName = 'categories';
  static const loansBoxName = 'loans';
  static const reservationsBoxName = 'reservations';
  static const reviewsBoxName = 'reviews';
  static const notificationsBoxName = 'notifications';
  static const favoritesBoxName = 'favorites';
  static const activitiesBoxName = 'activities';
  static const votesBoxName = 'votes';
  static const extensionRequestsBoxName = 'extension_requests';
  static const sessionBoxName = 'session';

  late final Box usersBox;
  late final Box booksBox;
  late final Box categoriesBox;
  late final Box loansBox;
  late final Box reservationsBox;
  late final Box reviewsBox;
  late final Box notificationsBox;
  late final Box favoritesBox;
  late final Box activitiesBox;
  late final Box votesBox;
  late final Box extensionRequestsBox;
  late final Box sessionBox;

  Future<void> init() async {
    usersBox = await Hive.openBox(usersBoxName);
    booksBox = await Hive.openBox(booksBoxName);
    categoriesBox = await Hive.openBox(categoriesBoxName);
    loansBox = await Hive.openBox(loansBoxName);
    reservationsBox = await Hive.openBox(reservationsBoxName);
    reviewsBox = await Hive.openBox(reviewsBoxName);
    notificationsBox = await Hive.openBox(notificationsBoxName);
    favoritesBox = await Hive.openBox(favoritesBoxName);
    activitiesBox = await Hive.openBox(activitiesBoxName);
    votesBox = await Hive.openBox(votesBoxName);
    extensionRequestsBox = await Hive.openBox(extensionRequestsBoxName);
    sessionBox = await Hive.openBox(sessionBoxName);
    final mustRefreshSeed = sessionBox.get('seedVersion') != _seedVersion;
    await seedIfNeeded(force: mustRefreshSeed);
    await sessionBox.put('seedVersion', _seedVersion);
  }

  Future<void> seedIfNeeded({bool force = false}) async {
    final now = DateTime.now().toIso8601String();

    if (force) {
      await Future.wait([
        usersBox.clear(),
        booksBox.clear(),
        categoriesBox.clear(),
        loansBox.clear(),
        reservationsBox.clear(),
        reviewsBox.clear(),
        notificationsBox.clear(),
        favoritesBox.clear(),
        activitiesBox.clear(),
        votesBox.clear(),
        extensionRequestsBox.clear(),
      ]);
    }

    if (usersBox.isEmpty || force) {
      await putMap(usersBox, 'student-demo', {
        'id': 'student-demo',
        'name': 'Etudiant Demo',
        'email': 'etudiant@biblio.ma',
        'password': '123456',
        'role': 'student',
        'phone': '0600000001',
        'department': 'Informatique',
        'createdAt': now,
        'updatedAt': now,
      });
      await putMap(usersBox, 'manager-demo', {
        'id': 'manager-demo',
        'name': 'Gerant Demo',
        'email': 'gerant@biblio.ma',
        'password': '123456',
        'role': 'manager',
        'phone': '0600000002',
        'department': 'Bibliotheque',
        'createdAt': now,
        'updatedAt': now,
      });
    }

    if (categoriesBox.isEmpty || force) {
      for (final category in seedCategories) {
        await putMap(categoriesBox, category['id']!, {
          ...category,
          'createdAt': now,
          'updatedAt': now,
        });
      }
    }

    if (booksBox.isEmpty || force) {
      for (final book in seedBooks) {
        await putMap(booksBox, book['id'] as String, book);
      }
    }

    final shouldSeedWelcomeNotification =
        force || sessionBox.get('welcomeNotificationSeeded') != true;
    if (notificationsBox.isEmpty && shouldSeedWelcomeNotification) {
      await putMap(notificationsBox, 'welcome-local', {
        'id': 'welcome-local',
        'title': 'Bibliotheque locale prete',
        'message':
            'Les donnees de demonstration sont disponibles sans Internet.',
        'userId': 'all_students',
        'type': 'info',
        'isRead': false,
        'read': false,
        'createdAt': now,
      });
      await sessionBox.put('welcomeNotificationSeeded', true);
    } else if (notificationsBox.isNotEmpty &&
        sessionBox.get('welcomeNotificationSeeded') != true) {
      await sessionBox.put('welcomeNotificationSeeded', true);
    }

    await putActivity(
      title: 'Donnees locales initialisees',
      description: '${seedBooks.length} ouvrages charges dans Hive.',
      type: 'seedDatabase',
    );
    await sessionBox.put('seedVersion', _seedVersion);
  }

  List<Map<String, dynamic>> values(Box box) {
    return box.values
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<void> putMap(Box box, String id, Map<String, dynamic> value) {
    return box.put(id, sanitizeForHive(value));
  }

  Future<void> putActivity({
    required String title,
    required String description,
    String type = 'management',
    String actorId = 'system',
    String actorName = 'Systeme local',
  }) {
    final now = DateTime.now().toIso8601String();
    final id = 'activity_${DateTime.now().microsecondsSinceEpoch}';
    return putMap(activitiesBox, id, {
      'id': id,
      'actorId': actorId,
      'actorName': actorName,
      'actorRole': 'manager',
      'type': type,
      'title': title,
      'description': description,
      'createdAt': now,
    });
  }
}
