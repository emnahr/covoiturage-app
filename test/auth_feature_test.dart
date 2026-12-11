import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/app.dart';
import 'package:mobile_app/core/config/app_config.dart';
import 'package:mobile_app/core/errors/app_exception.dart';
import 'package:mobile_app/core/network/supabase_client_provider.dart';
import 'package:mobile_app/features/auth/domain/auth_repository.dart';
import 'package:mobile_app/features/auth/domain/auth_result.dart';
import 'package:mobile_app/features/auth/domain/auth_session.dart';
import 'package:mobile_app/features/auth/domain/auth_user.dart';
import 'package:mobile_app/features/auth/presentation/auth_action_controller.dart';
import 'package:mobile_app/features/auth/presentation/auth_providers.dart';
import 'package:mobile_app/features/profile/presentation/profile_providers.dart';

import 'support/fake_profile_repository.dart';

void main() {
  test(
    'sign-up without a session reports the email-confirmation state',
    () async {
      final repository = _FakeAuthRepository(
        signUpResult: const AuthResult(sessionEstablished: false),
      );
      addTearDown(repository.dispose);
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(repository),
          profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
          appConfigProvider.overrideWithValue(_configuredAppConfig),
        ],
      );
      addTearDown(container.dispose);

      final result = await container
          .read(authActionControllerProvider.notifier)
          .signUp(
            email: 'new@example.com',
            password: 'passphrase',
            name: 'New Rider',
          );

      expect(result?.sessionEstablished, isFalse);
      expect(
        container.read(authActionControllerProvider).message,
        contains('confirmer votre adresse e-mail'),
      );
    },
  );

  test('typed auth errors are visible in controller state', () async {
    final repository = _FakeAuthRepository(
      signInError: const AuthenticationAppException('Invalid credentials'),
    );
    addTearDown(repository.dispose);
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(repository),
        profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
        appConfigProvider.overrideWithValue(_configuredAppConfig),
      ],
    );
    addTearDown(container.dispose);

    final result = await container
        .read(authActionControllerProvider.notifier)
        .signIn(email: 'person@example.com', password: 'wrong-password');

    expect(result, isNull);
    expect(container.read(authActionControllerProvider).isError, isTrue);
    expect(
      container.read(authActionControllerProvider).message,
      'Invalid credentials',
    );
  });

  test('password reset reports a generic success message', () async {
    final repository = _FakeAuthRepository();
    addTearDown(repository.dispose);
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(repository),
        profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
        appConfigProvider.overrideWithValue(_configuredAppConfig),
      ],
    );
    addTearDown(container.dispose);

    final sent = await container
        .read(authActionControllerProvider.notifier)
        .sendPasswordResetEmail('person@example.com');

    expect(sent, isTrue);
    expect(repository.passwordResetCalls, 1);
    expect(
      container.read(authActionControllerProvider).message,
      'Si un compte correspond à cette adresse, un e-mail sera envoyé.',
    );
  });

  testWidgets(
    'registration shows confirmation when no session is established',
    (tester) async {
      final repository = _FakeAuthRepository(
        signUpResult: const AuthResult(sessionEstablished: false),
      );
      addTearDown(repository.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(repository),
            appConfigProvider.overrideWithValue(_configuredAppConfig),
          ],
          child: const WassalniApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Créer un compte'));
      await tester.tap(find.text('Créer un compte'));
      await tester.pumpAndSettle();
      await _enterFormText(tester, 0, 'New Rider');
      await _enterFormText(tester, 1, 'new@example.com');
      await _enterFormText(tester, 2, 'secure-password');
      await _enterFormText(tester, 3, 'secure-password');
      await tester.ensureVisible(find.text('Créer mon compte'));
      await tester.tap(find.text('Créer mon compte'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Consultez votre messagerie'), findsOneWidget);
      expect(repository.signUpCalls, 1);
      expect(repository.lastSignUpName, 'New Rider');
    },
  );

  testWidgets('successful sign-in navigates to the app home', (tester) async {
    final repository = _FakeAuthRepository();
    addTearDown(repository.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(repository),
          profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
          appConfigProvider.overrideWithValue(_configuredAppConfig),
        ],
        child: const WassalniApp(),
      ),
    );
    await tester.pumpAndSettle();

    await _enterFormText(tester, 0, 'person@example.com');
    await _enterFormText(tester, 1, 'secure-password');
    await tester.ensureVisible(find.text('Se connecter'));
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.text('Yalla, on partage\nla route.'), findsOneWidget);
  });

  testWidgets('sign-in validates required email and password fields', (
    tester,
  ) async {
    final repository = _FakeAuthRepository();
    addTearDown(repository.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(repository),
          profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
          appConfigProvider.overrideWithValue(_configuredAppConfig),
        ],
        child: const WassalniApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Se connecter'));
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.text('Saisissez votre adresse e-mail.'), findsOneWidget);
    expect(repository.signInCalls, 0);
  });

  testWidgets('signed-in account can sign out', (tester) async {
    final repository = _FakeAuthRepository(
      session: const AuthSession(
        user: AuthUser(
          id: 'user-1',
          email: 'person@example.com',
          isAnonymous: false,
        ),
      ),
    );
    addTearDown(repository.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(repository),
          profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
          appConfigProvider.overrideWithValue(_configuredAppConfig),
        ],
        child: const WassalniApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Compte'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mon compte'));
    await tester.pumpAndSettle();
    expect(find.text('person@example.com'), findsOneWidget);

    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();

    expect(repository.signOutCalls, 1);
    expect(find.text('Heureux de vous revoir'), findsOneWidget);
  });

  testWidgets('expired sessions return the user to Login', (tester) async {
    final repository = _FakeAuthRepository(
      session: const AuthSession(
        user: AuthUser(
          id: 'user-1',
          email: 'person@example.com',
          isAnonymous: false,
        ),
      ),
    );
    addTearDown(repository.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(repository),
          profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
          appConfigProvider.overrideWithValue(_configuredAppConfig),
        ],
        child: const WassalniApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Yalla, on partage\nla route.'), findsOneWidget);
    repository.expireSession();
    await tester.pumpAndSettle();

    expect(find.text('Heureux de vous revoir'), findsOneWidget);
    expect(find.text('Yalla, on partage\nla route.'), findsNothing);
  });

  testWidgets(
    'missing Supabase configuration is visible but keeps the form usable',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appConfigProvider.overrideWithValue(
              const AppConfig(
                supabaseUrl: 'https://project.supabase.co',
                supabasePublishableKey: '',
              ),
            ),
          ],
          child: const WassalniApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Supabase is not configured for this application.'),
        findsOneWidget,
      );
      await _enterFormText(tester, 0, 'person@example.com');
      await _enterFormText(tester, 1, 'secure-password');
      await tester.ensureVisible(find.text('Se connecter'));
      await tester.tap(find.text('Se connecter'));
      await tester.pumpAndSettle();

      expect(
        find.text('Supabase is not configured for this application.'),
        findsNWidgets(2),
      );
    },
  );

  testWidgets(
    'authenticated user with no profile completes it using the Auth UUID',
    (tester) async {
      const session = AuthSession(
        user: AuthUser(
          id: 'auth-user-42',
          email: 'legacy@example.com',
          isAnonymous: false,
        ),
      );
      final repository = FakeProfileRepository(profile: null);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authSessionProvider.overrideWith((ref) => Stream.value(session)),
            profileRepositoryProvider.overrideWithValue(repository),
            appConfigProvider.overrideWithValue(_configuredAppConfig),
          ],
          child: const WassalniApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Complétez votre profil'), findsOneWidget);
      await _enterFormText(tester, 0, 'Legacy Rider');
      await tester.ensureVisible(find.text('Enregistrer mon profil'));
      await tester.tap(find.text('Enregistrer mon profil'));
      await tester.pumpAndSettle();

      expect(repository.completedForUserId, 'auth-user-42');
      expect(repository.completedName, 'Legacy Rider');
      expect(find.text('Yalla, on partage\nla route.'), findsOneWidget);
    },
  );
}

