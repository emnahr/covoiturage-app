import 'activity_item.dart';

abstract interface class ActivityRepository {
  Future<List<ActivityItem>> findForUser(String userId);
}
