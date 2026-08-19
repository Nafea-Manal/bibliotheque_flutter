// =============================================================================
// PremiumSurface — Conteneur décoratif avec ombre portée et bordure.
// Utilisé dans toute l'application pour les cartes, sections, et listes.
// Style : fond blanc, border radius 22, ombre douce, bordure grise.
// Donne l'aspect "premium" et professionnel à l'interface.
// =============================================================================

import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Surface premium réutilisable.
/// Personnalisable : padding, radius, couleur de fond.
/// Contient les ombres et bordures qui définissent le style visuel.
class PremiumSurface extends StatelessWidget {
  const PremiumSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
    this.color = Colors.white,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppTheme.border),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: .07),
            blurRadius: 28,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: child,
    );
  }
}
