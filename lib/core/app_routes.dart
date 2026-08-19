// =============================================================================
// AppRoutes — configuration des transitions de navigation.
// Transition personnalisée : fondu + léger slide vers le haut.
// Utilise PageRouteBuilder avec CurvedAnimation pour un rendu fluide.
// =============================================================================

import 'package:flutter/material.dart';

/// Classe utilitaire pour les transitions de navigation.
/// [fade] crée une route avec animation de fondu et glissement.
class AppRoutes {
  static Route<T> fade<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        return FadeTransition(
          opacity:
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, .03),
              end: Offset.zero,
            ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
            child: child,
          ),
        );
      },
    );
  }
}
