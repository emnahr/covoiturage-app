import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../../core/widgets/app_loading_state.dart';
import '../../../core/widgets/app_responsive_layout.dart';
import '../../auth/presentation/auth_providers.dart';
import '../domain/activity_item.dart';
import 'activity_providers.dart';

enum _ActivityFilter { all, upcoming, past }

class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  _ActivityFilter _filter = _ActivityFilter.all;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authSessionProvider);
    return AppResponsiveContent(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: session.when(
          loading: () => const AppLoadingState(message: 'Chargement…'),
          error: (error, _) => AppErrorState(
            title: 'Activité indisponible',
            message: error.toString(),
            onRetry: () => ref.invalidate(authSessionProvider),
          ),
          data: (value) {
            if (value == null) {
              return const AppErrorState(
                title: 'Session introuvable',
                message: 'Reconnectez-vous pour consulter votre activité.',
              );
            }
            final activity = ref.watch(activityProvider(value.user.id));
            return activity.when(
              loading: () =>
                  const AppLoadingState(message: 'Chargement de l’activité…'),
              error: (error, _) => AppErrorState(
                title: 'Activité indisponible',
                message: error.toString(),
                onRetry: () => ref.invalidate(activityProvider(value.user.id)),
              ),
              data: (items) => _buildActivity(context, items),
            );
          },
        ),
      ),
    );
  }

  Widget _buildActivity(BuildContext context, List<ActivityItem> items) {
    final filtered = items
        .where((item) {
          return switch (_filter) {
            _ActivityFilter.all => true,
            _ActivityFilter.upcoming => item.isUpcoming,
            _ActivityFilter.past => !item.isUpcoming,
          };
        })
        .toList(growable: false);

    return ListView(
      children: [
        Text(
          'Activité et historique',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.md),
        SegmentedButton<_ActivityFilter>(
          segments: const [
            ButtonSegment(value: _ActivityFilter.all, label: Text('Tout')),
            ButtonSegment(
              value: _ActivityFilter.upcoming,
              label: Text('À venir'),
            ),
            ButtonSegment(value: _ActivityFilter.past, label: Text('Passés')),
          ],
          selected: {_filter},
          onSelectionChanged: (selection) =>
              setState(() => _filter = selection.first),
        ),
        const SizedBox(height: AppSpacing.md),
        if (filtered.isEmpty)
          AppCard(
            child: AppEmptyState(
              title: _filter == _ActivityFilter.upcoming
                  ? 'Aucune activité à venir'
                  : 'Aucune activité',
              message: 'Vos réservations et trajets publiés apparaîtront ici.',
              icon: Icons.history_rounded,
            ),
          )
        else
          for (final item in filtered) ...[
            _ActivityCard(item: item),
            const SizedBox(height: AppSpacing.sm),
          ],
      ],
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.item});

  final ActivityItem item;

  @override
  Widget build(BuildContext context) {
    final isDriver = item.kind == ActivityKind.driverTrip;
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isDriver ? Icons.directions_car_outlined : Icons.event_available,
            color: AppColors.primary,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item.departure} → ${item.destination}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  '${isDriver ? 'Trajet publié' : 'Réservation'} · '
                  '${_formatDate(item.departureAt)}',
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  '${_status(item.status)} · ${item.seats} place(s) · '
                  '${item.fee.toStringAsFixed(2)} de frais',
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
    'actif' => 'Actif',
    _ => status,
  };

  static String _formatDate(DateTime value) {
    final local = value.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/${local.year} à $hour:$minute';
  }
}
