import 'app_notification.dart';

abstract interface class NotificationRepository {
  Future<List<AppNotification>> findForUser(String userId);

  Future<void> markRead({
    required String notificationId,
    required String userId,
  });
}
