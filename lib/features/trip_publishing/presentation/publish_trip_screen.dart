import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_responsive_layout.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../activity/presentation/activity_providers.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../dashboard/presentation/dashboard_ride_provider.dart';
import '../../rides/presentation/ride_providers.dart';

class PublishTripScreen extends ConsumerStatefulWidget {
  const PublishTripScreen({super.key});

  @override
  ConsumerState<PublishTripScreen> createState() => _PublishTripScreenState();
}

class _PublishTripScreenState extends ConsumerState<PublishTripScreen> {
  final _formKey = GlobalKey<FormState>();
  final _departureController = TextEditingController();
  final _destinationController = TextEditingController();
  final _seatsController = TextEditingController(text: '1');
  final _feeController = TextEditingController(text: '0');
  DateTime _departureAt = DateTime.now().add(const Duration(days: 1));
  bool _isSaving = false;
  String? _errorMessage;
  String? _successMessage;

  @override
  void dispose() {
    _departureController.dispose();
    _destinationController.dispose();
    _seatsController.dispose();
    _feeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppResponsiveContent(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: AppCard(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Publier un trajet',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  controller: _departureController,
                  label: 'Ville de départ',
                  hintText: 'Ex : Sousse',
                  prefixIcon: Icons.trip_origin_rounded,
                  textInputAction: TextInputAction.next,
                  validator: _required,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _destinationController,
                  label: 'Ville d’arrivée',
                  hintText: 'Ex : Tunis',
                  prefixIcon: Icons.location_on_outlined,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    final requiredError = _required(value);
                    if (requiredError != null) return requiredError;
                    if (_departureController.text.trim().toLowerCase() ==
                        value!.trim().toLowerCase()) {
                      return 'Choisissez deux villes différentes.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  onPressed: _isSaving ? null : _selectDateTime,
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text(_formatDate(_departureAt)),
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _seatsController,
                  label: 'Places disponibles',
                  hintText: 'Ex : 3',
                  prefixIcon: Icons.event_seat_outlined,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    final seats = int.tryParse(value ?? '');
                    return seats == null || seats < 1
                        ? 'Saisissez au moins une place.'
                        : null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _feeController,
                  label: 'Frais par place',
                  hintText: 'Ex : 15 (0 si gratuit)',
                  prefixIcon: Icons.payments_outlined,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (value) {
                    final fee = double.tryParse(value ?? '');
                    return fee == null || !fee.isFinite || fee < 0
                        ? 'Saisissez un montant valide ou 0.'
                        : null;
                  },
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    _errorMessage!,
                    style: const TextStyle(color: AppColors.destructive),
                  ),
                ],
                if (_successMessage != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    _successMessage!,
                    style: const TextStyle(color: AppColors.mintForeground),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'Publier le trajet',
                  icon: Icons.add_rounded,
                  expand: true,
                  isLoading: _isSaving,
                  onPressed: _isSaving ? null : _publish,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _selectDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _departureAt.isAfter(now) ? _departureAt : now,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_departureAt),
    );
    if (time == null || !mounted) return;
    setState(() {
      _departureAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _publish() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_departureAt.isAfter(DateTime.now())) {
      setState(() => _errorMessage = 'La date doit être dans le futur.');
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
      _successMessage = null;
    });
    try {
      await ref
          .read(rideRepositoryProvider)
          .publish(
            departure: _departureController.text,
            destination: _destinationController.text,
            departureAt: _departureAt,
            seats: int.parse(_seatsController.text),
            fee: double.parse(_feeController.text),
          );
      ref.invalidate(dashboardAvailableRidesProvider);
      ref.invalidate(myTripsProvider);
      final userId = ref.read(authSessionProvider).asData?.value?.user.id;
      if (userId != null) ref.invalidate(activityProvider(userId));
      if (mounted) {
        setState(() => _successMessage = 'Votre trajet a été publié.');
        _formKey.currentState!.reset();
        _departureController.clear();
        _destinationController.clear();
        _seatsController.text = '1';
        _feeController.text = '0';
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _errorMessage = error is AppException
              ? error.message
              : 'La publication du trajet a échoué.',
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  static String? _required(String? value) =>
      value == null || value.trim().isEmpty
      ? 'Ce champ est obligatoire.'
      : null;

  static String _formatDate(DateTime value) {
    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '$day/$month/${value.year} à $hour:$minute';
  }
}
