import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/errors/app_exception.dart';
import 'package:mobile_app/features/profile/data/utilisateur_profile_mapper.dart';

void main() {
  test('maps the verified utilisateurs columns to a profile', () {
    final profile = UtilisateurProfileMapper.fromRow({
      'id': 'auth-user-42',
      'nom': 'Samira Ben Ali',
      'email': 'samira@example.com',
      'telephone': null,
    });

    expect(profile.id, 'auth-user-42');
    expect(profile.name, 'Samira Ben Ali');
    expect(profile.email, 'samira@example.com');
    expect(profile.phone, isNull);
  });

  test('rejects rows that do not match the supplied table contract', () {
    expect(
      () => UtilisateurProfileMapper.fromRow({
        'id': 'auth-user-42',
        'nom': null,
        'email': 'samira@example.com',
        'telephone': null,
      }),
      throwsA(isA<DatabaseAppException>()),
    );
  });
}
