// =============================================================================
// AppTextField — Champ de formulaire réutilisable.
// Wrapper autour de TextFormField avec label, icône, validation,
// support du mode mot de passe (obscureText) et du multiligne (maxLines).
// =============================================================================

import 'package:flutter/material.dart';

/// Champ de texte personnalisé pour les formulaires.
/// Utilise TextFormField de Material 3 avec décorations standardisées.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.icon,
    this.validator,
    this.keyboardType,
    this.maxLines = 1,
    this.obscureText = false,
    this.onChanged,
    this.textInputAction,
  });

  final TextEditingController controller;
  final String label;
  final IconData? icon;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool obscureText;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: icon == null ? null : Icon(icon),
      ),
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
      obscureText: obscureText,
      onChanged: onChanged,
      textInputAction: textInputAction,
    );
  }
}
