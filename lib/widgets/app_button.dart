// =============================================================================
// AppButton — Bouton réutilisable avec support du chargement, icône,
// et deux variants (primary = FilledButton, secondary = OutlinedButton).
// Utilise AnimatedSwitcher pour la transition smooth texte ↔ spinner.
// =============================================================================

import 'package:flutter/material.dart';

/// Widget bouton personnalisé.
/// - [isLoading] : affiche un spinner au lieu du label
/// - [secondary] : style OutlinedButton au lieu de FilledButton
/// - [icon] : icône optionnelle avant le texte
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.secondary = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    final child = AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: isLoading
          ? const SizedBox(
              key: ValueKey('loader'),
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: Colors.white),
            )
          : Row(
              key: const ValueKey('label'),
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20),
                  const SizedBox(width: 8)
                ],
                Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
              ],
            ),
    );
    if (secondary) {
      return OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 52),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: child,
      );
    }
    return FilledButton(onPressed: isLoading ? null : onPressed, child: child);
  }
}
