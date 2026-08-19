// =============================================================================
// NotificationsScreen — Liste des notifications internes de l'étudiant.
// Chaque notification peut être :
// - Marquée comme lue (bouton done_all)
// - Supprimée par glissement (Dismissible)
// - Identifiée comme lue/non lue (Chip "Non lu")
// Affichage avec icône, titre, message et date formatée.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../providers/library_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/premium_surface.dart';

/// Écran de notifications étudiant.
/// Utilise [Dismissible] pour la suppression par glissement.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = context.watch<LibraryProvider>().notifications;
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          if (notifications.isEmpty)
            const SizedBox(
              height: 360,
              child: EmptyState(
                icon: Icons.notifications_none_rounded,
                title: 'Aucune notification',
                message: 'Vos alertes internes apparaitront ici.',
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
                        borderRadius: BorderRadius.circular(22)),
                    child:
                        const Icon(Icons.delete_outline, color: Colors.white),
                  ),
                  onDismissed: (_) {
                    context
                        .read<LibraryProvider>()
                        .removeNotificationLocalFirst(notification.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Notification supprimée.')),
                    );
                  },
                  child: PremiumSurface(
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: notification.read
                              ? AppTheme.muted.withValues(alpha: .12)
                              : AppTheme.secondary.withValues(alpha: .12),
                          child: Icon(
                              notification.read
                                  ? Icons.notifications_none_rounded
                                  : Icons.notifications_active_outlined,
                              color: notification.read
                                  ? AppTheme.muted
                                  : AppTheme.secondary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                      child: Text(notification.title,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w900))),
                                  if (!notification.read)
                                    const Chip(label: Text('Non lu')),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(notification.message,
                                  style:
                                      const TextStyle(color: AppTheme.muted)),
                              const SizedBox(height: 6),
                              Text(
                                DateFormat('dd/MM/yyyy HH:mm')
                                    .format(notification.createdAt),
                                style: const TextStyle(
                                    fontSize: 12, color: AppTheme.muted),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Marquer comme lue',
                          onPressed: notification.read
                              ? null
                              : () => context
                                  .read<LibraryProvider>()
                                  .markNotificationRead(notification),
                          icon: const Icon(Icons.done_all_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
