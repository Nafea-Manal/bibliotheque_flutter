// =============================================================================
// StatCard — Carte de statistique avec icône et valeur.
// Contient un dégradé de couleur, une icône, un grand chiffre et un label.
// Utilisé dans le tableau de bord étudiant et gérant (Header, dashboard).
// =============================================================================

import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import 'premium_surface.dart';

/// Carte statistique. Affiche une valeur chiffrée avec son label et icône.
/// La couleur définit le dégradé de fond de l'icône.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.color = AppTheme.secondary,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isLight = color == Colors.white;
    return PremiumSurface(
      padding: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: isLight
                    ? null
                    : LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [color, color.withValues(alpha: .72)],
                      ),
                color: isLight ? AppTheme.softBlue : null,
                borderRadius: BorderRadius.circular(16),
              ),
              child:
                  Icon(icon, color: isLight ? AppTheme.primary : Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 2),
                  Text(title,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: AppTheme.muted, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
