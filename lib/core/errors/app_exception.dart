abstract class AppException implements Exception {
  const AppException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => cause == null ? message : '$message: $cause';
}

final class BackendConfigurationException extends AppException {
  const BackendConfigurationException()
    : super('Supabase is not configured for this application.');
}

final class AuthenticationAppException extends AppException {
  const AuthenticationAppException(
    super.message, {
    this.code,
    this.statusCode,
    super.cause,
  });

  final String? code;
  final String? statusCode;
}

final class DatabaseAppException extends AppException {
  const DatabaseAppException(
    super.message, {
    this.code,
    this.details,
    this.hint,
    super.cause,
  });

  final String? code;
  final Object? details;
  final String? hint;
}

final class NetworkAppException extends AppException {
  const NetworkAppException(super.message, {super.cause});
}

final class UnexpectedBackendException extends AppException {
  const UnexpectedBackendException(super.message, {super.cause});
}
