import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_avatar.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../../core/widgets/app_loading_state.dart';
import '../../../core/widgets/app_responsive_layout.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../rides/domain/available_ride.dart';
import '../../rides/presentation/ride_providers.dart';
import '../domain/ride_reservation.dart';
import 'booking_providers.dart';
import 'driver_request_sheet.dart';

class MyReservationsScreen extends ConsumerWidget {
  const MyReservationsScreen({
    super.key,
    this.initialTab = 0,
    this.highlightedReservationId,
  });

  final int initialTab;
  final String? highlightedReservationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppResponsiveContent(
      child: DefaultTabController(
        length: 2,
        initialIndex: initialTab,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Mes réservations',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Actualiser',
                    onPressed: () {
                      ref.invalidate(myReservationsProvider);
                      ref.invalidate(driverRequestsProvider);
                      final userId =
                          ref.read(authSessionProvider).asData?.value?.user.id;
                      if (userId != null) ref.invalidate(myTripsProvider(userId));
                    },
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
              const TabBar(
                tabs: [
                  Tab(text: 'Passager'),
                  Tab(text: 'Conducteur'),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: TabBarView(
                  children: [
                    _PassengerTab(highlightedId: highlightedReservationId),
                    const _DriverTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PassengerTab extends ConsumerWidget {
  const _PassengerTab({this.highlightedId});

  final String? highlightedId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reservations = ref.watch(myReservationsProvider);
    return reservations.when(
      loading: () =>
          const AppLoadingState(message: 'Chargement des réservations…'),
      error: (error, _) => AppErrorState(
        title: 'Réservations indisponibles',
        message: error is AppException ? error.message : error.toString(),
        onRetry: () => ref.invalidate(myReservationsProvider),
      ),
      data: (loaded) {
        final items = [...loaded]
          ..sort((a, b) {
            if (a.id == highlightedId) return -1;
            if (b.id == highlightedId) return 1;
            return 0;
          });
        if (items.isEmpty) {
          return const AppEmptyState(
            title: 'Aucune réservation',
            message: 'Les trajets que vous réservez apparaîtront ici.',
            icon: Icons.event_busy_outlined,
          );
        }
        return ListView.separated(
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) => _ReservationCard(
            reservation: items[index],
            highlighted: items[index].id == highlightedId,
          ),
        );
      },
    );
  }
}

class _DriverTab extends ConsumerWidget {
  const _DriverTab();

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

    return trips.when(
      loading: () => const AppLoadingState(message: 'Chargement de vos trajets…'),
      error: (error, _) => AppErrorState(
        title: 'Trajets indisponibles',
        message: error is AppException ? error.message : error.toString(),
        onRetry: () => ref.invalidate(myTripsProvider(userId)),
      ),
      data: (tripItems) {
        if (tripItems.isEmpty) {
          return const AppEmptyState(
            title: 'Aucun trajet publié',
            message: 'Les trajets que vous publiez et leurs réservations '
                'apparaîtront ici.',
            icon: Icons.directions_car_outlined,
          );
        }
        if (requests.hasError) {
          final error = requests.error!;
          return AppErrorState(
            title: 'Demandes indisponibles',
            message: error is AppException ? error.message : error.toString(),
            onRetry: () => ref.invalidate(driverRequestsProvider),
          );
        }
        final all = requests.asData?.value ?? const <DriverReservationRequest>[];
        return ListView.separated(
          itemCount: tripItems.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final trip = tripItems[index];
            return _DriverTripCard(
              trip: trip,
              requests: all.where((r) => r.tripId == trip.id).toList(),
              loadingRequests: requests.isLoading,
            );
          },
        );
      },
    );
  }
}

class _DriverTripCard extends ConsumerWidget {
  const _DriverTripCard({
    required this.trip,
    required this.requests,
    required this.loadingRequests,
  });

  final AvailableRide trip;
  final List<DriverReservationRequest> requests;
  final bool loadingRequests;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.directions_car_outlined, color: AppColors.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  '${trip.departure} → ${trip.destination}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${_formatDate(trip.departureAt)} · '
            '${trip.availableSeats}/${trip.totalSeats} places restantes · '
            '${trip.fee.toStringAsFixed(2)} par place',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const Divider(height: AppSpacing.lg),
          if (loadingRequests && requests.isEmpty)
            const Text('Chargement des réservations…')
          else if (requests.isEmpty)
            Text(
              'Aucune réservation sur ce trajet pour le moment.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.mutedForeground,
              ),
            )
          else
            for (final request in requests)
              _DriverRequestRow(request: request),
        ],
      ),
    );
  }
}

class _DriverRequestRow extends ConsumerWidget {
  const _DriverRequestRow({required this.request});

  final DriverReservationRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (label, hint) = switch (request.status) {
      'en_attente' => ('À traiter', 'Appuyez pour accepter ou refuser'),
      'acceptee' => ('Acceptée', 'Appuyez pour valider l’embarquement'),
      'embarquee' => ('Passager embarqué', null),
      'annulee' => ('Refusée / annulée', null),
      _ => (request.status, null),
    };
    return InkWell(
      onTap: () => openDriverRequestSheet(context, ref, request.id),
      borderRadius: BorderRadius.circular(AppRadii.medium),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            AppAvatar(name: request.passengerName, size: 40),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${request.passengerName} · ${request.seats} place(s)',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    hint == null ? label : '$label · $hint',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: hint == null
                          ? AppColors.mutedForeground
                          : AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}

class _ReservationCard extends StatelessWidget {
  const _ReservationCard({
    required this.reservation,
    this.highlighted = false,
  });

  final RideReservation reservation;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      selected: highlighted,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.confirmation_number_outlined,
            color: AppColors.primary,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${reservation.departure} → ${reservation.destination}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${_formatDate(reservation.departureAt)} · '
                  '${reservation.seats} place(s) · '
                  '${reservation.fee.toStringAsFixed(2)} par place',
                ),
                const SizedBox(height: AppSpacing.sm),
                _StatusChip(status: reservation.status),
                if (reservation.status == 'acceptee') ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Votre code d’embarquement est dans vos notifications : '
                    'montrez-le au conducteur.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final label = switch (status) {
      'en_attente' => 'En attente',
      'acceptee' => 'Acceptée',
      'annulee' => 'Refusée / annulée',
      'embarquee' => 'Embarquement validé',
      _ => status,
    };
    return Chip(label: Text(label), visualDensity: VisualDensity.compact);
  }
}

String _formatDate(DateTime value) =>
    '${value.day.toString().padLeft(2, '0')}/'
    '${value.month.toString().padLeft(2, '0')}/${value.year} '
    '${value.hour.toString().padLeft(2, '0')}:'
    '${value.minute.toString().padLeft(2, '0')}';
