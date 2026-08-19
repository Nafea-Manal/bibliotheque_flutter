// =============================================================================
// LoginScreen — Écran de connexion de l'application.
// Utilise Form + TextEditingController + validation.
// Affiche les comptes de démonstration pour faciliter les tests.
// Design : icône Material Design, champs avec icônes, dégradé.
// Utilisé dans app.dart quand l'utilisateur n'est pas connecté.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_routes.dart';
import '../../core/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/error_banner.dart';
import 'register_screen.dart';

/// Écran de connexion avec :
/// - Formulaire avec validation (email, mot de passe)
/// - Comptes de démonstration pré-remplis
/// - Erreur affichée via [ErrorBanner]
/// - Lien vers l'inscription via [RegisterScreen]
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(text: 'etudiant@biblio.ma');
  final _passwordController = TextEditingController(text: '123456');

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: 86,
                      height: 86,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppTheme.primary,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                              color: AppTheme.primary.withValues(alpha: .18),
                              blurRadius: 24,
                              offset: const Offset(0, 14)),
                        ],
                      ),
child: const Icon(Icons.book_rounded,
                           size: 48, color: Colors.white),
                    ),
                    const SizedBox(height: 18),
                    Text('Bibliotheque Pro',
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 8),
                    const Text(
                        'Connectez-vous pour gerer vos emprunts et vos ouvrages.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppTheme.muted)),
                    const SizedBox(height: 28),
                    const Text(
                        'Comptes demo : etudiant@biblio.ma / 123456 ou gerant@biblio.ma / 123456',
                        textAlign: TextAlign.center),
                    const SizedBox(height: 18),
                    ErrorBanner(message: auth.errorMessage),
                    AppTextField(
                      controller: _emailController,
                      label: 'Email',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) =>
                          value == null || !value.contains('@')
                              ? 'Entrez un email valide.'
                              : null,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _passwordController,
                      label: 'Mot de passe',
                      icon: Icons.lock_outline,
                      obscureText: true,
                      validator: (value) => value == null || value.isEmpty
                          ? 'Le mot de passe est obligatoire.'
                          : null,
                    ),
                    const SizedBox(height: 22),
                    AppButton(
                      label: 'Se connecter',
                      icon: Icons.login_rounded,
                      isLoading: auth.isLoading,
                      onPressed: () async {
                        if (!_formKey.currentState!.validate()) return;
                        await context.read<AuthProvider>().login(
                            _emailController.text, _passwordController.text);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () => Navigator.of(context)
                          .push(AppRoutes.fade(const RegisterScreen())),
                      child: const Text('Creer un compte'),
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
}
