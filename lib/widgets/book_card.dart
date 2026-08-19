// =============================================================================
// BookCard — Carte de présentation d'un livre dans la liste.
// Utilise Hero animation pour la transition vers le détail.
// Affiche : titre, auteur, catégorie (CategoryChip), statut (_StatusBadge).
// Responsive : affiche un bouton ou une icône selon la largeur disponible.
// =============================================================================

import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/book.dart';
import 'category_chip.dart';
import 'premium_surface.dart';

/// Carte de livre avec :
/// - [Hero] pour l'animation de transition vers BookDetailScreen
/// - [LayoutBuilder] pour adapter l'affichage à la largeur
/// - Badge de statut coloré (disponible/emprunté/réservé/en retard)
class BookCard extends StatelessWidget {
  const BookCard({
    super.key,
    required this.book,
    required this.onTap,
    this.trailing,
    this.compact = false,
  });

  final Book book;
  final VoidCallback onTap;
  final Widget? trailing;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (book.status) {
      BookStatus.available => AppTheme.success,
      BookStatus.reserved => AppTheme.secondary,
      BookStatus.overdue => AppTheme.danger,
      BookStatus.borrowed => AppTheme.warning,
    };
    return PremiumSurface(
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final showButton = constraints.maxWidth > 390 && !compact;
            return Padding(
              padding: EdgeInsets.all(compact ? 12 : 16),
              child: Row(
                children: [
                  Hero(
                    tag: 'book-${book.id}',
                    child: Container(
                      width: compact ? 54 : 70,
                      height: compact ? 64 : 90,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppTheme.primary, AppTheme.secondary],
                        ),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.secondary.withValues(alpha: .22),
                            blurRadius: 18,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.menu_book_rounded,
                          color: Colors.white, size: 30),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(book.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 4),
                        Text(book.author,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: AppTheme.muted,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            CategoryChip(
                                label: book.category,
                                icon: Icons.category_outlined),
                            _StatusBadge(
                                label: book.status.label, color: statusColor),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  trailing ??
                      (showButton
                          ? FilledButton.tonalIcon(
                              onPressed: onTap,
                              icon: const Icon(Icons.visibility_outlined,
                                  size: 18),
                              label: const Text('Details'),
                            )
                          : IconButton.filledTonal(
                              tooltip: 'Details',
                              onPressed: onTap,
                              icon: const Icon(Icons.chevron_right_rounded),
                            )),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 10, color: color),
          const SizedBox(width: 5),
          Text(label,
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }
}
