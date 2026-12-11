import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import '../../../core/errors/app_exception.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_result.dart';
import '../domain/auth_session.dart';
import '../domain/auth_user.dart';
import 'supabase_auth_service.dart';

final class SupabaseAuthRepository implements AuthRepository {
  const SupabaseAuthRepository(this._service);

  final SupabaseAuthService _service;

  @override
  Stream<AuthSession?> watchSession() => _service.authStateChanges
      .map((state) => _mapSession(state.session))
      .handleError((Object error, StackTrace stackTrace) {
        Error.throwWithStackTrace(SupabaseErrorMapper.map(error), stackTrace);
      });

  @override
  AuthSession? get currentSession => _mapSession(_service.currentSession);

  @override
  Future<AuthResult> signInWithPassword({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _service.signInWithPassword(
        email: email,
        password: password,
      );
      return AuthResult(
        user: _mapUser(response.user),
        sessionEstablished: response.session != null,
      );
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }

  @override
  Future<AuthResult> signUpWithPassword({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final response = await _service.signUpWithPassword(
        email: email,
        password: password,
        name: name,
      );
      return AuthResult(
        user: _mapUser(response.user),
        sessionEstablished: response.session != null,
      );
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _service.sendPasswordResetEmail(email);
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _service.signOut();
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }

  static AuthSession? _mapSession(Session? session) {
    if (session == null) return null;

    final expiresAt = session.expiresAt;
    return AuthSession(
      user: _mapRequiredUser(session.user),
      expiresAt: expiresAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(expiresAt * 1000, isUtc: true),
    );
  }

  static AuthUser? _mapUser(User? user) =>
      user == null ? null : _mapRequiredUser(user);

  static AuthUser _mapRequiredUser(User user) => AuthUser(
    id: user.id,
    email: user.email,
    phone: user.phone,
    isAnonymous: user.isAnonymous,
  );
}
