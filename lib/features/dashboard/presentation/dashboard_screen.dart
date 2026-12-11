import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_navigation.dart';
import '../../../core/widgets/app_responsive_layout.dart';
import '../../auth/domain/auth_session.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../activity/presentation/activity_screen.dart';
import '../../bookings/presentation/my_reservations_screen.dart';
import '../../bookings/presentation/my_trips_screen.dart';
import '../../notifications/presentation/notifications_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import '../../ride_search/presentation/ride_search_screen.dart';
import '../../trip_publishing/presentation/publish_trip_screen.dart';
import 'dashboard_navigation.dart';
import 'widgets/dashboard_available_rides.dart';
import 'widgets/dashboard_hero.dart';
import 'widgets/dashboard_reservations_preview.dart';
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
    id: 'activity',
    label: 'Activité et historique',
    shortLabel: 'Activité',
    icon: Icons.history_rounded,
  ),
  AppNavigationItem(
    id: 'trips',
    label: 'Mes trajets',
    shortLabel: 'Trajets',
    icon: AppIcons.trips,
  ),
  AppNavigationItem(
    id: 'profile',
    label: 'Profil et paramètres',
    shortLabel: 'Profil',
    icon: AppIcons.profile,
  ),
  AppNavigationItem(
    id: 'notifications',
    label: 'Notifications',
    shortLabel: 'Alertes',
    icon: AppIcons.notifications,
  ),
];

final _mobileNavigationItems = [
  _desktopNavigationItems[0],
  _desktopNavigationItems[1],
  _desktopNavigationItems[2],
  _desktopNavigationItems[3],
  _desktopNavigationItems[4],
  _desktopNavigationItems[6],
];

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  String _selectedDestination = 'home';
  int _reservationsTab = 0;
  String? _highlightedReservationId;

  @override
  Widget build(BuildContext context) {
    final sessionState = ref.watch(authSessionProvider);
    final session = sessionState.asData?.value;

    ref.listen(dashboardNavigatorProvider, (_, request) {
      if (request == null) return;
      setState(() {
        _selectedDestination = request.destination;
        _reservationsTab = request.reservationsTab;
        _highlightedReservationId = request.reservationId;
      });
    });

    return AppNavigationShell(
      items: _desktopNavigationItems,
      compactItems: _mobileNavigationItems,
      selectedId: _selectedDestination,
      onSelected: (id) => setState(() => _selectedDestination = id),
      footer: Text(
        'Wassalni',
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: AppColors.inkForeground.withValues(alpha: 0.7)),
      ),
      child: _selectedDestination == 'home'
          ? _buildHome(sessionState, session)
          : _buildDestination(_selectedDestination),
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
              onNotifications: () =>
                  setState(() => _selectedDestination = 'notifications'),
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
            AppCard(
              onTap: () => setState(() => _selectedDestination = 'find'),
              child: Row(
                children: [
                  const Icon(AppIcons.search, color: AppColors.primary),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      'Rechercher un trajet',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const Icon(Icons.arrow_forward_rounded),
                ],
              ),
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
                  DashboardReservationsPreview(
                    onViewAll: () =>
                        setState(() => _selectedDestination = 'reservations'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDestination(String id) => switch (id) {
    'find' => const RideSearchScreen(),
    'publish' => const PublishTripScreen(),
    'reservations' => MyReservationsScreen(
      key: ValueKey('reservations-$_reservationsTab-$_highlightedReservationId'),
      initialTab: _reservationsTab,
      highlightedReservationId: _highlightedReservationId,
    ),
    'activity' => const ActivityScreen(),
    'trips' => const MyTripsScreen(),
    'notifications' => const NotificationsScreen(),
    'profile' => const ProfileScreen(),
    _ => _buildFeaturePlaceholder(id),
  };

  Widget _buildFeaturePlaceholder(String id) {
    return DashboardFeaturePlaceholder(
      title: 'Section indisponible',
      description: 'Cette destination n’est pas configurée.',
      icon: Icons.info_outline_rounded,
      onBack: () => setState(() => _selectedDestination = 'home'),
    );
  }
}
