// =============================================================================
// AuthProvider — ChangeNotifier qui gère l'état d'authentification.
// Expose l'utilisateur courant, le statut de chargement et les erreurs.
// Utilise LocalAuthRepository pour les opérations CRUD.
// Architecture : Provider (ChangeNotifier) + Repository pattern.
// =============================================================================

import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../repositories/local_auth_repository.dart';

/// Provider d'authentification. Hérite de [ChangeNotifier] pour notifier
/// les widgets des changements d'état (connexion, déconnexion, chargement).
/// Utilise le pattern "guard" pour gérer le loading/erreur uniformément.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository);

  final LocalAuthRepository _repository;
  AppUser? currentUser;
  bool isLoading = false;
  String? errorMessage;

  Future<void> restoreSession() async {
    isLoading = true;
    notifyListeners();
    try {
      currentUser = await _repository.restoreSession();
      errorMessage = null;
    } catch (_) {
      errorMessage = 'Session impossible a restaurer.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    return _guard(() async {
      currentUser = await _repository.login(email, password);
    });
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String phone = '',
    String department = '',
  }) async {
    return _guard(() async {
      currentUser = await _repository.register(
        name: name,
        email: email,
        password: password,
        role: role,
        phone: phone,
        department: department,
      );
    });
  }

  Future<bool> updateProfile(AppUser user) async {
    return _guard(() async {
      currentUser = await _repository.updateProfile(user);
    });
  }

  Future<void> logout() async {
    await _repository.logout();
    currentUser = null;
    notifyListeners();
  }

  Future<bool> _guard(Future<void> Function() action) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (error) {
      errorMessage = error.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
