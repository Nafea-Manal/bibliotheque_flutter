// =============================================================================
// BooksScreen — Écran principal de l'étudiant : catalogue des livres.
// Fonctionnalités : recherche, filtre par catégorie, tri, livres populaires.
// Header avec statistiques personnelles (emprunts, réservations, favoris).
// Responsive : affichage en liste ou grille selon la largeur (720px).
// RefreshIndicator pour recharger les données.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_routes.dart';
import '../../core/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/library_provider.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/book_card.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/loading_state.dart';
import '../../widgets/premium_surface.dart';
import '../../widgets/stat_card.dart';
import 'book_detail_screen.dart';

/// Écran principal étudiant avec catalogue complet.
/// - [LayoutBuilder] pour adapter l'affichage (liste/grille)
/// - [AnimatedSwitcher] pour transition loading ↔ contenu
/// - Filtres : recherche textuelle, catégorie, disponibilité, tri
class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final user = context.watch<AuthProvider>().currentUser;
    return Scaffold(
      appBar: AppBar(
        title: Text('Bonjour, ${user?.name.split(' ').first ?? 'Ahmed'}'),
        actions: [
          IconButton(
            tooltip: 'Deconnexion',
            onPressed: () => context.read<AuthProvider>().logout(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFEFF6FF), AppTheme.background],
          ),
        ),
        child: RefreshIndicator(
          onRefresh: () =>
              context.read<LibraryProvider>().load(userId: user?.id),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
            children: [
              _Header(
                firstName: user?.name.split(' ').first ?? 'Ahmed',
                borrowed: user == null ? 0 : library.activeLoansCount(user.id),
                reservations: user == null
                    ? 0
                    : library.reservationsForUser(user.id).length,
                favorites: library.favoriteBookIds.length,
                dueSoon: user == null ? 0 : library.dueSoonCount(user.id),
              ),
              const SizedBox(height: 18),
              ErrorBanner(message: library.errorMessage),
              PremiumSurface(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    AppTextField(
                      controller: _search,
                      label: 'Rechercher un titre, auteur ou categorie',
                      icon: Icons.search_rounded,
                      onChanged: context.read<LibraryProvider>().updateSearch,
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 44,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: library.categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final category = library.categories[index];
                          return CategoryChip(
                            label: category,
                            icon: category == 'Tous'
                                ? Icons.apps_rounded
                                : Icons.category_outlined,
                            selected: library.selectedCategory == category,
                            onTap: () => context
                                .read<LibraryProvider>()
                                .updateCategory(category),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Disponibles seulement',
                                style: TextStyle(fontWeight: FontWeight.w800)),
                            value: library.availableOnly,
                            onChanged: context
                                .read<LibraryProvider>()
                                .updateAvailableOnly,
                          ),
                        ),
                      ],
                    ),
                    DropdownButtonFormField<BookSortOption>(
                      initialValue: library.sortOption,
                      decoration: const InputDecoration(
                        labelText: 'Trier par',
                        prefixIcon: Icon(Icons.sort_rounded),
                      ),
                      items: BookSortOption.values
                          .map((option) => DropdownMenuItem(
                              value: option, child: Text(option.label)))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          context
                              .read<LibraryProvider>()
                              .updateSortOption(value);
                        }
                      },
                    ),
                  ],
                ),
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
                          label:
                              Text('Score ${library.popularityScore(book)}')),
                      onTap: () => Navigator.of(context).push(
                          AppRoutes.fade(BookDetailScreen(bookId: book.id))),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text('Selection academique',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: library.isLoading
                    ? const SizedBox(height: 320, child: LoadingState())
                    : library.filteredBooks.isEmpty
                        ? const SizedBox(
                            height: 320,
                            child: EmptyState(
                              icon: Icons.search_off_rounded,
                              title: 'Aucun ouvrage',
                              message:
                                  'Essayez une autre recherche ou changez de categorie.',
                            ),
                          )
                        : LayoutBuilder(
                            builder: (context, constraints) {
                              final wide = constraints.maxWidth > 720;
                              if (!wide) {
                                return Column(
                                  children: library.filteredBooks
                                      .map(
                                        (book) => Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 14),
                                          child: BookCard(
                                            book: book,
                                            onTap: () => Navigator.of(context)
                                                .push(AppRoutes.fade(
                                                    BookDetailScreen(
                                                        bookId: book.id))),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                );
                              }
                              return GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: library.filteredBooks.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 2.72,
                                  mainAxisSpacing: 14,
                                  crossAxisSpacing: 14,
                                ),
                                itemBuilder: (context, index) {
                                  final book = library.filteredBooks[index];
                                  return BookCard(
                                    book: book,
                                    onTap: () => Navigator.of(context).push(
                                        AppRoutes.fade(
                                            BookDetailScreen(bookId: book.id))),
                                  );
                                },
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.firstName,
    required this.borrowed,
    required this.reservations,
    required this.favorites,
    required this.dueSoon,
  });

  final String firstName;
  final int borrowed;
  final int reservations;
  final int favorites;
  final int dueSoon;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Bonjour, $firstName',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w900)),
              ),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(16)),
                child: const Icon(Icons.school_rounded, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Votre bibliotheque mobile, claire et professionnelle.',
              style: TextStyle(
                  color: Color(0xFFE2E8F0), fontWeight: FontWeight.w600)),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                  child: StatCard(
                      title: 'Emprunts',
                      value: '$borrowed',
                      icon: Icons.shopping_bag_outlined,
                      color: Colors.white)),
              const SizedBox(width: 10),
              Expanded(
                  child: StatCard(
                      title: 'Reservations',
                      value: '$reservations',
                      icon: Icons.bookmark_added_outlined,
                      color: AppTheme.success)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                  child: StatCard(
                      title: 'Favoris',
                      value: '$favorites',
                      icon: Icons.favorite_outline,
                      color: AppTheme.warning)),
              const SizedBox(width: 10),
              Expanded(
                  child: StatCard(
                      title: 'Retours proches',
                      value: '$dueSoon',
                      icon: Icons.event_available_outlined,
                      color: AppTheme.secondary)),
            ],
          ),
        ],
      ),
    );
  }
}
