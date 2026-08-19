// =============================================================================
// ManagerLoansScreen — Gestion des emprunts et réservations (gérant).
// Sections : statistiques, emprunts en cours (avec bouton Retour),
// réservations (filtrables par statut), demandes de prolongation.
// Actions : accepter/rejeter une réservation, retourner un emprunt,
// ajouter une copie, voir le détail du livre.
// SegmentedButton pour filtrer les réservations par statut.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/app_routes.dart';
import '../../core/app_theme.dart';
import '../../models/reservation.dart';
import '../../providers/auth_provider.dart';
import '../../providers/library_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/premium_surface.dart';
import '../../widgets/stat_card.dart';
import '../student/book_detail_screen.dart';

enum ReservationFilter { all, waiting, accepted, rejected, cancelled }

class ManagerLoansScreen extends StatefulWidget {
  const ManagerLoansScreen({super.key});

  @override
  State<ManagerLoansScreen> createState() => _ManagerLoansScreenState();
}

class _ManagerLoansScreenState extends State<ManagerLoansScreen> {
  ReservationFilter _filter = ReservationFilter.waiting;

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final manager = context.watch<AuthProvider>().currentUser;
    final activeLoans = library.loans.where((loan) => loan.isActive).toList();
    final closedLoans = library.loans.where((loan) => !loan.isActive).toList();
    final reservations = _filteredReservations(library);
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFEFF6FF), AppTheme.background]),
      ),
      child: RefreshIndicator(
        onRefresh: () => context
            .read<LibraryProvider>()
            .load(userId: manager?.id, isManager: true),
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            ErrorBanner(message: library.errorMessage),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _StatBox(
                    child: StatCard(
                        title: 'En cours',
                        value: '${activeLoans.length}',
                        icon: Icons.timelapse_rounded,
                        color: AppTheme.warning)),
                _StatBox(
                    child: StatCard(
                        title: 'Aujourd’hui',
                        value: '${library.dueTodayCount}',
                        icon: Icons.today_outlined,
                        color: AppTheme.secondary)),
                _StatBox(
                    child: StatCard(
                        title: 'Retards',
                        value: '${library.overdueCount}',
                        icon: Icons.warning_amber_rounded,
                        color: AppTheme.danger)),
                _StatBox(
                    child: StatCard(
                        title: 'Réservations attente',
                        value: '${library.activeReservationsCount}',
                        icon: Icons.bookmark_added_outlined,
                        color: AppTheme.primary)),
                _StatBox(
                    child: StatCard(
                        title: 'Réservations acceptées',
                        value: '${library.acceptedReservationsCount}',
                        icon: Icons.verified_outlined,
                        color: AppTheme.success)),
                _StatBox(
                    child: StatCard(
                        title: 'Traitées aujourd’hui',
                        value: '${library.reservationsProcessedTodayCount}',
                        icon: Icons.task_alt_rounded,
                        color: AppTheme.secondary)),
                _StatBox(
                    child: StatCard(
                        title: 'Copies à traiter',
                        value:
                            '${library.availableBooksWithWaitingReservationsCount}',
                        icon: Icons.inventory_2_outlined,
                        color: AppTheme.warning)),
              ],
            ),
            const SizedBox(height: 18),
            Text('Emprunts en cours',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            if (activeLoans.isEmpty)
              const EmptyState(
                  icon: Icons.inbox_outlined,
                  title: 'Aucun emprunt actif',
                  message: 'Tout est a jour.')
            else
              ...activeLoans.map(
                (loan) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: PremiumSurface(
                    padding: EdgeInsets.zero,
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(14),
                      leading: CircleAvatar(
                          child: Icon(loan.isOverdue
                              ? Icons.warning_amber_rounded
                              : Icons.menu_book_outlined)),
                      title: Text(loan.bookTitle,
                          style: const TextStyle(fontWeight: FontWeight.w900)),
                      subtitle: Text(
                        '${loan.userName}\nEmprunte le ${DateFormat('dd/MM/yyyy').format(loan.borrowedAt)} • Retour avant ${DateFormat('dd/MM/yyyy').format(loan.dueAt)}${loan.isOverdue ? '\nLivre non retourne a temps' : ''}',
                      ),
                      isThreeLine: true,
                      trailing: FilledButton(
                        onPressed: () =>
                            context.read<LibraryProvider>().returnLoan(loan),
                        child: const Text('Retour'),
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 22),
            Text('Réservations',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SegmentedButton<ReservationFilter>(
                selected: {_filter},
                onSelectionChanged: (values) =>
                    setState(() => _filter = values.first),
                segments: const [
                  ButtonSegment(
                      value: ReservationFilter.all, label: Text('Toutes')),
                  ButtonSegment(
                      value: ReservationFilter.waiting,
                      label: Text('En attente')),
                  ButtonSegment(
                      value: ReservationFilter.accepted,
                      label: Text('Acceptées')),
                  ButtonSegment(
                      value: ReservationFilter.rejected,
                      label: Text('Refusées')),
                  ButtonSegment(
                      value: ReservationFilter.cancelled,
                      label: Text('Annulées')),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (reservations.isEmpty)
              const EmptyState(
                  icon: Icons.bookmark_border_rounded,
                  title: 'Aucune réservation',
                  message: 'Les réservations à traiter apparaitront ici.')
            else
              ...reservations.map((reservation) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Dismissible(
                    key: ValueKey(reservation.id),
                    direction: reservation.status == ReservationStatus.waiting
                        ? DismissDirection.endToStart
                        : DismissDirection.none,
                    confirmDismiss: (_) => _confirmCancelReservation(context),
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
                    onDismissed: (_) =>
                        _cancelReservation(context, reservation),
                    child: _ReservationCard(
                      reservation: reservation,
                      onAccept: reservation.status == ReservationStatus.waiting
                          ? () => _acceptReservation(context, reservation)
                          : null,
                      onReject: reservation.status == ReservationStatus.waiting
                          ? () => _rejectReservation(context, reservation)
                          : null,
                      onCancel: reservation.status == ReservationStatus.waiting
                          ? () async {
                              final confirmed =
                                  await _confirmCancelReservation(context);
                              if (confirmed && context.mounted) {
                                await _cancelReservation(context, reservation);
                              }
                            }
                          : null,
                      onAddCopy: () => _addCopy(context, reservation),
                      onViewBook: () => Navigator.of(context).push(
                        AppRoutes.fade(
                          BookDetailScreen(bookId: reservation.bookId),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            const SizedBox(height: 22),
            Text('Demandes de prolongation',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            if (library.extensionRequests
                .where((request) => request.isPending)
                .isEmpty)
              const Text('Aucune demande en attente.',
                  style: TextStyle(color: AppTheme.muted))
            else
              ...library.extensionRequests
                  .where((request) => request.isPending)
                  .map(
                    (request) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: PremiumSurface(
                        padding: EdgeInsets.zero,
                        child: ListTile(
                          leading: const Icon(Icons.more_time_rounded),
                          title: Text(request.bookTitle,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w900)),
                          subtitle: Text(
                              '${request.userName} demande +${request.days} jours'),
                          trailing: Wrap(
                            spacing: 8,
                            children: [
                              FilledButton(
                                onPressed: () => context
                                    .read<LibraryProvider>()
                                    .resolveExtensionRequest(request,
                                        accepted: true),
                                child: const Text('Accepter'),
                              ),
                              OutlinedButton(
                                onPressed: () => context
                                    .read<LibraryProvider>()
                                    .resolveExtensionRequest(request,
                                        accepted: false),
                                child: const Text('Refuser'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
            const SizedBox(height: 22),
            Text('Historique',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            if (closedLoans.isEmpty)
              const Text('Aucun retour enregistre.',
                  style: TextStyle(color: AppTheme.muted))
            else
              ...closedLoans.map(
                (loan) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: PremiumSurface(
                    padding: EdgeInsets.zero,
                    child: ListTile(
                      leading: const Icon(Icons.history_rounded),
                      title: Text(loan.bookTitle,
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      subtitle: Text(
                          '${loan.userName} • retour le ${DateFormat('dd/MM/yyyy').format(loan.returnedAt!)}'),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Reservation> _filteredReservations(LibraryProvider library) {
    final all = [...library.reservations]
      ..sort((a, b) => b.reservedAt.compareTo(a.reservedAt));
    return switch (_filter) {
      ReservationFilter.all => all,
      ReservationFilter.waiting =>
        all.where((item) => item.status == ReservationStatus.waiting).toList(),
      ReservationFilter.accepted =>
        all.where((item) => item.status == ReservationStatus.accepted).toList(),
      ReservationFilter.rejected =>
        all.where((item) => item.status == ReservationStatus.rejected).toList(),
      ReservationFilter.cancelled => all
          .where((item) => item.status == ReservationStatus.cancelled)
          .toList(),
    };
  }

  Future<void> _acceptReservation(
    BuildContext context,
    Reservation reservation,
  ) async {
    final manager = context.read<AuthProvider>().currentUser!;
    final ok = await context
        .read<LibraryProvider>()
        .acceptReservationAs(reservation, manager);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok
            ? 'Réservation acceptée.'
            : context.read<LibraryProvider>().errorMessage ??
                'Acceptation impossible.'),
      ),
    );
  }

  Future<void> _rejectReservation(
    BuildContext context,
    Reservation reservation,
  ) async {
    final note = await _askRejectReason(context);
    if (note == null || !context.mounted) return;
    final manager = context.read<AuthProvider>().currentUser!;
    final ok = await context.read<LibraryProvider>().rejectReservation(
          reservation,
          manager,
          managerNote: note,
        );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok
            ? 'Réservation refusée.'
            : context.read<LibraryProvider>().errorMessage ??
                'Refus impossible.'),
      ),
    );
  }

  Future<void> _cancelReservation(
    BuildContext context,
    Reservation reservation,
  ) async {
    final manager = context.read<AuthProvider>().currentUser;
    final provider = context.read<LibraryProvider>();
    await provider.removeReservationLocalFirst(
      reservation,
      processedBy: manager,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          provider.errorMessage == null
              ? 'Réservation annulée.'
              : 'Annulation impossible : ${provider.errorMessage}',
        ),
      ),
    );
  }

  Future<void> _addCopy(BuildContext context, Reservation reservation) async {
    final provider = context.read<LibraryProvider>();
    final book = provider.bookById(reservation.bookId);
    if (book == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Livre introuvable.')),
      );
      return;
    }
    final ok = await provider.addAvailableCopy(book);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Une copie disponible a été ajoutée.'
              : provider.errorMessage ?? 'Ajout de copie impossible.',
        ),
      ),
    );
  }

  Future<String?> _askRejectReason(BuildContext context) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Refuser la réservation'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Motif optionnel',
            prefixIcon: Icon(Icons.notes_outlined),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Refuser'),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  Future<bool> _confirmCancelReservation(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Annuler la réservation ?'),
        content: const Text(
            'La réservation restera dans l’historique avec le statut annulée.'),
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
    return confirmed ?? false;
  }
}

class _ReservationCard extends StatelessWidget {
  const _ReservationCard({
    required this.reservation,
    required this.onViewBook,
    this.onAccept,
    this.onReject,
    this.onCancel,
    this.onAddCopy,
  });

  final Reservation reservation;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final VoidCallback? onCancel;
  final VoidCallback? onAddCopy;
  final VoidCallback onViewBook;

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final book = library.bookById(reservation.bookId);
    return PremiumSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(reservation.bookTitle,
                    style: const TextStyle(
                        fontWeight: FontWeight.w900, fontSize: 16)),
              ),
              _ReservationBadge(status: reservation.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${reservation.userName} • ${reservation.userEmail.isEmpty ? 'email non renseigne' : reservation.userEmail}',
            style: const TextStyle(color: AppTheme.muted),
          ),
          const SizedBox(height: 6),
          Text(
            'Code : ${reservation.bookCode.isEmpty ? reservation.bookId : reservation.bookCode} • position ${reservation.queuePosition}',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Réservé le ${DateFormat('dd/MM/yyyy HH:mm').format(reservation.reservedAt)}',
            style: const TextStyle(color: AppTheme.muted),
          ),
          if (book != null) ...[
            const SizedBox(height: 6),
            Text(
              'Disponibilité actuelle : ${book.availableCopies}/${book.totalCopies} copie(s)',
              style: TextStyle(
                color: book.availableCopies > 0
                    ? AppTheme.success
                    : AppTheme.danger,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
          if (reservation.managerNote.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text('Note : ${reservation.managerNote}'),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: onViewBook,
                icon: const Icon(Icons.visibility_outlined),
                label: const Text('Voir livre'),
              ),
              if (onAccept != null)
                FilledButton(
                  onPressed: onAccept,
                  child: const Text('Accepter'),
                ),
              if (book != null &&
                  book.availableCopies <= 0 &&
                  reservation.status == ReservationStatus.waiting)
                FilledButton.tonalIcon(
                  onPressed: onAddCopy,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Ajouter copie'),
                ),
              if (onReject != null)
                OutlinedButton(
                  onPressed: onReject,
                  child: const Text('Refuser'),
                ),
              if (onCancel != null)
                OutlinedButton(
                  onPressed: onCancel,
                  child: const Text('Annuler'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReservationBadge extends StatelessWidget {
  const _ReservationBadge({required this.status});

  final ReservationStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      ReservationStatus.waiting => AppTheme.warning,
      ReservationStatus.accepted => AppTheme.success,
      ReservationStatus.rejected => AppTheme.danger,
      ReservationStatus.cancelled => AppTheme.muted,
      ReservationStatus.expired => AppTheme.ink,
    };
    return Chip(
      label: Text(status.label),
      backgroundColor: color.withValues(alpha: .12),
      labelStyle: TextStyle(color: color, fontWeight: FontWeight.w900),
      side: BorderSide(color: color.withValues(alpha: .24)),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
        width: MediaQuery.sizeOf(context).width > 760 ? 250 : double.infinity,
        child: child);
  }
}