const _configuredAppConfig = AppConfig(
  supabaseUrl: 'https://project.supabase.co',
  supabasePublishableKey: 'test-publishable-key',
);

Future<void> _enterFormText(
  WidgetTester tester,
  int fieldIndex,
  String text,
) async {
  final field = find.byType(TextFormField).at(fieldIndex);
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({
    this.signUpResult = const AuthResult(
      user: AuthUser(
        id: 'user-2',
        email: 'new@example.com',
        isAnonymous: false,
      ),
      sessionEstablished: true,
    ),
    this.signInError,
    this.session,
  });

  final AuthResult signInResult = const AuthResult(
    user: AuthUser(
      id: 'user-1',
      email: 'person@example.com',
      isAnonymous: false,
    ),
    sessionEstablished: true,
  );
  final AuthResult signUpResult;
  final AppException? signInError;
  final StreamController<AuthSession?> _sessionChanges =
      StreamController<AuthSession?>.broadcast(sync: true);
  AuthSession? session;
  int signOutCalls = 0;
  int signUpCalls = 0;
  String? lastSignUpName;
  int signInCalls = 0;
  int passwordResetCalls = 0;

  @override
  AuthSession? get currentSession => session;

  @override
  Future<AuthResult> signInWithPassword({
    required String email,
    required String password,
  }) async {
    signInCalls++;
    if (signInError case final error?) throw error;
    _updateSession(signInResult);
    return signInResult;
  }

  @override
  Future<AuthResult> signUpWithPassword({
    required String email,
    required String password,
    required String name,
  }) async {
    signUpCalls++;
    lastSignUpName = name;
    _updateSession(signUpResult);
    return signUpResult;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    passwordResetCalls++;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    session = null;
    _sessionChanges.add(null);
  }

  @override
  Stream<AuthSession?> watchSession() async* {
    yield session;
    yield* _sessionChanges.stream;
  }

  void expireSession() {
    session = null;
    _sessionChanges.add(null);
  }

  Future<void> dispose() => _sessionChanges.close();

  void _updateSession(AuthResult result) {
    final user = result.user;
    if (!result.sessionEstablished || user == null) return;

    session = AuthSession(user: user);
    _sessionChanges.add(session);
  }
}
