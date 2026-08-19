// =============================================================================
// RegisterScreen — Écran d'inscription (création de compte).
// Champs : nom, email, mot de passe, téléphone, filière.
// Choix du rôle (étudiant/gérant) via SegmentedButton Material 3.
// Validation des champs avec messages d'erreur personnalisés.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/error_banner.dart';

/// Écran d'inscription avec formulaire complet.
/// Utilise [SegmentedButton] pour le choix du rôle utilisateur.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController();
  final _department = TextEditingController();
  UserRole _role = UserRole.student;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _phone.dispose();
    _department.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Inscription')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ErrorBanner(message: auth.errorMessage),
                    AppTextField(
                        controller: _name,
                        label: 'Nom complet',
                        icon: Icons.person_outline,
                        validator: _required),
                    const SizedBox(height: 14),
                    AppTextField(
                        controller: _email,
                        label: 'Email',
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: _emailValidator),
                    const SizedBox(height: 14),
                    AppTextField(
                        controller: _password,
                        label: 'Mot de passe',
                        icon: Icons.lock_outline,
                        obscureText: true,
                        validator: _passwordValidator),
                    const SizedBox(height: 14),
                    AppTextField(
                        controller: _phone,
                        label: 'Telephone',
                        icon: Icons.phone_outlined),
                    const SizedBox(height: 14),
                    AppTextField(
                        controller: _department,
                        label: 'Filiere / Departement',
                        icon: Icons.school_outlined),
                    const SizedBox(height: 18),
                    SegmentedButton<UserRole>(
                      segments: const [
                        ButtonSegment(
                            value: UserRole.student,
                            label: Text('Etudiant'),
                            icon: Icon(Icons.school_outlined)),
                        ButtonSegment(
                            value: UserRole.manager,
                            label: Text('Gerant'),
                            icon: Icon(Icons.admin_panel_settings_outlined)),
                      ],
                      selected: {_role},
                      onSelectionChanged: (values) =>
                          setState(() => _role = values.first),
                    ),
                    const SizedBox(height: 24),
                    AppButton(
                      label: 'Creer mon compte',
                      icon: Icons.person_add_alt_1,
                      isLoading: auth.isLoading,
                      onPressed: () async {
                        if (!_formKey.currentState!.validate()) return;
                        final ok = await context.read<AuthProvider>().register(
                              name: _name.text,
                              email: _email.text,
                              password: _password.text,
                              role: _role,
                              phone: _phone.text,
                              department: _department.text,
                            );
                        if (ok && context.mounted) Navigator.of(context).pop();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _required(String? value) => value == null || value.trim().isEmpty
      ? 'Ce champ est obligatoire.'
      : null;
  String? _emailValidator(String? value) =>
      value == null || !value.contains('@') ? 'Email invalide.' : null;
  String? _passwordValidator(String? value) =>
      value == null || value.length < 6 ? 'Minimum 6 caracteres.' : null;
}
