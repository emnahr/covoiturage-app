import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_error_state.dart';
import '../../../../core/widgets/app_loading_state.dart';
import '../../../bookings/presentation/booking_providers.dart';

class DashboardReservationsPreview extends ConsumerWidget {
  const DashboardReservationsPreview({super.key, required this.onViewAll});

  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reservations = ref.watch(myReservationsProvider);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Mes réservations',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              TextButton(onPressed: onViewAll, child: const Text('Tout voir')),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          reservations.when(
            loading: () => const SizedBox(
              height: 72,
              child: AppLoadingState(message: 'Chargement…'),
            ),
            error: (error, _) => AppErrorState(
              title: 'Réservations indisponibles',
              message: error.toString(),
              onRetry: () => ref.invalidate(myReservationsProvider),
            ),
            data: (items) => items.isEmpty
                ? const AppEmptyState(
                    title: 'Aucune réservation',
                    message: 'Vos demandes apparaîtront ici.',
                    icon: Icons.event_busy_outlined,
                  )
                : Column(
                    children: [
                      for (final reservation in items.take(3))
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(
                            Icons.route_outlined,
                            color: AppColors.primary,
                          ),
                          title: Text(
                            '${reservation.departure} → ${reservation.destination}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(_status(reservation.status)),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  static String _status(String status) => switch (status) {
    'en_attente' => 'En attente',
    'acceptee' => 'Acceptée',
    'annulee' => 'Annulée',
    'embarquee' => 'Embarquement confirmé',
    _ => status,
  };
}
