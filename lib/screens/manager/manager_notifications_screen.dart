// =============================================================================
// ManagerNotificationsScreen — Gestion des notifications internes (gérant).
// Le gérant peut : envoyer des notifications, marquer comme lues,
// supprimer individuellement (Dismissible), supprimer les lues en masse.
// Formulaire d'envoi avec sélection du type (info, réservation, etc.)
// et message personnalisé destiné à tous les étudiants ou un étudiant.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/library_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/premium_surface.dart';

enum ManagerNotificationFilter { all, unread, activities }

class ManagerNotificationsScreen extends StatefulWidget {
  const ManagerNotificationsScreen({super.key});

  @override
  State<ManagerNotificationsScreen> createState() =>
      _ManagerNotificationsScreenState();
}

class _ManagerNotificationsScreenState
    extends State<ManagerNotificationsScreen> {
  ManagerNotificationFilter _filter = ManagerNotificationFilter.all;

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final manager = context.watch<AuthProvider>().currentUser;
    final notifications = switch (_filter) {
      ManagerNotificationFilter.all => library.notifications,
      ManagerNotificationFilter.unread =>
        library.notifications.where((item) => !item.read).toList(),
      ManagerNotificationFilter.activities => const [],
    };
    final showActivities = _filter == ManagerNotificationFilter.activities;
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => context
            .read<LibraryProvider>()
            .load(userId: manager?.id, isManager: true),
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            ErrorBanner(message: library.errorMessage),
            PremiumSurface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Notifications et activites',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 12),
                  SegmentedButton<ManagerNotificationFilter>(
                    selected: {_filter},
                    onSelectionChanged: (values) =>
                        setState(() => _filter = values.first),
                    segments: const [
                      ButtonSegment(
                          value: ManagerNotificationFilter.all,
                          label: Text('Toutes')),
                      ButtonSegment(
                          value: ManagerNotificationFilter.unread,
                          label: Text('Non lues')),
                      ButtonSegment(
                          value: ManagerNotificationFilter.activities,
                          label: Text('Activites')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => context
                        .read<LibraryProvider>()
                        .deleteReadNotifications(manager?.id, isManager: true),
                    icon: const Icon(Icons.cleaning_services_outlined),
                    label: const Text('Supprimer les lues'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (showActivities)
              _ActivitiesList(library: library)
            else if (notifications.isEmpty)
              const SizedBox(
                height: 360,
                child: EmptyState(
                  icon: Icons.notifications_none_rounded,
                  title: 'Aucune notification',
                  message: 'Les alertes de gestion apparaitront ici.',
                ),
              )
            else
              ...notifications.map(
                (notification) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Dismissible(
                    key: ValueKey(notification.id),
                    direction: DismissDirection.endToStart,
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
                          .removeNotificationLocalFirst(notification.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Notification supprimée.')),
                      );
                    },
                    child: PremiumSurface(
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          notification.read
                              ? Icons.notifications_none_rounded
                              : Icons.notifications_active_rounded,
                          color: notification.read
                              ? AppTheme.muted
                              : AppTheme.secondary,
                        ),
                        title: Text(notification.title,
                            style:
                                const TextStyle(fontWeight: FontWeight.w900)),
                        subtitle: Text(
                          '${notification.message}\n${DateFormat('dd/MM/yyyy HH:mm').format(notification.createdAt)}',
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          tooltip: 'Marquer comme lue',
                          onPressed: notification.read
                              ? null
                              : () => context
                                  .read<LibraryProvider>()
                                  .markNotificationRead(notification),
                          icon: const Icon(Icons.done_all_rounded),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ActivitiesList extends StatelessWidget {
  const _ActivitiesList({required this.library});

  final LibraryProvider library;

  @override
  Widget build(BuildContext context) {
    if (library.activities.isEmpty) {
      return const SizedBox(
        height: 320,
        child: EmptyState(
          icon: Icons.history_rounded,
          title: 'Aucune activite',
          message: 'Les actions importantes apparaitront ici.',
        ),
      );
    }
    return Column(
      children: library.activities
          .map(
            (activity) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: PremiumSurface(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading:
                      const Icon(Icons.bolt_rounded, color: AppTheme.secondary),
                  title: Text(activity.title,
                      style: const TextStyle(fontWeight: FontWeight.w900)),
                  subtitle: Text(
                    '${activity.description}\n${DateFormat('dd/MM/yyyy HH:mm').format(activity.createdAt)}',
                  ),
                  isThreeLine: true,
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}
