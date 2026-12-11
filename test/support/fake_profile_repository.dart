import 'package:mobile_app/features/auth/domain/auth_session.dart';
import 'package:mobile_app/features/profile/domain/profile_repository.dart';
import 'package:mobile_app/features/profile/domain/user_profile.dart';

class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({
    this.profile = const UserProfile(
      id: 'user-1',
      name: 'Rider',
      email: 'person@example.com',
    ),
  });

  UserProfile? profile;
  String? completedName;
  String? completedForUserId;
  Object? findError;

  @override
  Future<UserProfile?> findByAuthUserId(String authUserId) async {
    if (findError case final error?) throw error;
    final current = profile;
    return current?.id == authUserId ? current : null;
  }

  @override
  Future<void> completeMyProfile({
    required AuthSession session,
    required String name,
  }) async {
    completedName = name;
    completedForUserId = session.user.id;
    profile = UserProfile(
      id: session.user.id,
      name: name,
      email: session.user.email ?? '',
    );
  }
}
