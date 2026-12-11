import '../../../core/errors/app_exception.dart';
import '../domain/user_profile.dart';

abstract final class UtilisateurProfileMapper {
  static UserProfile fromRow(Map<String, dynamic> row) {
    final id = row['id'];
    final name = row['nom'];
    final email = row['email'];
    final phone = row['telephone'];

    if (id is! String ||
        name is! String ||
        email is! String ||
        (phone != null && phone is! String)) {
      throw const DatabaseAppException(
        'The profile row does not match the utilisateurs contract.',
        code: 'PROFILE_ROW_INVALID',
      );
    }

    return UserProfile(
      id: id,
      name: name,
      email: email,
      phone: phone is String ? phone : null,
    );
  }
}
