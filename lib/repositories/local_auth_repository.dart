// =============================================================================
// LocalAuthRepository — couche d'accès aux données d'authentification.
// Implémente le Repository Pattern pour isoler la logique de stockage.
// Utilise Hive (sessionBox pour la session, usersBox pour les comptes).
// Contient la validation des identifiants (email, mot de passe).
// =============================================================================

import 'package:uuid/uuid.dart';

import '../models/app_user.dart';
import '../services/local_database.dart';

/// Repository pour l'authentification. Gère la création de compte,
/// la connexion, la déconnexion et la restauration de session.
/// Stocke les données dans Hive (stockage local NoSQL).
class LocalAuthRepository {
  LocalAuthRepository(this._database);

  final LocalDatabase _database;
  final _uuid = const Uuid();

  Future<AppUser?> restoreSession() async {
    final userId = _database.sessionBox.get('currentUserId') as String?;
    if (userId == null) return null;
    final raw = _database.usersBox.get(userId);
    if (raw is! Map) return null;
    return AppUser.fromMap(raw);
  }

  Future<AppUser> login(String email, String password) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || password.isEmpty) {
      throw AuthException('Email et mot de passe sont obligatoires.');
    }
    final users = _database.values(_database.usersBox);
    final rawUser = users.where((user) {
      return (user['email'] as String? ?? '').toLowerCase() == normalizedEmail;
    }).firstOrNull;
    if (rawUser == null || rawUser['password'] != password) {
      throw AuthException('Identifiants incorrects.');
    }
    await _database.sessionBox.put('currentUserId', rawUser['id']);
    return AppUser.fromMap(rawUser);
  }

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String phone = '',
    String department = '',
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (name.trim().isEmpty || normalizedEmail.isEmpty || password.isEmpty) {
      throw AuthException('Tous les champs obligatoires doivent etre remplis.');
    }
    final exists = _database.values(_database.usersBox).any((user) {
      return (user['email'] as String? ?? '').toLowerCase() == normalizedEmail;
    });
    if (exists) throw AuthException('Cet email est deja utilise.');
    if (password.length < 6) {
      throw AuthException(
          'Le mot de passe doit contenir au moins 6 caracteres.');
    }
    final now = DateTime.now().toIso8601String();
    final user = AppUser(
      id: _uuid.v4(),
      name: name.trim(),
      email: normalizedEmail,
      password: password,
      role: role,
      phone: phone.trim(),
      department: department.trim(),
    );
    await _database.putMap(_database.usersBox, user.id, {
      ...user.toMap(),
      'createdAt': now,
      'updatedAt': now,
    });
    await _database.sessionBox.put('currentUserId', user.id);
    return user;
  }

  Future<void> logout() => _database.sessionBox.delete('currentUserId');

  Future<AppUser> updateProfile(AppUser user) async {
    final current = _database.usersBox.get(user.id);
    final password = current is Map ? current['password'] as String? : null;
    await _database.putMap(_database.usersBox, user.id, {
      ...user.toMap(),
      'password': password ?? user.password,
      'updatedAt': DateTime.now().toIso8601String(),
    });
    return user.copyWith(password: password ?? user.password);
  }
}

class AuthException implements Exception {
  AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
