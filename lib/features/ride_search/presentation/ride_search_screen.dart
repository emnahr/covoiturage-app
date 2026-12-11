import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../../core/widgets/app_loading_state.dart';
import '../../../core/widgets/app_responsive_layout.dart';
import '../../activity/presentation/activity_providers.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../bookings/presentation/booking_providers.dart';
import '../../dashboard/presentation/dashboard_ride_provider.dart';
import '../../rides/domain/available_ride.dart';
import '../../rides/presentation/ride_providers.dart';

class RideSearchScreen extends ConsumerStatefulWidget {
  const RideSearchScreen({super.key});

  @override
  ConsumerState<RideSearchScreen> createState() => _RideSearchScreenState();
}

class _RideSearchScreenState extends ConsumerState<RideSearchScreen> {
  final _formKey = GlobalKey<FormState>();
  final _departureController = TextEditingController();
  final _destinationController = TextEditingController();
  DateTime? _date;
  List<AvailableRide>? _results;
  Object? _error;
  bool _isSearching = false;

  @override
  void dispose() {
    _departureController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppResponsiveContent(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Trouver un trajet',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _departureController,
                      decoration: const InputDecoration(
                        labelText: 'Départ',
                        hintText: 'Ex : Sousse',
                        prefixIcon: Icon(Icons.trip_origin_rounded),
                      ),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextFormField(
                      controller: _destinationController,
                      decoration: const InputDecoration(
                        labelText: 'Destination',
                        hintText: 'Ex : Tunis',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                      textInputAction: TextInputAction.search,
                      onFieldSubmitted: (_) => _search(),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isSearching ? null : _selectDate,
                            icon: const Icon(Icons.calendar_today_outlined),
                            label: Text(
                              _date == null
                                  ? 'Toutes les dates'
                                  : _formatDate(_date!),
                            ),
                          ),
                        ),
                        if (_date != null)
                          IconButton(
                            tooltip: 'Effacer la date',
                            onPressed: () => setState(() => _date = null),
                            icon: const Icon(Icons.close_rounded),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppButton(
                      label: 'Rechercher',
                      icon: Icons.search_rounded,
                      expand: true,
                      isLoading: _isSearching,
                      onPressed: _isSearching ? null : _search,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (_isSearching)
              const SizedBox(
                height: 180,
                child: AppLoadingState(message: 'Recherche des trajets…'),
              )
            else if (_error != null)
              AppErrorState(
                title: 'La recherche a échoué',
                message: _error is AppException
                    ? (_error as AppException).message
                    : 'Une erreur réseau est survenue.',
                onRetry: _search,
              )
            else if (_results != null && _results!.isEmpty)
              const AppEmptyState(
                title: 'Aucun trajet trouvé',
                message: 'Modifiez vos critères et relancez la recherche.',
                icon: Icons.search_off_rounded,
              )
            else if (_results != null)
              for (final ride in _results!) ...[
                _RideSearchResult(
                  ride: ride,
                  onTap: () => _showRideDetails(ride),
                ),
                const SizedBox(height: AppSpacing.md),
              ]
            else
              const AppEmptyState(
                title: 'Recherchez un trajet',
                message: 'Entrez une ville de départ ou d’arrivée, puis lancez la recherche.',
                icon: Icons.route_outlined,
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
    );
    if (selected != null && mounted) setState(() => _date = selected);
  }

  Future<void> _search() async {
    setState(() {
      _isSearching = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(rideRepositoryProvider)
          .search(
            departure: _departureController.text,
            destination: _destinationController.text,
            date: _date,
          );
      if (mounted) setState(() => _results = result);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  Future<void> _showRideDetails(AvailableRide ride) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => RideDetailsSheet(ride: ride),
    );
  }

  static String _formatDate(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}/'
      '${value.month.toString().padLeft(2, '0')}/${value.year}';
}

class _RideSearchResult extends StatelessWidget {
  const _RideSearchResult({required this.ride, required this.onTap});

  final AvailableRide ride;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          const Icon(Icons.route_outlined, color: AppColors.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${ride.departure} → ${ride.destination}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '${_RideSearchScreenState._formatDate(ride.departureAt)} · '
                  '${ride.availableSeats} places restantes',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Text(ride.fee.toStringAsFixed(2)),
          const SizedBox(width: AppSpacing.xs),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

class RideDetailsSheet extends ConsumerStatefulWidget {
  const RideDetailsSheet({super.key, required this.ride});

  final AvailableRide ride;

  @override
  ConsumerState<RideDetailsSheet> createState() => _RideDetailsSheetState();
}

class _RideDetailsSheetState extends ConsumerState<RideDetailsSheet> {
  int _seats = 1;
  bool _isSaving = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final currentUserId = ref.watch(authSessionProvider).asData?.value?.user.id;
    final ownRide = widget.ride.driverId == currentUserId;
    final maxSeats = widget.ride.availableSeats;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${widget.ride.departure} → ${widget.ride.destination}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text('Départ : ${_dateTime(widget.ride.departureAt)}'),
            Text('Frais par place : ${widget.ride.fee.toStringAsFixed(2)}'),
            Text('Places restantes : ${widget.ride.availableSeats}'),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                const Expanded(child: Text('Places à réserver')),
                IconButton(
                  onPressed: _isSaving || _seats <= 1
                      ? null
                      : () => setState(() => _seats--),
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$_seats'),
                IconButton(
                  onPressed: _isSaving || _seats >= maxSeats
                      ? null
                      : () => setState(() => _seats++),
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            if (_error != null)
              Text(
                _error!,
                style: const TextStyle(color: AppColors.destructive),
              ),
            AppButton(
              label: ownRide ? 'Votre propre trajet' : 'Envoyer une demande',
              expand: true,
              isLoading: _isSaving,
              onPressed: ownRide || maxSeats == 0 || _isSaving
                  ? null
                  : _reserve,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _reserve() async {
    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      await ref
          .read(bookingRepositoryProvider)
          .reserveRide(rideId: widget.ride.id, seats: _seats);
      ref.invalidate(myReservationsProvider);
      ref.invalidate(dashboardAvailableRidesProvider);
      final userId = ref.read(authSessionProvider).asData?.value?.user.id;
      if (userId != null) ref.invalidate(activityProvider(userId));
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Demande de réservation envoyée.')),
        );
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is AppException
              ? error.message
              : 'La réservation a échoué.',
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  static String _dateTime(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}/'
      '${value.month.toString().padLeft(2, '0')}/${value.year} '
      '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';
}
