import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_navigation.dart';
import '../../../core/widgets/app_responsive_layout.dart';
import '../../auth/domain/auth_session.dart';
import '../../auth/presentation/auth_providers.dart';
import 'widgets/dashboard_available_rides.dart';
import 'widgets/dashboard_hero.dart';
import 'widgets/dashboard_placeholders.dart';
import 'widgets/dashboard_top_bar.dart';

final _desktopNavigationItems = [
  AppNavigationItem(
    id: 'home',
    label: 'Tableau de bord',
    shortLabel: 'Accueil',
    icon: AppIcons.home,
  ),
  AppNavigationItem(
    id: 'find',
    label: 'Trouver un trajet',
    shortLabel: 'Chercher',
    icon: AppIcons.search,
  ),
  AppNavigationItem(
    id: 'publish',
    label: 'Publier un trajet',
    shortLabel: 'Publier',
    icon: AppIcons.publish,
  ),
  AppNavigationItem(
    id: 'reservations',
    label: 'Mes réservations',
    shortLabel: 'Résas',
    icon: AppIcons.reservations,
  ),
  AppNavigationItem(
    id: 'trips',
    label: 'Mes trajets',
    shortLabel: 'Trajets',
    icon: AppIcons.trips,
  ),
  AppNavigationItem(
    id: 'messages',
    label: 'Messages',
    shortLabel: 'Chat',
    icon: AppIcons.messages,
  ),
  AppNavigationItem(
    id: 'profile',
    label: 'Profil et paramètres',
    shortLabel: 'Profil',
    icon: AppIcons.profile,
  ),
];

final _mobileNavigationItems = [
  _desktopNavigationItems[0],
  _desktopNavigationItems[1],
  _desktopNavigationItems[2],
  _desktopNavigationItems[3],
  _desktopNavigationItems[6],
];

const _featureDetails = {
  'find': (
    title: 'Recherche de trajets',
    message: 'La recherche et les cartes de trajets seront migrées dans une étape dédiée.',
    icon: Icons.search_rounded,
  ),
  'publish': (
    title: 'Publier un trajet',
    message: 'La publication ne sera proposée qu’après migration de son formulaire et de son contrat de données.',
    icon: Icons.add_circle_outline_rounded,
  ),
  'reservations': (
    title: 'Mes réservations',
    message: 'Les réservations ne sont pas connectées à une source de données vérifiée.',
    icon: Icons.calendar_month_rounded,
  ),
  'trips': (
    title: 'Mes trajets',
    message: 'La gestion des trajets dépend d’une fonctionnalité qui n’a pas encore été migrée.',
    icon: Icons.directions_car_filled_outlined,
  ),
  'messages': (
    title: 'Messages',
    message: 'Aucune conversation n’est affichée : la messagerie n’est pas encore migrée.',
    icon: Icons.chat_bubble_outline_rounded,
  ),
  'profile': (
    title: 'Profil et paramètres',
    message: 'Les données de profil et les préférences persistantes ne sont pas encore migrées.',
    icon: Icons.person_outline_rounded,
  ),
};

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  String _selectedDestination = 'home';

  @override
  Widget build(BuildContext context) {
    final sessionState = ref.watch(authSessionProvider);
    final session = sessionState.asData?.value;

    return AppNavigationShell(
      items: _desktopNavigationItems,
      compactItems: _mobileNavigationItems,
      selectedId: _selectedDestination,
      onSelected: (id) => setState(() => _selectedDestination = id),
      footer: Text(
        'Les autres sections seront ajoutées progressivement.',
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: AppColors.inkForeground.withValues(alpha: 0.7)),
      ),
      child: _selectedDestination == 'home'
          ? _buildHome(sessionState, session)
          : _buildFeaturePlaceholder(_selectedDestination),
    );
  }

  Widget _buildHome(
    AsyncValue<AuthSession?> sessionState,
    AuthSession? session,
  ) {
    final sessionError = sessionState.hasError
        ? sessionErrorMessage(sessionState.error!)
        : null;

    return AppResponsiveContent(
      maxWidth: 1280,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: 112),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DashboardTopBar(
              session: session,
              onSignOut: () => signOutFromDashboard(context, ref),
            ),
            if (sessionState.isLoading || sessionError != null) ...[
              const SizedBox(height: AppSpacing.md),
              DashboardSessionNotice(
                isLoading: sessionState.isLoading,
                errorMessage: sessionError,
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            DashboardHero(
              onFindRide: () => setState(() => _selectedDestination = 'find'),
              onPublishRide: () =>
                  setState(() => _selectedDestination = 'publish'),
            ),
            const SizedBox(height: AppSpacing.lg),
            const DashboardSectionPlaceholder(
              title: 'Recherche de trajets',
              message:
                  'La recherche complète et ses filtres sont la prochaine '
                  'étape. Aucun résultat n’est simulé.',
              icon: AppIcons.search,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppResponsiveColumns(
              breakpoint: 1040,
              secondaryWidth: 350,
              primary: const DashboardAvailableRides(),
              secondary: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DashboardQuickActions(
                    onSelect: (id) => setState(() => _selectedDestination = id),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const DashboardSectionPlaceholder(
                    title: 'Tes trajets',
                    message:
                        'Aucune réservation ou activité récente n’est chargée.',
                    icon: AppIcons.reservations,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturePlaceholder(String id) {
    final details = _featureDetails[id];
    if (details == null) {
      return DashboardFeaturePlaceholder(
        title: 'Section indisponible',
        description: 'Cette destination n’est pas encore configurée.',
        icon: Icons.info_outline_rounded,
        onBack: () => setState(() => _selectedDestination = 'home'),
      );
    }

    return AppResponsiveContent(
      child: DashboardFeaturePlaceholder(
        title: details.title,
        description: details.message,
        icon: details.icon,
        onBack: () => setState(() => _selectedDestination = 'home'),
      ),
    );
  }
}
