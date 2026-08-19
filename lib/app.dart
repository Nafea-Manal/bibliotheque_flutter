// =============================================================================
// Widget racine de l'application Material.
// Gère le routing basé sur l'état d'authentification et le rôle utilisateur.
// Utilise MaterialApp avec thème clair/sombre.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/theme_controller.dart';
import 'core/app_theme.dart';
import 'models/app_user.dart';
import 'providers/auth_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/manager/manager_shell.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/student/student_shell.dart';
import 'widgets/loading_state.dart';

/// Application principale avec MaterialApp.
/// On utilise [Consumer] pour réagir aux changements d'authentification.
/// [AnimatedSwitcher] permet une transition fluide entre les écrans.
class LibraryApp extends StatefulWidget {
  const LibraryApp({super.key});

  @override
  State<LibraryApp> createState() => _LibraryAppState();
}

class _LibraryAppState extends State<LibraryApp> {
  bool _showOnboarding = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bibliotheque Pro',
      debugShowCheckedModeBanner: false,
      // Thèmes Material 3 — clair et sombre
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: context.watch<ThemeController>().themeMode,
      // Routage conditionnel selon l'état d'authentification
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          if (auth.isLoading) {
            return const Scaffold(
                body: LoadingState(message: 'Initialisation...'));
          }
          final user = auth.currentUser;
          // AnimatedSwitcher : transition en fondu entre les écrans
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            child: user == null
                ? // Non connecté → Onboarding ou Login
                (_showOnboarding
                    ? OnboardingScreen(
                        onFinish: () => setState(() => _showOnboarding = false))
                    : const LoginScreen())
                : // Connecté → Shell selon le rôle (manager ou étudiant)
                (user.role == UserRole.manager
                    ? const ManagerShell()
                    : const StudentShell()),
          );
        },
      ),
    );
  }
}
