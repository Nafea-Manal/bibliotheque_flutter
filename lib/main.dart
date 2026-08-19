// =============================================================================
// Point d'entrée de l'application Bibliotheque Pro
// Architecture : Provider + Hive (stockage local)
// Rôle : Initialiser Hive, injecter les dépendances via MultiProvider
// =============================================================================

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'controllers/theme_controller.dart';
import 'providers/auth_provider.dart';
import 'providers/library_provider.dart';
import 'repositories/local_auth_repository.dart';
import 'repositories/local_library_repository.dart';
import 'services/local_database.dart';

/// Fonction principale asynchrone obligatoire dans Flutter.
/// On initialise Hive (base de données NoSQL locale), puis on injecte
/// les providers avant de lancer l'application.
Future<void> main() async {
  // Nécessaire pour utiliser les plugins natifs avant runApp
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter(); // Initialisation du stockage Hive
  final database = LocalDatabase();
  await database.init(); // Ouvrir toutes les boxes + seed des données
  runApp(BibliothequeRoot(database: database));
}

/// Widget racine qui injecte tous les providers via [MultiProvider].
/// C'est ici que l'on met en place l'architecture de state management.
/// [database] est partagé entre tous les providers qui en ont besoin.
class BibliothequeRoot extends StatelessWidget {
  const BibliothequeRoot({super.key, required this.database});

  final LocalDatabase database;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Injection de la base de données (simple Provider, pas ChangeNotifier)
        Provider<LocalDatabase>.value(value: database),

        // Contrôle du thème clair/sombre
        ChangeNotifierProvider(
          create: (_) => ThemeController(database)..load(),
        ),

        // Authentification : vérifie la session au démarrage
        ChangeNotifierProvider(
          create: (_) =>
              AuthProvider(LocalAuthRepository(database))..restoreSession(),
        ),

        // Gestion de la bibliothèque (livres, emprunts, réservations...)
        ChangeNotifierProvider(
          create: (_) => LibraryProvider(LocalLibraryRepository(database)),
        ),
      ],
      child: const LibraryApp(),
    );
  }
}
