import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_avatar.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../../core/widgets/app_loading_state.dart';
import '../../../core/widgets/app_responsive_layout.dart';
import '../../bookings/presentation/booking_providers.dart';
import '../../dashboard/presentation/widgets/dashboard_top_bar.dart';
import '../../rides/presentation/ride_providers.dart';
import '../domain/user_profile.dart';
import 'profile_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentUserProfileProvider);
    return AppResponsiveContent(
      child: profile.when(
        loading: () => const AppLoadingState(message: 'Chargement du profil…'),
        error: (error, _) => AppErrorState(
          title: 'Profil indisponible',
          message: error.toString(),
          onRetry: () => ref.invalidate(currentUserProfileProvider),
        ),
        data: (value) => value == null
            ? const AppErrorState(
                title: 'Profil introuvable',
                message: 'Complétez votre profil pour continuer.',
              )
            : _ProfileContent(profile: value),
      ),
    );
  }
}

class _ProfileContent extends ConsumerWidget {
  const _ProfileContent({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trips = ref.watch(myTripsProvider(profile.id)).asData?.value;
    final reservations = ref.watch(myReservationsProvider).asData?.value;
    final tripCount = trips?.length;
    final reservationCount = reservations?.length;
    final boardedCount = reservations
        ?.where((reservation) => reservation.status == 'embarquee')
        .length;

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      children: [
        AppCard(
          child: Column(
            children: [
              AppAvatar(name: profile.name, size: 96),
              const SizedBox(height: AppSpacing.md),
              Text(
                profile.name,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                profile.email,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.mutedForeground,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _StatTile(
                icon: Icons.directions_car_outlined,
                value: tripCount,
                label: 'Trajets publiés',
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _StatTile(
                icon: Icons.confirmation_number_outlined,
                value: reservationCount,
                label: 'Réservations',
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _StatTile(
                icon: Icons.verified_outlined,
                value: boardedCount,
                label: 'Trajets effectués',
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Informations',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              _InfoRow(
                icon: Icons.person_outline_rounded,
                label: 'Nom',
                value: profile.name,
              ),
              _InfoRow(
                icon: Icons.mail_outline_rounded,
                label: 'E-mail',
                value: profile.email,
              ),
              _InfoRow(
                icon: Icons.phone_outlined,
                label: 'Téléphone',
                value: profile.phone ?? 'Non renseigné',
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton.icon(
          onPressed: () => signOutFromDashboard(context, ref),
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Se déconnecter'),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final int? value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value?.toString() ?? '–',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.mutedForeground),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: AppSpacing.xxs),
              SelectableText(value),
            ],
          ),
        ),
      ],
    ),
  );
}
