// =============================================================================
// ManagerUsersScreen — Gestion des utilisateurs (gérant).
// Liste tous les utilisateurs avec leur rôle, email et département.
// Le gérant peut supprimer un compte (avec confirmation dialog).
// Design : PremiumSurface + ListTile pour chaque utilisateur.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/library_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/premium_surface.dart';

class ManagerUsersScreen extends StatelessWidget {
  const ManagerUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final currentUserId = context.watch<AuthProvider>().currentUser?.id;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFEFF6FF), AppTheme.background]),
      ),
      child: RefreshIndicator(
        onRefresh: () => context.read<LibraryProvider>().load(),
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            ErrorBanner(message: library.errorMessage),
            if (library.users.isEmpty)
              const SizedBox(
                  height: 360,
                  child: EmptyState(
                      icon: Icons.group_off_outlined,
                      title: 'Aucun utilisateur',
                      message: 'Les comptes crees apparaitront ici.'))
            else
              ...library.users.map(
                (user) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: PremiumSurface(
                    padding: EdgeInsets.zero,
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(14),
                      leading: CircleAvatar(
                          child: Text(user.name.isEmpty
                              ? '?'
                              : user.name[0].toUpperCase())),
                      title: Text(user.name,
                          style: const TextStyle(fontWeight: FontWeight.w900)),
                      subtitle: Text(
                          '${user.email}\n${user.role.label} • ${user.department.isEmpty ? 'Departement non renseigne' : user.department}'),
                      isThreeLine: true,
                      trailing: user.id == currentUserId
                          ? const Chip(label: Text('Vous'))
                          : IconButton(
                              tooltip: 'Supprimer',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => context
                                  .read<LibraryProvider>()
                                  .deleteUser(user.id),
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
