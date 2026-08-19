// =============================================================================
// LoadingState — Indicateur de chargement centré avec message.
// Affiche un CircularProgressIndicator + texte personnalisable.
// Utilisé partout où une opération asynchrone est en cours.
// =============================================================================

import 'package:flutter/material.dart';

/// État de chargement centré. Message par défaut : "Chargement...".
class LoadingState extends StatelessWidget {
  const LoadingState({super.key, this.message = 'Chargement...'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(message, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
