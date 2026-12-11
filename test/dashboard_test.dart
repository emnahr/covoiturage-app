import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/app.dart';
import 'package:mobile_app/core/widgets/app_navigation.dart';
import 'package:mobile_app/features/auth/domain/auth_session.dart';
import 'package:mobile_app/features/auth/domain/auth_user.dart';
import 'package:mobile_app/features/auth/presentation/auth_providers.dart';
import 'package:mobile_app/features/dashboard/presentation/dashboard_ride_provider.dart';
import 'package:mobile_app/features/rides/domain/available_ride.dart';
import 'package:mobile_app/features/profile/presentation/profile_providers.dart';

import 'support/fake_profile_repository.dart';

void main() {
  testWidgets(
    'mobile dashboard navigates to implemented search and publish forms',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_dashboardApp());
      await tester.pumpAndSettle();

      expect(find.byType(AppBottomNavigationBar), findsOneWidget);
      expect(find.text('Trajets disponibles'), findsOneWidget);
      expect(find.text('12 TND'), findsNothing);
      expect(find.text('Amine Trabelsi'), findsNothing);

      await tester.tap(find.text('Chercher'));
      await tester.pumpAndSettle();

      expect(find.text('Trouver un trajet'), findsOneWidget);
      expect(find.text('Recherchez un trajet'), findsOneWidget);

      await tester.tap(find.text('Publier'));
      await tester.pumpAndSettle();
      expect(find.text('Publier un trajet'), findsOneWidget);
      expect(find.text('VILLE DE DÉPART'), findsOneWidget);
    },
  );

  testWidgets(
    'desktop dashboard shows side navigation and feature placeholder',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_dashboardApp());
      await tester.pumpAndSettle();

      expect(find.byType(AppSideNavigation), findsOneWidget);
      expect(find.byType(AppBottomNavigationBar), findsNothing);

      await tester.tap(find.text('Messages'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Aucune conversation n’est affichée : la messagerie n’est pas encore migrée.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Retour'));
      await tester.pumpAndSettle();
      expect(find.text('Trajets disponibles'), findsOneWidget);
    },
  );

  testWidgets('dashboard displays the authenticated user identity', (
    tester,
  ) async {
    const session = AuthSession(
      user: AuthUser(
        id: 'user-1',
        email: 'rider@example.com',
        isAnonymous: false,
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authSessionProvider.overrideWith((ref) => Stream.value(session)),
          profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
        ],
        child: const WassalniApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('rider@example.com'), findsOneWidget);
  });

  testWidgets('dashboard displays rides returned by its repository', (
    tester,
  ) async {
    await tester.pumpWidget(
      _dashboardApp(
        rides: [
          AvailableRide(
            id: 'ride-1',
            departure: 'Tunis',
            destination: 'Sousse',
            departureAt: DateTime(2026, 12, 11, 8),
            totalSeats: 3,
            availableSeats: 2,
            fee: 12,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tunis  →  Sousse'), findsOneWidget);
    expect(find.textContaining('2 places disponibles'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
  });

  testWidgets('dashboard shows an empty state when no rides are available', (
    tester,
  ) async {
    await tester.pumpWidget(_dashboardApp(rides: const []));
    await tester.pumpAndSettle();

    expect(find.text('Aucun trajet disponible'), findsOneWidget);
  });
}

Widget _dashboardApp({List<AvailableRide>? rides}) {
  return ProviderScope(
    overrides: [
      authSessionProvider.overrideWith(
        (ref) => Stream.value(_authenticatedSession),
      ),
      profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
      if (rides != null)
        dashboardAvailableRidesProvider.overrideWith((ref) async => rides),
    ],
    child: const WassalniApp(),
  );
}

const _authenticatedSession = AuthSession(
  user: AuthUser(id: 'user-1', email: 'rider@example.com', isAnonymous: false),
);
