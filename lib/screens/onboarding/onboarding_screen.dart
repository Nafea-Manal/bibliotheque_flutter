// =============================================================================
// OnboardingScreen — Écran de présentation au premier lancement.
// Utilise PageView + PageController pour le défilement horizontal.
// 3 pages avec icônes, titres et descriptions.
// Indicateur de progression animé (AnimatedContainer).
// Bouton "Continuer" / "Commencer" selon la dernière page.
// =============================================================================

import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../widgets/app_button.dart';

/// Écran d'onboarding avec 3 slides de présentation.
/// - PageView avec PageController
/// - Indicateurs animés (ronds qui s'élargissent)
/// - Bouton Passer en haut à droite
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onFinish});

  final VoidCallback onFinish;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  final _pages = const [
    _OnboardingPage(
      icon: Icons.local_library_rounded,
      title: 'Bibliotheque academique',
      message:
          'Un espace moderne pour consulter, rechercher et emprunter les ouvrages.',
    ),
    _OnboardingPage(
      icon: Icons.manage_search_rounded,
      title: 'Recherche intelligente',
      message:
          'Filtres par categorie, disponibilite visible et details complets.',
    ),
    _OnboardingPage(
      icon: Icons.admin_panel_settings_rounded,
      title: 'Gestion professionnelle',
      message:
          'Tableau de bord gerant, statistiques, utilisateurs et suivi des emprunts.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _index == _pages.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                    onPressed: widget.onFinish, child: const Text('Passer')),
              ),
              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (value) => setState(() => _index = value),
                  children: _pages,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _pages.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: i == _index ? 26 : 9,
                    height: 9,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: i == _index
                          ? AppTheme.secondary
                          : const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              AppButton(
                label: isLast ? 'Commencer' : 'Continuer',
                icon:
                    isLast ? Icons.login_rounded : Icons.arrow_forward_rounded,
                onPressed: () {
                  if (isLast) {
                    widget.onFinish();
                  } else {
                    _controller.nextPage(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage(
      {required this.icon, required this.title, required this.message});

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            color: AppTheme.primary,
            borderRadius: BorderRadius.circular(36),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withValues(alpha: .18),
                blurRadius: 28,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 74),
        ),
        const SizedBox(height: 36),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(color: AppTheme.muted, height: 1.45),
          ),
        ),
      ],
    );
  }
}
