// =============================================================================
// ManagerCategoriesScreen — Gestion des catégories par le gérant.
// CRUD complet : ajouter, modifier, supprimer une catégorie.
// Suppression par Dismissible avec confirmation dialog.
// Vérifie qu'aucun livre n'utilise la catégorie avant suppression.
// Formulaire d'ajout/édition avec validation du nom.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../models/category.dart';
import '../../providers/library_provider.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/premium_surface.dart';

/// Écran de gestion des catégories (CRUD).
/// Validation : impossible de supprimer une catégorie utilisée.
class ManagerCategoriesScreen extends StatefulWidget {
  const ManagerCategoriesScreen({super.key});

  @override
  State<ManagerCategoriesScreen> createState() =>
      _ManagerCategoriesScreenState();
}

class _ManagerCategoriesScreenState extends State<ManagerCategoriesScreen> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  Category? _editing;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          ErrorBanner(message: library.errorMessage),
          PremiumSurface(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                      _editing == null
                          ? 'Ajouter une categorie'
                          : 'Modifier la categorie',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: _controller,
                    label: 'Nom de la categorie',
                    icon: Icons.category_outlined,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Nom obligatoire.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () async {
                      if (!_formKey.currentState!.validate()) return;
                      final editing = _editing;
                      final provider = context.read<LibraryProvider>();
                      final ok = editing == null
                          ? await provider.createCategory(_controller.text)
                          : await provider.updateManagedCategory(
                              editing, _controller.text);
                      if (!mounted) return;
                      if (ok) {
                        _controller.clear();
                        setState(() => _editing = null);
                      }
                    },
                    icon: Icon(_editing == null
                        ? Icons.add_rounded
                        : Icons.save_outlined),
                    label: Text(_editing == null ? 'Ajouter' : 'Enregistrer'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text('Categories',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          if (library.managedCategories.isEmpty)
            const EmptyState(
                icon: Icons.category_outlined,
                title: 'Aucune categorie',
                message: 'Ajoutez une categorie pour organiser les ouvrages.')
          else
            ...library.managedCategories.map(
              (category) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Dismissible(
                  key: ValueKey('category-${category.id}'),
                  direction: DismissDirection.endToStart,
                  confirmDismiss: (_) => _confirmDeleteCategory(category),
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 18),
                    decoration: BoxDecoration(
                      color: AppTheme.danger,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child:
                        const Icon(Icons.delete_outline, color: Colors.white),
                  ),
                  onDismissed: (_) {
                    context
                        .read<LibraryProvider>()
                        .removeCategoryLocalFirst(category);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Categorie supprimée.')),
                    );
                  },
                  child: PremiumSurface(
                    padding: EdgeInsets.zero,
                    child: ListTile(
                      leading: const Icon(Icons.label_outline,
                          color: AppTheme.secondary),
                      title: Text(category.name,
                          style: const TextStyle(fontWeight: FontWeight.w900)),
                      trailing: IconButton(
                        tooltip: 'Modifier',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () {
                          setState(() {
                            _editing = category;
                            _controller.text = category.name;
                          });
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<bool> _confirmDeleteCategory(Category category) async {
    final used = context
        .read<LibraryProvider>()
        .books
        .any((book) => book.category == category.name);
    if (used) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Impossible de supprimer une catégorie utilisée par des livres.'),
        ),
      );
      return false;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la categorie ?'),
        content: Text(
          'La categorie "${category.name}" sera supprimee si aucun livre ne l’utilise.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }
}
