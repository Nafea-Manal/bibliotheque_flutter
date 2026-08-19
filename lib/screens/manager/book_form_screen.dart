// =============================================================================
// BookFormScreen — Formulaire d'ajout/édition d'un livre (gérant).
// Utilise le même écran pour créer et modifier (mode "isEdit").
// Champs : code, titre, auteur, catégorie, langue, pages, année,
// copies totales/disponibles, statut, description.
// Validation : années (1400-2027), copies disponibles ≤ total.
// Design responsive : Wrap avec _FieldBox pour l'adaptation à la largeur.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/book.dart';
import '../../providers/library_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/premium_surface.dart';

/// Formulaire d'ajout (createBook) ou modification (saveBook) d'un livre.
/// Mode édition déclenché si [book] est fourni.
class BookFormScreen extends StatefulWidget {
  const BookFormScreen({super.key, this.book});

  final Book? book;

  @override
  State<BookFormScreen> createState() => _BookFormScreenState();
}

class _BookFormScreenState extends State<BookFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _code;
  late final TextEditingController _title;
  late final TextEditingController _author;
  late final TextEditingController _category;
  late final TextEditingController _description;
  late final TextEditingController _language;
  late final TextEditingController _pages;
  late final TextEditingController _year;
  late final TextEditingController _totalCopies;
  late final TextEditingController _availableCopies;
  late BookStatus _status;

  @override
  void initState() {
    super.initState();
    final book = widget.book;
    _code = TextEditingController(text: book?.code ?? '');
    _title = TextEditingController(text: book?.title ?? '');
    _author = TextEditingController(text: book?.author ?? '');
    _category = TextEditingController(text: book?.category ?? '');
    _description = TextEditingController(text: book?.description ?? '');
    _language = TextEditingController(text: book?.language ?? 'Francais');
    _pages = TextEditingController(
        text: '${book?.pages == 0 ? 220 : book?.pages ?? 220}');
    _year = TextEditingController(
        text:
            '${book?.publicationYear == 0 ? DateTime.now().year : book?.publicationYear ?? DateTime.now().year}');
    _totalCopies = TextEditingController(text: '${book?.totalCopies ?? 3}');
    _availableCopies =
        TextEditingController(text: '${book?.availableCopies ?? 3}');
    _status = book?.status ?? BookStatus.available;
  }

  @override
  void dispose() {
    _code.dispose();
    _title.dispose();
    _author.dispose();
    _category.dispose();
    _description.dispose();
    _language.dispose();
    _pages.dispose();
    _year.dispose();
    _totalCopies.dispose();
    _availableCopies.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final isEdit = widget.book != null;
    return Scaffold(
      appBar: AppBar(
          title: Text(isEdit ? 'Modifier un ouvrage' : 'Ajouter un ouvrage')),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primary.withValues(alpha: .06),
              Theme.of(context).scaffoldBackgroundColor,
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: PremiumSurface(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ErrorBanner(message: library.errorMessage),
                      Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        children: [
                          _FieldBox(
                            child: AppTextField(
                              controller: _code,
                              label: 'Code ouvrage (auto si vide)',
                              icon: Icons.qr_code_rounded,
                            ),
                          ),
                          _FieldBox(
                            child: AppTextField(
                              controller: _title,
                              label: 'Titre',
                              icon: Icons.title,
                              validator: _required,
                            ),
                          ),
                          _FieldBox(
                            child: AppTextField(
                              controller: _author,
                              label: 'Auteur',
                              icon: Icons.person_outline,
                              validator: _required,
                            ),
                          ),
                          _FieldBox(
                            child: AppTextField(
                              controller: _category,
                              label: 'Categorie',
                              icon: Icons.category_outlined,
                              validator: _required,
                            ),
                          ),
                          _FieldBox(
                            child: AppTextField(
                              controller: _language,
                              label: 'Langue',
                              icon: Icons.language_rounded,
                              validator: _required,
                            ),
                          ),
                          _FieldBox(
                            child: AppTextField(
                              controller: _pages,
                              label: 'Nombre de pages',
                              icon: Icons.article_outlined,
                              keyboardType: TextInputType.number,
                              validator: _positiveInt,
                            ),
                          ),
                          _FieldBox(
                            child: AppTextField(
                              controller: _year,
                              label: 'Annee de publication',
                              icon: Icons.calendar_today_outlined,
                              keyboardType: TextInputType.number,
                              validator: _yearValidator,
                            ),
                          ),
                          _FieldBox(
                            child: AppTextField(
                              controller: _totalCopies,
                              label: 'Copies totales',
                              icon: Icons.inventory_2_outlined,
                              keyboardType: TextInputType.number,
                              validator: _positiveInt,
                            ),
                          ),
                          _FieldBox(
                            child: AppTextField(
                              controller: _availableCopies,
                              label: 'Copies disponibles',
                              icon: Icons.check_circle_outline,
                              keyboardType: TextInputType.number,
                              validator: _availableCopiesValidator,
                            ),
                          ),
                          _FieldBox(
                            child: DropdownButtonFormField<BookStatus>(
                              initialValue: _status,
                              decoration: const InputDecoration(
                                labelText: 'Statut',
                                prefixIcon: Icon(Icons.flag_outlined),
                              ),
                              items: BookStatus.values
                                  .map(
                                    (status) => DropdownMenuItem(
                                      value: status,
                                      child: Text(status.label),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _status = value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _description,
                        label: 'Description',
                        icon: Icons.description_outlined,
                        maxLines: 5,
                        validator: _required,
                      ),
                      const SizedBox(height: 22),
                      AppButton(
                        label: isEdit
                            ? 'Enregistrer les modifications'
                            : 'Ajouter le livre',
                        icon: Icons.save_outlined,
                        isLoading: library.isLoading,
                        onPressed: () => _submit(context, isEdit),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit(BuildContext context, bool isEdit) async {
    if (!_formKey.currentState!.validate()) return;
    final totalCopies = int.parse(_totalCopies.text.trim());
    final availableCopies = _status == BookStatus.available
        ? int.parse(_availableCopies.text.trim())
        : 0;
    final existing = widget.book;
    final book = Book(
      id: existing?.id ?? '',
      code: _code.text.trim(),
      title: _title.text.trim(),
      author: _author.text.trim(),
      category: _category.text.trim(),
      categoryId: existing?.categoryId ?? '',
      description: _description.text.trim(),
      language: _language.text.trim(),
      pages: int.parse(_pages.text.trim()),
      publicationYear: int.parse(_year.text.trim()),
      totalCopies: totalCopies,
      availableCopies: availableCopies,
      createdAt: existing?.createdAt,
      updatedAt: DateTime.now(),
      borrowedByUserId:
          _status == BookStatus.borrowed || _status == BookStatus.overdue
              ? existing?.borrowedByUserId ?? 'manual-manager'
              : null,
      reservedByUserId: _status == BookStatus.reserved
          ? existing?.reservedByUserId ?? 'manual-reservation'
          : null,
      likes: existing?.likes ?? 0,
      dislikes: existing?.dislikes ?? 0,
    );
    final provider = context.read<LibraryProvider>();
    final ok = isEdit
        ? await provider.saveBook(book)
        : await provider.createBook(
            code: book.code,
            title: book.title,
            author: book.author,
            category: book.category,
            description: book.description,
            language: book.language,
            pages: book.pages,
            publicationYear: book.publicationYear,
            totalCopies: book.totalCopies,
            availableCopies: book.availableCopies,
            status: _status,
          );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok
            ? (isEdit ? 'Livre modifie.' : 'Livre ajoute.')
            : provider.errorMessage ?? 'Operation impossible.'),
      ),
    );
    if (ok) Navigator.pop(context);
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Champ obligatoire.' : null;

  String? _positiveInt(String? value) {
    final number = int.tryParse(value?.trim() ?? '');
    if (number == null || number <= 0) return 'Nombre positif requis.';
    return null;
  }

  String? _yearValidator(String? value) {
    final year = int.tryParse(value?.trim() ?? '');
    final maxYear = DateTime.now().year + 1;
    if (year == null || year < 1400 || year > maxYear) {
      return 'Annee entre 1400 et $maxYear.';
    }
    return null;
  }

  String? _availableCopiesValidator(String? value) {
    final available = int.tryParse(value?.trim() ?? '');
    final total = int.tryParse(_totalCopies.text.trim());
    if (available == null || available < 0) return 'Nombre valide requis.';
    if (total != null && available > total) {
      return 'Disponibles <= copies totales.';
    }
    return null;
  }
}

class _FieldBox extends StatelessWidget {
  const _FieldBox({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.sizeOf(context).width > 720 ? 340 : double.infinity,
      child: child,
    );
  }
}
