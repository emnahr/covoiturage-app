import 'auth_result.dart';
import 'auth_session.dart';

abstract interface class AuthRepository {
  Stream<AuthSession?> watchSession();

  AuthSession? get currentSession;

  Future<AuthResult> signInWithPassword({
    required String email,
    required String password,
  });

  Future<AuthResult> signUpWithPassword({
    required String email,
    required String password,
    required String name,
  });

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();
}
