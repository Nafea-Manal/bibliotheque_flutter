// =============================================================================
// ErrorBanner — Bannière d'erreur conditionnelle.
// Ne s'affiche que si le message n'est pas null/vide.
// Utilise la couleur d'erreur du thème avec transparence.
// =============================================================================

import 'package:flutter/material.dart';

/// Bannière d'erreur. Disparaît automatiquement quand [message] est null.
/// Utilisé dans tous les écrans pour afficher les erreurs métier.
class ErrorBanner extends StatelessWidget {
  const ErrorBanner({super.key, required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    if (message == null || message!.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.error.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Theme.of(context).colorScheme.error),
          const SizedBox(width: 10),
          Expanded(child: Text(message!)),
        ],
      ),
    );
  }
}
