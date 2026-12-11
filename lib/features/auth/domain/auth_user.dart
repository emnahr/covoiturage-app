class AuthUser {
  const AuthUser({
    required this.id,
    this.email,
    this.phone,
    required this.isAnonymous,
  });

  final String id;
  final String? email;
  final String? phone;
  final bool isAnonymous;
}
