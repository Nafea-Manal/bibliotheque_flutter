// =============================================================================
// BookDetailScreen — Détail complet d'un livre.
// Affiche : héros (titre, auteur, statut), QR code, description,
// statut d'emprunt actif, actions (emprunter/réserver), likes/dislikes,
// commentaires, ajout de commentaire.
// Utilise Hero animation depuis BookCard (tag: 'book-${book.id}').
// QR code généré avec le package qr_flutter.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/app_theme.dart';
import '../../models/book.dart';
import '../../providers/auth_provider.dart';
import '../../providers/library_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/premium_surface.dart';

/// Écran de détail d'un livre avec toutes les interactions possibles :
/// emprunt, réservation, like/dislike, commentaire, favoris, QR code.
class BookDetailScreen extends StatefulWidget {
  const BookDetailScreen({super.key, required this.bookId});

  final String bookId;

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  final _comment = TextEditingController();

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final user = context.watch<AuthProvider>().currentUser;
    final book = library.bookById(widget.bookId);
    if (book == null || user == null) {
      return const Scaffold(
          body: EmptyState(
              icon: Icons.error_outline,
              title: 'Ouvrage introuvable',
              message: 'Le livre demande n’existe plus.'));
    }
    final comments = library.commentsForBook(book.id);
    final activeLoan = library
        .loansForUser(user.id)
        .where((loan) => loan.bookId == book.id && loan.isActive)
        .firstOrNull;
    final reservation = library
        .reservationsForBook(book.id)
        .where((item) => item.userId == user.id)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail ouvrage'),
        actions: [
          IconButton(
            tooltip: library.isFavorite(book.id)
                ? 'Retirer des favoris'
                : 'Ajouter aux favoris',
            onPressed: () => context
                .read<LibraryProvider>()
                .toggleFavorite(user.id, book.id),
            icon: Icon(library.isFavorite(book.id)
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded),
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
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
          children: [
            ErrorBanner(message: library.errorMessage),
            _BookHero(book: book),
            const SizedBox(height: 18),
            PremiumSurface(
              child: Row(
                children: [
                  QrImageView(
                      data: book.code.isEmpty ? book.id : book.code, size: 86),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Code ouvrage',
                            style: TextStyle(
                                color: AppTheme.muted,
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(book.code.isEmpty ? book.id : book.code,
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.w900)),
                        if (reservation != null) ...[
                          const SizedBox(height: 8),
                          Text(
                              'Position dans la file : ${reservation.queuePosition}',
                              style: const TextStyle(
                                  color: AppTheme.secondary,
                                  fontWeight: FontWeight.w800)),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (activeLoan != null) ...[
              PremiumSurface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        activeLoan.isOverdue
                            ? 'Livre non retourne a temps'
                            : 'Emprunt en cours',
                        style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: activeLoan.isOverdue
                                ? AppTheme.danger
                                : AppTheme.primary)),
                    const SizedBox(height: 8),
                    Text(
                        'Emprunte le : ${DateFormat('dd/MM/yyyy').format(activeLoan.borrowedAt)}'),
                    Text(
                        'A retourner avant : ${DateFormat('dd/MM/yyyy').format(activeLoan.dueAt)}'),
                    const Text('Duree : 14 jours'),
                    if (activeLoan.isOverdue)
                      const Chip(
                          label: Text('En retard'),
                          avatar: Icon(Icons.warning_amber_rounded,
                              color: AppTheme.danger)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            PremiumSurface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Description',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 10),
                  Text(book.description,
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(height: 1.5, color: AppTheme.muted)),
                  const SizedBox(height: 18),
                  _Actions(book: book, userId: user.id),
                ],
              ),
            ),
            const SizedBox(height: 16),
            PremiumSurface(
              child: Row(
                children: [
                  Expanded(
                    child: _ReactionButton(
                      icon: Icons.thumb_up_alt_outlined,
                      label: '${book.likes}',
                      caption: 'Likes',
                      color: AppTheme.success,
                      active: library.voteForBook(book.id) == 'like',
                      onTap: () => context
                          .read<LibraryProvider>()
                          .react(book, user.id, like: true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ReactionButton(
                      icon: Icons.thumb_down_alt_outlined,
                      label: '${book.dislikes}',
                      caption: 'Dislikes',
                      color: AppTheme.danger,
                      active: library.voteForBook(book.id) == 'dislike',
                      onTap: () => context
                          .read<LibraryProvider>()
                          .react(book, user.id, like: false),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text('Avis et commentaires',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            PremiumSurface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                      controller: _comment,
                      label: 'Ajouter un commentaire',
                      icon: Icons.mode_comment_outlined,
                      maxLines: 3),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.icon(
                      onPressed: () async {
                        final ok = await context
                            .read<LibraryProvider>()
                            .addReview(book, user, _comment.text);
                        if (ok) _comment.clear();
                      },
                      icon: const Icon(Icons.send_rounded),
                      label: const Text('Publier'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (comments.isEmpty)
              const EmptyState(
                  icon: Icons.chat_bubble_outline,
                  title: 'Aucun avis',
                  message: 'Soyez le premier a commenter cet ouvrage.')
            else
              ...comments.map(
                (comment) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: PremiumSurface(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          backgroundColor:
                              AppTheme.secondary.withValues(alpha: .12),
                          child: const Icon(Icons.person_outline,
                              color: AppTheme.secondary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(comment.userName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900)),
                              const SizedBox(height: 2),
                              Text(
                                  DateFormat('dd/MM/yyyy HH:mm')
                                      .format(comment.createdAt),
                                  style: const TextStyle(
                                      color: AppTheme.muted, fontSize: 12)),
                              const SizedBox(height: 8),
                              Text(comment.comment,
                                  style: const TextStyle(height: 1.35)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BookHero extends StatelessWidget {
  const _BookHero({required this.book});

  final Book book;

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
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: .24),
            blurRadius: 30,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hero(
            tag: 'book-${book.id}',
            child: Container(
              width: 112,
              height: 154,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.white.withValues(alpha: .18)),
              ),
              child: const Icon(Icons.auto_stories_rounded,
                  size: 54, color: Colors.white),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(book.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900, color: Colors.white)),
                const SizedBox(height: 8),
                Text(book.author,
                    style: const TextStyle(
                        color: Color(0xFFE2E8F0),
                        fontSize: 16,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 14),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  Chip(
                      label: Text(book.category),
                      avatar: const Icon(Icons.category_outlined, size: 18)),
                  Chip(
                    label: Text(book.status.label),
                    avatar: Icon(Icons.circle,
                        size: 12,
                        color: book.isAvailable
                            ? AppTheme.success
                            : AppTheme.warning),
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.book, required this.userId});

  final Book book;
  final String userId;

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    if (book.borrowedByUserId == userId) {
      final loan = library
          .loansForUser(userId)
          .where((loan) => loan.bookId == book.id && loan.isActive)
          .firstOrNull;
      return Chip(
          label: Text(loan?.isOverdue == true
              ? 'En retard'
              : 'Vous avez emprunte cet ouvrage'),
          avatar: Icon(loan?.isOverdue == true
              ? Icons.warning_amber_rounded
              : Icons.check_circle_outline));
    }
    final reservation = library
        .reservationsForBook(book.id)
        .where((item) => item.userId == userId)
        .firstOrNull;
    if (reservation != null) {
      return Chip(
          label: Text(
              'Reservation enregistree - position ${reservation.queuePosition}'),
          avatar: const Icon(Icons.bookmark_added_outlined));
    }
    return AppButton(
      label:
          book.isAvailable ? 'Emprunter cet ouvrage' : 'Reserver cet ouvrage',
      icon: book.isAvailable
          ? Icons.shopping_bag_outlined
          : Icons.bookmark_add_outlined,
      isLoading: library.isLoading,
      onPressed: () async {
        final user = context.read<AuthProvider>().currentUser!;
        if (book.isAvailable) {
          final ok =
              await context.read<LibraryProvider>().borrowBook(book, user);
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(ok
                  ? 'Livre emprunte avec succes.'
                  : context.read<LibraryProvider>().errorMessage ??
                      'Emprunt impossible.'),
            ),
          );
        } else {
          final ok =
              await context.read<LibraryProvider>().reserveBook(book, user);
          if (!context.mounted) return;
          final reservation = context
              .read<LibraryProvider>()
              .reservationsForBook(book.id)
              .where((item) => item.userId == user.id)
              .firstOrNull;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(ok
                  ? 'Réservation enregistrée. Votre position : ${reservation?.queuePosition ?? '-'}'
                  : context.read<LibraryProvider>().errorMessage ??
                      'Reservation impossible.'),
            ),
          );
        }
      },
    );
  }
}

class _ReactionButton extends StatelessWidget {
  const _ReactionButton({
    required this.icon,
    required this.label,
    required this.caption,
    required this.color,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final String caption;
  final Color color;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: color.withValues(alpha: active ? .18 : .08),
            border: Border.all(
                color: active ? color : Colors.transparent, width: 1.4),
            borderRadius: BorderRadius.circular(18)),
        child: Row(
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontWeight: FontWeight.w900, fontSize: 17)),
                Text(caption,
                    style:
                        const TextStyle(color: AppTheme.muted, fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
