// =============================================================================
// ThemeToggleButton — Bouton animé pour basculer entre thème clair/sombre.
// Utilise AnimationController + SingleTickerProviderStateMixin.
// Animation : rotation (0 → π) + scale (1 → 0.6 → 1) pour un effet fluide.
// Icône : soleil en mode clair, lune en mode sombre.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/theme_controller.dart';

/// Bouton de bascule de thème avec animation personnalisée.
/// Utilise [AnimationController] avec [CurvedAnimation] pour
/// une rotation et une mise à l'échelle synchronisées.
class ThemeToggleButton extends StatefulWidget {
  const ThemeToggleButton({super.key});

  @override
  State<ThemeToggleButton> createState() => _ThemeToggleButtonState();
}

class _ThemeToggleButtonState extends State<ThemeToggleButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _rotation;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _rotation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1, end: 0.6), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 0.6, end: 1), weight: 50),
    ]).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );

    // Sync initial state
    final isDark = context.read<ThemeController>().isDark;
    if (isDark) _controller.value = 1;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    final themeCtrl = context.read<ThemeController>();
    if (themeCtrl.isDark) {
      _controller.reverse();
    } else {
      _controller.forward();
    }
    themeCtrl.toggle();
  }

  @override
  Widget build(BuildContext context) {
    // Watch only to react to external changes
    final isDark = context.watch<ThemeController>().isDark;
    final colorScheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: isDark ? 'Mode clair' : 'Mode sombre',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(50),
          onTap: _toggle,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark
                      ? colorScheme.primary.withValues(alpha: 0.12)
                      : colorScheme.primary.withValues(alpha: 0.08),
                ),
                child: Transform.rotate(
                  angle: _rotation.value * 3.14159,
                  child: Transform.scale(
                    scale: _scale.value,
                    child: Icon(
                      isDark
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_rounded,
                      color: isDark
                          ? colorScheme.primary
                          : const Color(0xFFF59E0B),
                      size: 22,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
