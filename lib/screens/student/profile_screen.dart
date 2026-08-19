// =============================================================================
// ProfileScreen — Profil étudiant avec :
// - Édition du profil (nom, téléphone, département)
// - Liste des emprunts en cours avec leur statut
// - Section des livres favoris
// - Historique des réservations
// - Bouton de déconnexion et bascule de thème
// Utilise FutureBuilder pour le chargement asynchrone.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../controllers/theme_controller.dart';
import '../../core/app_routes.dart';
import '../../core/app_theme.dart';
import '../../models/app_user.dart';
import '../../models/reservation.dart';
import '../../providers/auth_provider.dart';
import '../../providers/library_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/premium_surface.dart';
import 'book_detail_screen.dart';

/// Profil étudiant avec modification et historique.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _department;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser!;
    _name = TextEditingController(text: user.name);
    _phone = TextEditingController(text: user.phone);
    _department = TextEditingController(text: user.department);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _department.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final library = context.watch<LibraryProvider>();
    final user = auth.currentUser!;
    final loans = library.loansForUser(user.id);
    final userReservations = library.reservationsForUser(user.id);
    final dueSoonLoans = loans.where((loan) {
      final days = loan.dueAt.difference(DateTime.now()).inDays;
      return loan.isActive && days >= 0 && days <= 3;
    }).toList();
    final favoriteBooks = library.favoriteBooks();
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.06),
                Theme.of(context).scaffoldBackgroundColor,
              ]),
        ),
        child: RefreshIndicator(
          onRefresh: () =>
              context.read<LibraryProvider>().load(userId: user.id),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              PremiumSurface(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 34,
                      backgroundColor: AppTheme.primary,
                      child: Text(
                          user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w900)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user.name,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w900)),
                          const SizedBox(height: 4),
                          Text(user.email,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AppTheme.muted)),
                          const SizedBox(height: 8),
                          Chip(
                              label: Text(user.role.label),
                              avatar: const Icon(Icons.verified_user_outlined,
                                  size: 18)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text('Preferences',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              PremiumSurface(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Row(
                  children: [
                    Icon(
                      context.watch<ThemeController>().isDark
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_rounded,
                      color: context.watch<ThemeController>().isDark
                          ? Theme.of(context).colorScheme.primary
                          : const Color(0xFFF59E0B),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        context.watch<ThemeController>().isDark
                            ? 'Mode sombre'
                            : 'Mode clair',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    Switch.adaptive(
                      value: context.watch<ThemeController>().isDark,
                      onChanged: (_) =>
                          context.read<ThemeController>().toggle(),
                      activeTrackColor: Theme.of(context).colorScheme.primary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text('Modifier mes informations',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              PremiumSurface(
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      AppTextField(
                          controller: _name,
                          label: 'Nom complet',
                          icon: Icons.person_outline,
                          validator: _required),
                      const SizedBox(height: 12),
                      AppTextField(
                          controller: _phone,
                          label: 'Telephone',
                          icon: Icons.phone_outlined),
                      const SizedBox(height: 12),
                      AppTextField(
                          controller: _department,
                          label: 'Filiere / Departement',
                          icon: Icons.school_outlined),
                      const SizedBox(height: 16),
                      AppButton(
                        label: 'Enregistrer',
                        icon: Icons.save_outlined,
                        isLoading: auth.isLoading,
                        onPressed: () {
                          if (!_formKey.currentState!.validate()) return;
                          context.read<AuthProvider>().updateProfile(
                                user.copyWith(
                                    name: _name.text.trim(),
                                    phone: _phone.text.trim(),
                                    department: _department.text.trim()),
                              );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 26),
              Text('Mes livres favoris',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              if (favoriteBooks.isEmpty)
                const EmptyState(
                    icon: Icons.favorite_border_rounded,
                    title: 'Aucun favori',
                    message:
                        'Ajoutez des favoris depuis le detail d’un ouvrage.')
              else
                ...favoriteBooks.map(
                  (book) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Dismissible(
                      key: ValueKey('favorite-${book.id}'),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 18),
                        decoration: BoxDecoration(
                          color: AppTheme.danger,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: const Icon(Icons.delete_outline,
                            color: Colors.white),
                      ),
                      onDismissed: (_) {
                        context
                            .read<LibraryProvider>()
                            .removeFavoriteLocalFirst(user.id, book.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content:
                                  Text('${book.title} retire des favoris.')),
                        );
                      },
                      child: PremiumSurface(
                        padding: EdgeInsets.zero,
                        child: ListTile(
                          leading: const Icon(Icons.favorite_rounded,
                              color: AppTheme.danger),
                          title: Text(book.title,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w900)),
                          subtitle: Text(book.author),
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 26),
              Text('Mes réservations',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              if (userReservations.isEmpty)
                const EmptyState(
                    icon: Icons.bookmark_border_rounded,
                    title: 'Aucune réservation',
                    message: 'Vos réservations apparaîtront ici.')
              else
                ...userReservations.map(
                  (reservation) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: PremiumSurface(
                      padding: EdgeInsets.zero,
                      child: ListTile(
                        leading: Icon(Icons.bookmark_added_outlined,
                            color: _statusColor(reservation.status)),
                        title: Text(reservation.bookTitle,
                            style:
                                const TextStyle(fontWeight: FontWeight.w900)),
                        subtitle: Text(
                          '${reservation.bookCode.isEmpty ? reservation.bookId : reservation.bookCode}\n'
                          'Réservé le ${DateFormat('dd/MM/yyyy').format(reservation.reservedAt)} • position ${reservation.queuePosition}\n'
                          '${reservation.managerNote.isEmpty ? '' : 'Note : ${reservation.managerNote}'}',
                        ),
                        isThreeLine: true,
                        trailing:
                            reservation.status == ReservationStatus.waiting
                                ? OutlinedButton(
                                    onPressed: () => _confirmCancelReservation(
                                        context, reservation),
                                    child: const Text('Annuler'),
                                  )
                                : Chip(
                                    label: Text(reservation.status.label),
                                    backgroundColor:
                                        _statusColor(reservation.status)
                                            .withValues(alpha: .12),
                                  ),
                        onTap: () {
                          Navigator.of(context).push(AppRoutes.fade(
                            BookDetailScreen(bookId: reservation.bookId),
                          ));
                        },
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 26),
              Text('Retours proches',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              if (dueSoonLoans.isEmpty)
                const EmptyState(
                    icon: Icons.event_available_outlined,
                    title: 'Aucun retour proche',
                    message: 'Vous n’avez pas de retour urgent.')
              else
                ...dueSoonLoans.map(
                  (loan) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: PremiumSurface(
                      padding: EdgeInsets.zero,
                      child: ListTile(
                        leading: const Icon(Icons.warning_amber_rounded,
                            color: AppTheme.warning),
                        title: Text(loan.bookTitle,
                            style:
                                const TextStyle(fontWeight: FontWeight.w900)),
                        subtitle: Text(
                            'À retourner bientôt : ${DateFormat('dd/MM/yyyy').format(loan.dueAt)}'),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 26),
              Text('Historique des activites',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              if (loans.isEmpty)
                const EmptyState(
                    icon: Icons.history_rounded,
                    title: 'Historique vide',
                    message: 'Vos emprunts apparaitront ici.')
              else
                ...loans.map(
                  (loan) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: PremiumSurface(
                      padding: EdgeInsets.zero,
                      child: ListTile(
                        leading: Icon(loan.isActive
                            ? Icons.timelapse_rounded
                            : Icons.assignment_turned_in_outlined),
                        title: Text(loan.bookTitle,
                            style:
                                const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text(
                          loan.isActive
                              ? 'Emprunte le ${DateFormat('dd/MM/yyyy').format(loan.borrowedAt)}\nA retourner avant ${DateFormat('dd/MM/yyyy').format(loan.dueAt)}${loan.isOverdue ? '\nLivre non retourne a temps' : ''}'
                              : 'Retourne le ${DateFormat('dd/MM/yyyy').format(loan.returnedAt!)}',
                        ),
                        isThreeLine: loan.isActive,
                        trailing: loan.isActive
                            ? FilledButton.tonalIcon(
                                onPressed: library
                                        .hasPendingExtensionRequest(loan.id)
                                    ? null
                                    : () async {
                                        final ok = await context
                                            .read<LibraryProvider>()
                                            .requestExtension(loan, user);
                                        if (!context.mounted) return;
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(ok
                                                ? 'Demande de prolongation envoyee.'
                                                : context
                                                        .read<LibraryProvider>()
                                                        .errorMessage ??
                                                    'Demande impossible.'),
                                          ),
                                        );
                                      },
                                icon: const Icon(Icons.more_time_rounded),
                                label: Text(
                                  library.hasPendingExtensionRequest(loan.id)
                                      ? 'En attente'
                                      : '+7 jours',
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String? _required(String? value) => value == null || value.trim().isEmpty
      ? 'Ce champ est obligatoire.'
      : null;

  Future<void> _confirmCancelReservation(
    BuildContext context,
    Reservation reservation,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Annuler la réservation ?'),
        content:
            Text('La réservation de "${reservation.bookTitle}" sera annulée.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Garder'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final ok =
        await context.read<LibraryProvider>().cancelReservation(reservation);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok
            ? 'Réservation annulée.'
            : context.read<LibraryProvider>().errorMessage ??
                'Annulation impossible.'),
      ),
    );
  }

  Color _statusColor(ReservationStatus status) {
    return switch (status) {
      ReservationStatus.waiting => AppTheme.warning,
      ReservationStatus.accepted => AppTheme.success,
      ReservationStatus.rejected => AppTheme.danger,
      ReservationStatus.cancelled => AppTheme.muted,
      ReservationStatus.expired => AppTheme.ink,
    };
  }
}
