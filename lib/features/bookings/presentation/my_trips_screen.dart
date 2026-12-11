import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../../core/widgets/app_loading_state.dart';
import '../../../core/widgets/app_responsive_layout.dart';
import '../../activity/presentation/activity_providers.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../notifications/presentation/notification_providers.dart';
import '../../rides/domain/available_ride.dart';
import '../../rides/presentation/ride_providers.dart';
import '../domain/ride_reservation.dart';
import 'booking_providers.dart';

class MyTripsScreen extends ConsumerWidget {
  const MyTripsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = ref.watch(authSessionProvider).asData?.value?.user.id;
    if (userId == null) {
      return const AppErrorState(
        title: 'Session indisponible',
        message: 'Reconnectez-vous pour consulter vos trajets.',
      );
    }

    final trips = ref.watch(myTripsProvider(userId));
    final requests = ref.watch(driverRequestsProvider);
    return AppResponsiveContent(
      child: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(myTripsProvider(userId));
          ref.invalidate(driverRequestsProvider);
        },
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          children: [
            Text(
              'Mes trajets publiés',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.md),
            trips.when(
              loading: () => const SizedBox(
                height: 140,
                child: AppLoadingState(message: 'Chargement de vos trajets…'),
              ),
              error: (error, _) => AppErrorState(
                title: 'Trajets indisponibles',
                message: error is AppException
                    ? error.message
                    : error.toString(),
                onRetry: () => ref.invalidate(myTripsProvider(userId)),
              ),
              data: (items) => items.isEmpty
                  ? const AppEmptyState(
                      title: 'Aucun trajet publié',
                      message: 'Les trajets que vous publiez apparaîtront dans cette section.',
                      icon: Icons.directions_car_outlined,
                    )
                  : Column(
                      children: [
                        for (final trip in items) ...[
                          _TripCard(trip: trip),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                      ],
                    ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Demandes reçues',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.md),
            requests.when(
              loading: () => const SizedBox(
                height: 120,
                child: AppLoadingState(message: 'Chargement des demandes…'),
              ),
              error: (error, _) => AppErrorState(
                title: 'Demandes indisponibles',
                message: error is AppException
                    ? error.message
                    : error.toString(),
                onRetry: () => ref.invalidate(driverRequestsProvider),
              ),
              data: (items) => items.isEmpty
                  ? const AppEmptyState(
                      title: 'Aucune demande',
                      message:
                          'Les demandes liées à vos trajets apparaîtront ici.',
                      icon: Icons.inbox_outlined,
                    )
                  : Column(
                      children: [
                        for (final request in items) ...[
                          _DriverRequestCard(request: request),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip});

  final AvailableRide trip;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          const Icon(Icons.route_outlined, color: AppColors.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${trip.departure} → ${trip.destination}'),
                Text(
                  '${_formatDate(trip.departureAt)} · '
                  '${trip.availableSeats}/${trip.totalSeats} places restantes',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _formatDate(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}/'
      '${value.month.toString().padLeft(2, '0')}/${value.year} '
      '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';
}

class _DriverRequestCard extends ConsumerStatefulWidget {
  const _DriverRequestCard({required this.request});

  final DriverReservationRequest request;

  @override
  ConsumerState<_DriverRequestCard> createState() => _DriverRequestCardState();
}

class _DriverRequestCardState extends ConsumerState<_DriverRequestCard> {
  bool _isBusy = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final request = widget.request;
    final pending = request.status == 'en_attente';
    final accepted = request.status == 'acceptee';
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${request.departure} → ${request.destination}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${request.passengerName} · ${request.seats} place(s) · '
            '${_TripCard._formatDate(request.departureAt)}',
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(_statusLabel(request.status)),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(_error!, style: const TextStyle(color: AppColors.destructive)),
          ],
          if (pending) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                OutlinedButton(
                  onPressed: _isBusy ? null : () => _decide('annuler'),
                  child: const Text('Annuler la demande'),
                ),
                FilledButton(
                  onPressed: _isBusy ? null : () => _decide('accepter'),
                  child: _isBusy
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Accepter'),
                ),
              ],
            ),
          ],
          if (accepted)
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                OutlinedButton(
                  onPressed: _isBusy ? null : () => _decide('annuler'),
                  child: const Text('Annuler la réservation'),
                ),
                OutlinedButton.icon(
                  onPressed: _isBusy ? null : _verifyBoarding,
                  icon: const Icon(Icons.verified_outlined),
                  label: const Text('Valider l’embarquement'),
                ),
                if (_isBusy)
                  const Padding(
                    padding: EdgeInsets.all(AppSpacing.sm),
                    child: SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _decide(String decision) async {
    setState(() {
      _isBusy = true;
      _error = null;
    });
    try {
      await ref
          .read(bookingRepositoryProvider)
          .decideReservation(
            reservationId: widget.request.id,
            decision: decision,
          );
      ref.invalidate(driverRequestsProvider);
      ref.invalidate(myTripsProvider);
      ref.invalidate(myReservationsProvider);
      ref.invalidate(notificationsProvider);
      final userId = ref.read(authSessionProvider).asData?.value?.user.id;
      if (userId != null) ref.invalidate(activityProvider(userId));
    } catch (error) {
      if (mounted) setState(() => _error = _errorMessage(error));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _verifyBoarding() async {
    final controller = TextEditingController();
    final secret = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Code d’embarquement'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Code remis par le passager',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Retour'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Vérifier'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (secret == null || secret.isEmpty || !mounted) return;

    setState(() {
      _isBusy = true;
      _error = null;
    });
    try {
      final valid = await ref
          .read(bookingRepositoryProvider)
          .verifyBoarding(reservationId: widget.request.id, secret: secret);
      if (!mounted) return;
      if (valid) {
        ref.invalidate(driverRequestsProvider);
        ref.invalidate(myReservationsProvider);
        ref.invalidate(notificationsProvider);
        final userId = ref.read(authSessionProvider).asData?.value?.user.id;
        if (userId != null) ref.invalidate(activityProvider(userId));
      } else {
        setState(
          () => _error = 'Code invalide, réservation non acceptée ou limite d’essais atteinte.',
        );
      }
    } catch (error) {
      if (mounted) setState(() => _error = _errorMessage(error));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  static String _statusLabel(String status) => switch (status) {
    'en_attente' => 'En attente de votre décision',
    'acceptee' => 'Acceptée',
    'annulee' => 'Annulée',
    'embarquee' => 'Embarquement confirmé',
    _ => status,
  };

  static String _errorMessage(Object error) =>
      error is AppException ? error.message : 'L’opération a échoué.';
}
