import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_error_state.dart';
import '../../../../core/widgets/app_loading_state.dart';
import '../../../ride_search/presentation/ride_search_screen.dart';
import '../../../rides/domain/available_ride.dart';
import '../dashboard_ride_provider.dart';

class DashboardAvailableRides extends ConsumerWidget {
  const DashboardAvailableRides({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ridesState = ref.watch(dashboardAvailableRidesProvider);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Trajets disponibles',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.md),
          ridesState.when(
            loading: () => const SizedBox(
              height: 88,
              child: AppLoadingState(message: 'Chargement des trajets…'),
            ),
            error: (error, _) => AppErrorState(
              title: 'Impossible de charger les trajets',
              message: error is AppException
                  ? error.message
                  : 'Une erreur inattendue est survenue.',
              onRetry: () => ref.invalidate(dashboardAvailableRidesProvider),
            ),
            data: (rides) => rides.isEmpty
                ? const AppEmptyState(
                    title: 'Aucun trajet disponible',
                    message:
                        'Les trajets publiés apparaîtront ici lorsqu’ils '
                        'seront disponibles.',
                    icon: Icons.route_outlined,
                  )
                : Column(
                    children: [
                      for (var index = 0; index < rides.length; index++) ...[
                        _AvailableRideTile(ride: rides[index]),
                        if (index < rides.length - 1)
                          const Divider(height: AppSpacing.lg),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _AvailableRideTile extends StatelessWidget {
  const _AvailableRideTile({required this.ride});

  final AvailableRide ride;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => RideDetailsSheet(ride: ride),
      ),
      child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.route_outlined, color: AppColors.primary),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${ride.departure}  →  ${ride.destination}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                '${_formatDate(ride.departureAt)} · '
                '${ride.availableSeats} places disponibles',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.mutedForeground),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          _formatFee(ride.fee),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const Icon(Icons.chevron_right_rounded),
      ],
      ),
    );
  }

  static String _formatDate(DateTime value) {
    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '$day/$month/${value.year} à $hour:$minute';
  }

  static String _formatFee(double fee) {
    if (fee == fee.roundToDouble()) return fee.toStringAsFixed(0);
    return fee.toStringAsFixed(2);
  }
}
