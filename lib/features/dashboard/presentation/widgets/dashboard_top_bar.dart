import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/auth_session.dart';
import '../../../auth/presentation/auth_action_controller.dart';

class DashboardTopBar extends ConsumerWidget {
  const DashboardTopBar({
    super.key,
    required this.session,
    required this.onSignOut,
    required this.onNotifications,
  });

  final AuthSession? session;
  final VoidCallback onSignOut;
  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final identity = session?.user.email ?? session?.user.phone;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_greeting(), style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                identity ?? 'Bienvenue sur Wassalni',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Notifications',
          onPressed: onNotifications,
          icon: const Icon(Icons.notifications_none_rounded),
        ),
        PopupMenuButton<String>(
          tooltip: 'Compte',
          onSelected: (value) {
            if (value == 'account') {
              context.push('/account');
            } else if (value == 'signIn') {
              context.push('/auth');
            } else {
              onSignOut();
            }
          },
          itemBuilder: (context) => [
            if (session == null)
              const PopupMenuItem(value: 'signIn', child: Text('Se connecter'))
            else ...[
              const PopupMenuItem(value: 'account', child: Text('Mon compte')),
              const PopupMenuItem(
                value: 'signOut',
                child: Text('Se déconnecter'),
              ),
            ],
          ],
          child: CircleAvatar(
            backgroundColor: AppColors.lilac,
            foregroundColor: AppColors.lilacForeground,
            child: Text(
              identity == null || identity.isEmpty
                  ? 'W'
                  : identity.characters.first.toUpperCase(),
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        ),
      ],
    );
  }

  static String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Sbah el khir 👋';
    if (hour < 18) return 'Aslema 👋';
    return 'Masa el khir 👋';
  }
}

Future<void> signOutFromDashboard(BuildContext context, WidgetRef ref) async {
  final signedOut = await ref
      .read(authActionControllerProvider.notifier)
      .signOut();
  if (!context.mounted) return;
  if (signedOut) {
    context.go('/auth');
    return;
  }

  final message = ref.read(authActionControllerProvider).message;
  if (message case final value?) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Impossible de fermer la session. Réessayez.'),
      ),
    );
  }
}

String sessionErrorMessage(Object error) => error is AppException
    ? error.message
    : 'La session n’a pas pu être vérifiée.';
