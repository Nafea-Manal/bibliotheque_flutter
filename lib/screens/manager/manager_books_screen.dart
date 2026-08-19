// =============================================================================
// ManagerBooksScreen — Tableau de bord du gérant (onglet Livres).
// Affiche : header de pilotage, statistiques (10 cartes), sections
// (emprunts récents, retours, réservations, activités, livres populaires),
// actions rapides par drag & drop (Draggable + DragTarget),
// catalogue complet avec suppression (Dismissible) et édition.
// Bouton d'initialisation des données de démonstration.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_routes.dart';
import '../../core/app_theme.dart';
import '../../models/book.dart';
import '../../providers/auth_provider.dart';
import '../../providers/library_provider.dart';
import '../../widgets/book_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/loading_state.dart';
import '../../widgets/premium_surface.dart';
import '../../widgets/stat_card.dart';
import 'book_form_screen.dart';

/// Écran principal du gérant avec tableau de bord et catalogue.
/// Utilise [Draggable] + [DragTarget] pour les actions rapides.
/// [Dismissible] pour la suppression avec SnackBar d'annulation.
class ManagerBooksScreen extends StatelessWidget {
  const ManagerBooksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final activeLoans = library.loans.where((loan) => loan.isActive).length;
    if (library.isLoading) return const LoadingState();
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFEFF6FF), AppTheme.background],
        ),
      ),
      child: RefreshIndicator(
        onRefresh: () => context.read<LibraryProvider>().load(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 96),
          children: [
            ErrorBanner(message: library.errorMessage),
            const _ManagerHero(),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => _confirmSeed(context),
              icon: const Icon(Icons.storage_rounded),
              label: const Text('Initialiser les donnees locales'),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _StatBox(
                    child: StatCard(
                        title: 'Total ouvrages',
                        value: '${library.books.length}',
                        icon: Icons.menu_book_rounded)),
                _StatBox(
                    child: StatCard(
                        title: 'Disponibles',
                        value:
                            '${library.books.where((b) => b.isAvailable).length}',
                        icon: Icons.check_circle_outline,
                        color: AppTheme.success)),
                _StatBox(
                    child: StatCard(
                        title: 'Empruntes',
                        value: '${library.borrowedBooksCount}',
                        icon: Icons.shopping_bag_outlined,
                        color: AppTheme.warning)),
                _StatBox(
                    child: StatCard(
                        title: 'Livres reserves',
                        value: '${library.reservedBooksCount}',
                        icon: Icons.bookmark_added_outlined,
                        color: AppTheme.secondary)),
                _StatBox(
                    child: StatCard(
                        title: 'Emprunts en cours',
                        value: '$activeLoans',
                        icon: Icons.timelapse_rounded,
                        color: AppTheme.warning)),
                _StatBox(
                    child: StatCard(
                        title: 'Retards',
                        value: '${library.overdueCount}',
                        icon: Icons.warning_amber_rounded,
                        color: AppTheme.danger)),
                _StatBox(
                    child: StatCard(
                        title: 'Reservations',
                        value: '${library.activeReservationsCount}',
                        icon: Icons.bookmark_added_outlined,
                        color: AppTheme.secondary)),
                _StatBox(
                    child: StatCard(
                        title: 'Categories',
                        value: '${library.managedCategories.length}',
                        icon: Icons.category_outlined,
                        color: AppTheme.primary)),
                _StatBox(
                    child: StatCard(
                        title: 'Notifications',
                        value: '${library.unreadNotificationsCount}',
                        icon: Icons.notifications_active_outlined,
                        color: AppTheme.danger)),
                _StatBox(
                    child: StatCard(
                        title: 'Utilisateurs',
                        value: '${library.users.length}',
                        icon: Icons.group_outlined,
                        color: AppTheme.primary)),
              ],
            ),
            const SizedBox(height: 18),
            _DashboardSection(
              title: 'Derniers emprunts',
              emptyText: 'Aucun emprunt recent.',
              children: library.recentLoans.take(3).map((loan) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.history_edu_rounded),
                  title: Text(loan.bookTitle,
                      style: const TextStyle(fontWeight: FontWeight.w900)),
                  subtitle: Text(loan.userName),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            _DashboardSection(
              title: 'Retours aujourd’hui',
              emptyText: 'Aucun retour prevu aujourd’hui.',
              children: library.loans
                  .where((loan) => loan.isDueToday)
                  .take(3)
                  .map((loan) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.today_outlined),
                        title: Text(loan.bookTitle,
                            style:
                                const TextStyle(fontWeight: FontWeight.w900)),
                        subtitle: Text(loan.userName),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 12),
            _DashboardSection(
              title: 'Reservations recentes',
              emptyText: 'Aucune reservation recente.',
              children: library.recentReservations.take(3).map((reservation) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.bookmark_added_outlined),
                  title: Text(reservation.bookTitle,
                      style: const TextStyle(fontWeight: FontWeight.w900)),
                  subtitle: Text(reservation.userName),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            _DashboardSection(
              title: 'Activites recentes',
              emptyText: 'Aucune activite recente.',
              children: library.recentActivities.map((activity) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.bolt_rounded),
                  title: Text(activity.title,
                      style: const TextStyle(fontWeight: FontWeight.w900)),
                  subtitle: Text(activity.description),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            Text('Livres populaires',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            ...library.popularBooks.map(
              (book) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: PremiumSurface(
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    leading: const Icon(Icons.local_fire_department_rounded,
                        color: AppTheme.warning),
                    title: Text(book.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w900)),
                    subtitle: Text('${book.author} • ${book.category}'),
                    trailing: Chip(
                        label: Text('Score ${library.popularityScore(book)}')),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const PremiumSurface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Actions rapides par glisser-deposer',
                      style:
                          TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                          child: _DropZone(
                              title: 'Marquer comme emprunte',
                              icon: Icons.login_rounded,
                              borrowed: true)),
                      SizedBox(width: 12),
                      Expanded(
                          child: _DropZone(
                              title: 'Marquer comme disponible',
                              icon: Icons.assignment_turned_in_outlined,
                              borrowed: false)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text('Catalogue',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            if (library.books.isEmpty)
              const SizedBox(
                  height: 360,
                  child: EmptyState(
                      icon: Icons.library_add_outlined,
                      title: 'Catalogue vide',
                      message: 'Ajoutez votre premier ouvrage.'))
            else
              ...library.books.map((book) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Dismissible(
                    key: ValueKey('manager-book-${book.id}'),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      decoration: BoxDecoration(
                          color: AppTheme.danger,
                          borderRadius: BorderRadius.circular(22)),
                      child:
                          const Icon(Icons.delete_outline, color: Colors.white),
                    ),
                    confirmDismiss: (_) => _deleteWithUndo(context, book),
                    child: Draggable<Book>(
                      data: book,
                      feedback: Material(
                        color: Colors.transparent,
                        child: SizedBox(
                          width: 340,
                          child: Opacity(
                              opacity: .92,
                              child: BookCard(
                                  book: book, compact: true, onTap: () {})),
                        ),
                      ),
                      childWhenDragging: Opacity(
                          opacity: .45, child: _AdminBookCard(book: book)),
                      child: _AdminBookCard(book: book),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Future<bool> _deleteWithUndo(BuildContext context, Book book) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer ce livre ?'),
        content: Text(
          'Le livre "${book.title}" sera supprime uniquement s’il n’a aucun emprunt ou reservation active.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return false;
    final provider = context.read<LibraryProvider>();
    final ok = await provider.deleteBook(book.id);
    if (!context.mounted) return false;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(provider.errorMessage ?? 'Suppression impossible.')));
      return false;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${book.title} supprime'),
        action: SnackBarAction(
          label: 'Annuler',
          onPressed: () => context.read<LibraryProvider>().saveBook(book),
        ),
      ),
    );
    return true;
  }

  Future<void> _confirmSeed(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Initialiser Hive ?'),
        content: const Text(
            'Les donnees de demonstration seront ajoutees si elles ne sont pas deja presentes.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Initialiser')),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final ok = await context.read<LibraryProvider>().seedDatabase();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(ok
              ? 'Base de donnees initialisee.'
              : context.read<LibraryProvider>().errorMessage ??
                  'Initialisation impossible.')),
    );
  }
}

