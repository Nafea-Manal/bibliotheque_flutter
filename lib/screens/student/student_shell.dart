// =============================================================================
// StudentShell — Structure principale de l'interface étudiant.
// BottomNavigationBar avec 3 onglets : Ouvrages, Notifications, Profil.
// Utilise IndexedStack pour conserver l'état de chaque onglet.
// Charge les données au premier affichage via didChangeDependencies.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/library_provider.dart';
import 'books_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';

/// Shell étudiant avec navigation par onglets.
/// [IndexedStack] préserve l'état de chaque écran.
/// Chargement initial des données dans [didChangeDependencies].
class StudentShell extends StatefulWidget {
  const StudentShell({super.key});

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
  int _index = 0;
  bool _loadedUserData = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadedUserData) return;
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) {
      _loadedUserData = true;
      final library = context.read<LibraryProvider>();
      Future.microtask(() => library.load(userId: user.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [BooksScreen(), NotificationsScreen(), ProfileScreen()],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withValues(alpha: .08),
              blurRadius: 24,
              offset: const Offset(0, -8),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (value) => setState(() => _index = value),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book_rounded),
              label: 'Ouvrages',
            ),
            NavigationDestination(
              icon: Icon(Icons.notifications_none_rounded),
              selectedIcon: Icon(Icons.notifications_rounded),
              label: 'Notifications',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
