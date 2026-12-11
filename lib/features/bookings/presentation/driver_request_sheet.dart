import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../activity/presentation/activity_providers.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../notifications/presentation/notification_providers.dart';
import '../../rides/presentation/ride_providers.dart';
import '../domain/ride_reservation.dart';
import 'booking_providers.dart';

/// Ouvre l'interface conducteur (accepter / refuser, puis validation du code)
/// pour une demande de réservation donnée.
Future<void> openDriverRequestSheet(
  BuildContext context,
  WidgetRef ref,
  String reservationId,
) async {
  final messenger = ScaffoldMessenger.of(context);
  DriverReservationRequest? request;
  try {
    ref.invalidate(driverRequestsProvider);
    final requests = await ref.read(driverRequestsProvider.future);
    for (final item in requests) {
      if (item.id == reservationId) request = item;
    }
  } catch (error) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          error is AppException ? error.message : 'Demande indisponible.',
        ),
      ),
    );
    return;
  }
  if (request == null) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Cette demande est introuvable.')),
    );
    return;
  }
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => DriverRequestSheet(request: request!),
  );
}

class DriverRequestSheet extends ConsumerStatefulWidget {
  const DriverRequestSheet({super.key, required this.request});

  final DriverReservationRequest request;

  @override
  ConsumerState<DriverRequestSheet> createState() => _DriverRequestSheetState();
}

class _DriverRequestSheetState extends ConsumerState<DriverRequestSheet> {
  final _codeController = TextEditingController();
  late String _status = widget.request.status;
  bool _busy = false;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final request = widget.request;
    return SafeArea(
      child: SingleChildScrollView(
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
              '${request.departure} → ${request.destination}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text('Passager : ${request.passengerName}'),
            Text('Places demandées : ${request.seats}'),
            Text('Départ : ${_formatDate(request.departureAt)}'),
            const SizedBox(height: AppSpacing.sm),
            Chip(
              label: Text(_statusLabel(_status)),
              visualDensity: VisualDensity.compact,
            ),
            if (_info != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(_info!, style: const TextStyle(color: AppColors.primary)),
            ],
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(_error!, style: const TextStyle(color: AppColors.destructive)),
            ],
            const SizedBox(height: AppSpacing.md),
            ..._actions(context),
          ],
        ),
      ),
    );
  }

  List<Widget> _actions(BuildContext context) {
    switch (_status) {
      case 'en_attente':
        return [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _busy ? null : () => _decide('annuler'),
                  child: const Text('Refuser'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilledButton(
                  onPressed: _busy ? null : () => _decide('accepter'),
                  child: _busy
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Accepter'),
                ),
              ),
            ],
          ),
        ];
      case 'acceptee':
        return [
          Text(
            'Demandez au passager son code d’embarquement et saisissez-le ici.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _codeController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: const InputDecoration(
              labelText: 'Code d’embarquement',
              hintText: 'Ex : 123456',
              prefixIcon: Icon(Icons.pin_outlined),
            ),
            onSubmitted: (_) => _verify(),
          ),
          FilledButton.icon(
            onPressed: _busy ? null : _verify,
            icon: _busy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.verified_outlined),
            label: const Text('Valider l’embarquement'),
          ),
          TextButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
            child: const Text('Plus tard'),
          ),
        ];
      default:
        return [
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fermer'),
          ),
        ];
    }
  }

  void _refreshAll() {
    ref.invalidate(driverRequestsProvider);
    ref.invalidate(myReservationsProvider);
    ref.invalidate(myTripsProvider);
    ref.invalidate(notificationsProvider);
    final userId = ref.read(authSessionProvider).asData?.value?.user.id;
    if (userId != null) ref.invalidate(activityProvider(userId));
  }

  Future<void> _decide(String decision) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(bookingRepositoryProvider)
          .decideReservation(
            reservationId: widget.request.id,
            decision: decision,
          );
      _refreshAll();
      if (!mounted) return;
      if (decision == 'accepter') {
        setState(() {
          _status = 'acceptee';
          _info = 'Demande acceptée. Le passager a reçu son code d’embarquement.';
        });
      } else {
        navigator.pop();
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Demande refusée. Le passager a été notifié.'),
          ),
        );
      }
    } catch (error) {
      if (mounted) setState(() => _error = _message(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verify() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      setState(() => _error = 'Saisissez le code du passager.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final valid = await ref
          .read(bookingRepositoryProvider)
          .verifyBoarding(reservationId: widget.request.id, secret: code);
      _refreshAll();
      if (!mounted) return;
      if (valid) {
        setState(() {
          _status = 'embarquee';
          _info = 'Passager embarqué : embarquement validé.';
        });
      } else {
        setState(() => _error = 'Code invalide ou limite d’essais atteinte.');
      }
    } catch (error) {
      if (mounted) setState(() => _error = _message(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static String _message(Object error) =>
      error is AppException ? error.message : 'L’opération a échoué.';

  static String _statusLabel(String status) => switch (status) {
    'en_attente' => 'En attente de votre décision',
    'acceptee' => 'Acceptée — embarquement à valider',
    'annulee' => 'Refusée / annulée',
    'embarquee' => 'Passager embarqué',
    _ => status,
  };

  static String _formatDate(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}/'
      '${value.month.toString().padLeft(2, '0')}/${value.year} '
      '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';
}
