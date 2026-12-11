import '../../auth/domain/auth_session.dart';
import 'user_profile.dart';

abstract interface class ProfileRepository {
  Future<UserProfile?> findByAuthUserId(String authUserId);

  Future<void> completeMyProfile({
    required AuthSession session,
    required String name,
  });
}
