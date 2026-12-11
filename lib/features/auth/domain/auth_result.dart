import 'auth_user.dart';

class AuthResult {
  const AuthResult({this.user, required this.sessionEstablished});

  final AuthUser? user;
  final bool sessionEstablished;
}
