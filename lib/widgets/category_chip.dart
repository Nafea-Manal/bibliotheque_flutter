// =============================================================================
// CategoryChip — Chip interactive pour filtrer les livres par catégorie.
// Animation sur la couleur de fond et la bordure via AnimatedContainer.
// Affiche une icône + label avec taille maximale (maxWidth: 172).
// =============================================================================

import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Chip de catégorie avec état sélectionné/déselectionné.
/// Utilisé horizontalement dans un ListView scrollable.
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppTheme.secondary : AppTheme.muted;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 172),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? AppTheme.secondary.withValues(alpha: .12)
                : Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
                color: selected ? AppTheme.secondary : const Color(0xFFE2E8F0)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: TextStyle(color: color, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
