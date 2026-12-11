import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/supabase_client_provider.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_result.dart';
import 'auth_providers.dart';

class AuthActionState {
  const AuthActionState({
    this.isLoading = false,
    this.message,
    this.isError = false,
  });

  final bool isLoading;
  final String? message;
  final bool isError;
}

final authActionControllerProvider =
    NotifierProvider<AuthActionController, AuthActionState>(
      AuthActionController.new,
    );

class AuthActionController extends Notifier<AuthActionState> {
  AuthRepository get _repository => ref.read(authRepositoryProvider);

  @override
  AuthActionState build() => const AuthActionState();

  Future<AuthResult?> signIn({
    required String email,
    required String password,
  }) {
    return _run(
      () => _repository.signInWithPassword(email: email, password: password),
      (result) => result.sessionEstablished ? 'Connexion réussie.' : 'Aucune session n’a été créée. Vérifiez votre compte puis réessayez.',
    );
  }

  Future<AuthResult?> signUp({
    required String email,
    required String password,
    required String name,
  }) {
    return _run(
      () => _repository.signUpWithPassword(
        email: email,
        password: password,
        name: name,
      ),
      (result) => result.sessionEstablished
          ? 'Compte créé.'
          : 'Consultez votre messagerie pour confirmer votre adresse e-mail.',
    );
  }

  Future<bool> sendPasswordResetEmail(String email) async {
    final result = await _run<bool>(
      () async {
        await _repository.sendPasswordResetEmail(email);
        return true;
      },
      (_) => 'Si un compte correspond à cette adresse, un e-mail sera envoyé.',
    );
    return result == true;
  }

  Future<bool> signOut() async {
    final result = await _run<bool>(() async {
      await _repository.signOut();
      return true;
    }, (_) => 'Vous êtes déconnecté.');
    return result == true;
  }

  void clearMessage() {
    state = const AuthActionState();
  }

  Future<T?> _run<T>(
    Future<T> Function() operation,
    String Function(T result) successMessage,
  ) async {
    state = const AuthActionState(isLoading: true);
    if (!ref.read(appConfigProvider).hasSupabaseConfiguration) {
      state = AuthActionState(
        message: const BackendConfigurationException().message,
        isError: true,
      );
      return null;
    }

    try {
      final result = await operation();
      state = AuthActionState(message: successMessage(result));
      return result;
    } on AppException catch (error) {
      state = AuthActionState(message: error.message, isError: true);
      return null;
    }
  }
}