class _ManagerHero extends StatelessWidget {
  const _ManagerHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.navy2, AppTheme.primary, AppTheme.secondary],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: .22),
            blurRadius: 28,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: const Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pilotage bibliotheque',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900)),
                SizedBox(height: 6),
                Text(
                    'Supervisez les ouvrages, les utilisateurs et les emprunts.',
                    style: TextStyle(
                        color: Color(0xFFE2E8F0), fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          Icon(Icons.dashboard_customize_rounded,
              color: Colors.white, size: 38),
        ],
      ),
    );
  }
}

class _AdminBookCard extends StatelessWidget {
  const _AdminBookCard({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    return BookCard(
      book: book,
      onTap: () => Navigator.of(context)
          .push(AppRoutes.fade(BookFormScreen(book: book))),
      trailing: Wrap(
        spacing: 2,
        children: [
          IconButton(
            tooltip: 'Modifier',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context)
                .push(AppRoutes.fade(BookFormScreen(book: book))),
          ),
          const Icon(Icons.drag_indicator_rounded, color: AppTheme.muted),
        ],
      ),
    );
  }
}

class _DropZone extends StatelessWidget {
  const _DropZone(
      {required this.title, required this.icon, required this.borrowed});

  final String title;
  final IconData icon;
  final bool borrowed;

  @override
  Widget build(BuildContext context) {
    return DragTarget<Book>(
      onAcceptWithDetails: (details) {
        final manager = context.read<AuthProvider>().currentUser!;
        if (borrowed) {
          context
              .read<LibraryProvider>()
              .markBorrowedByManager(details.data, manager);
        } else {
          context.read<LibraryProvider>().markAvailable(details.data);
        }
      },
      builder: (context, candidates, rejected) {
        final active = candidates.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 112,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: active
                ? AppTheme.secondary.withValues(alpha: .14)
                : AppTheme.background,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
                color: active ? AppTheme.secondary : AppTheme.border,
                width: active ? 2 : 1),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: borrowed ? AppTheme.warning : AppTheme.success),
              const SizedBox(height: 8),
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w900)),
            ],
          ),
        );
      },
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
        width: MediaQuery.sizeOf(context).width > 760 ? 250 : double.infinity,
        child: child);
  }
}

class _DashboardSection extends StatelessWidget {
  const _DashboardSection({
    required this.title,
    required this.emptyText,
    required this.children,
  });

  final String title;
  final String emptyText;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return PremiumSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          const SizedBox(height: 8),
          if (children.isEmpty)
            Text(emptyText, style: const TextStyle(color: AppTheme.muted))
          else
            ...children,
        ],
      ),
    );
  }
}
