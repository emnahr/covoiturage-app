import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/app.dart';
import 'package:mobile_app/core/router/app_router.dart';
import 'package:mobile_app/features/auth/domain/auth_session.dart';
import 'package:mobile_app/features/auth/domain/auth_user.dart';
import 'package:mobile_app/features/auth/presentation/auth_providers.dart';
import 'package:mobile_app/features/profile/presentation/profile_providers.dart';

import 'support/fake_profile_repository.dart';

void main() {
  testWidgets('unauthenticated startup opens Login, not the dashboard', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authSessionProvider.overrideWith((ref) => Stream.value(null)),
        ],
        child: const WassalniApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Heureux de vous revoir'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Yalla, on partage\nla route.'), findsNothing);
  });

  testWidgets(
    'Login waits for Supabase session restoration before showing form',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authSessionProvider.overrideWith(
              (ref) => const Stream<AuthSession?>.empty(),
            ),
          ],
          child: const WassalniApp(),
        ),
      );
      await tester.pump();

      expect(find.text('Vérification de la session…'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(TextFormField), findsNothing);
      expect(find.text('Yalla, on partage\nla route.'), findsNothing);
    },
  );

  testWidgets('authenticated startup opens the dashboard', (tester) async {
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

    expect(find.text('Yalla, on partage\nla route.'), findsOneWidget);
    expect(find.text('rider@example.com'), findsOneWidget);
  });

  testWidgets('unauthenticated deep links to the dashboard redirect to Login', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        authSessionProvider.overrideWith((ref) => Stream.value(null)),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const WassalniApp(),
      ),
    );
    await tester.pumpAndSettle();

    container.read(appRouterProvider).go('/');
    await tester.pumpAndSettle();

    expect(find.text('Heureux de vous revoir'), findsOneWidget);
    expect(find.text('Yalla, on partage\nla route.'), findsNothing);
  });
}
