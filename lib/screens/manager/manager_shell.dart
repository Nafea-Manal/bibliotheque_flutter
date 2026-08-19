// =============================================================================
// ManagerShell — Structure principale de l'interface gérant.
// 5 onglets : Livres, Catégories, Utilisateurs, Emprunts, Notifications.
// FloatingActionButton pour ajouter un livre rapidement.
// ThemeToggleButton pour basculer le thème clair/sombre.
// IndexedStack pour préserver l'état de chaque onglet.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_routes.dart';
import '../../core/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/library_provider.dart';
import '../../widgets/theme_toggle_button.dart';
import 'book_form_screen.dart';
import 'manager_books_screen.dart';
import 'manager_categories_screen.dart';
import 'manager_loans_screen.dart';
import 'manager_notifications_screen.dart';
import 'manager_users_screen.dart';

/// Shell gérant avec navigation par onglets.
/// FAB pour ajouter un livre depuis l'onglet Livres.
class ManagerShell extends StatefulWidget {
  const ManagerShell({super.key});

  @override
  State<ManagerShell> createState() => _ManagerShellState();
}

class _ManagerShellState extends State<ManagerShell> {
  int _index = 0;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final library = context.read<LibraryProvider>();
    final manager = context.read<AuthProvider>().currentUser;
    Future.microtask(() => library.load(userId: manager?.id, isManager: true));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Espace Gerant'),
        actions: [
          const ThemeToggleButton(),
          IconButton(
            tooltip: 'Actualiser',
            onPressed: () {
              final manager = context.read<AuthProvider>().currentUser;
              context
                  .read<LibraryProvider>()
                  .load(userId: manager?.id, isManager: true);
            },
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Deconnexion',
            onPressed: () => context.read<AuthProvider>().logout(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: const [
          ManagerBooksScreen(),
          ManagerCategoriesScreen(),
          ManagerUsersScreen(),
          ManagerLoansScreen(),
          ManagerNotificationsScreen(),
        ],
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
                icon: Icon(Icons.library_books_outlined),
                selectedIcon: Icon(Icons.library_books),
                label: 'Livres'),
            NavigationDestination(
                icon: Icon(Icons.category_outlined),
                selectedIcon: Icon(Icons.category),
                label: 'Categories'),
            NavigationDestination(
                icon: Icon(Icons.group_outlined),
                selectedIcon: Icon(Icons.group),
                label: 'Users'),
            NavigationDestination(
                icon: Icon(Icons.assignment_outlined),
                selectedIcon: Icon(Icons.assignment),
                label: 'Emprunts'),
            NavigationDestination(
                icon: Icon(Icons.notifications_none_rounded),
                selectedIcon: Icon(Icons.notifications_rounded),
                label: 'Notifs'),
          ],
        ),
      ),
      floatingActionButton: _index == 0
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.of(context)
                  .push(AppRoutes.fade(const BookFormScreen())),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Livre'),
            )
          : null,
    );
  }
}
