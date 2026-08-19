// =============================================================================
// ThemeController — gère le thème clair/sombre de l'application.
// Persiste le choix dans Hive (sessionBox) pour le retrouver au redémarrage.
// Utilise ChangeNotifier + context.watch() pour réagir aux changements.
// =============================================================================

import 'package:flutter/material.dart';

import '../services/local_database.dart';

/// Contrôleur du thème. Sauvegarde la préférence dans Hive
/// et expose [themeMode] et [isDark] pour l'interface.
class ThemeController extends ChangeNotifier {
  ThemeController(this._database);

  final LocalDatabase _database;
  static const _themeModeKey = 'themeMode';
  ThemeMode themeMode = ThemeMode.light;

  bool get isDark => themeMode == ThemeMode.dark;

  Future<void> load() async {
    themeMode =
        _modeFromName(_database.sessionBox.get(_themeModeKey) as String?);
    notifyListeners();
  }

  Future<void> toggle() async {
    final next = isDark ? ThemeMode.light : ThemeMode.dark;
    themeMode = next;
    await _database.sessionBox.put(_themeModeKey, next.name);
    notifyListeners();
  }

  Future<void> updateThemeMode(ThemeMode mode) async {
    themeMode = mode;
    await _database.sessionBox.put(_themeModeKey, mode.name);
    notifyListeners();
  }

  ThemeMode _modeFromName(String? name) {
    return switch (name) {
      'dark' => ThemeMode.dark,
      _ => ThemeMode.light,
    };
  }
}
