import '../../../core/errors/app_exception.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../../../core/network/database_client.dart';
import '../domain/app_notification.dart';
import '../domain/notification_repository.dart';

final class SupabaseNotificationRepository implements NotificationRepository {
  const SupabaseNotificationRepository(this._database);

  final DatabaseClient _database;

  @override
  Future<List<AppNotification>> findForUser(String userId) async {
    try {
      final rows = await _database
          .from('notifications')
          .select('id, type, title, message, payload, created_at, read_at')
          .eq('recipient_id', userId)
          .order('created_at', ascending: false)
          .limit(100);
      return rows.map(_fromRow).toList(growable: false);
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }

  @override
  Future<void> markRead({
    required String notificationId,
    required String userId,
  }) async {
    try {
      await _database
          .from('notifications')
          .update({'read_at': DateTime.now().toUtc().toIso8601String()})
          .eq('id', notificationId)
          .eq('recipient_id', userId);
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }

  static AppNotification _fromRow(Map<String, dynamic> row) {
    final rawPayload = row['payload'];
    final payload = rawPayload is Map
        ? Map<String, dynamic>.from(rawPayload)
        : <String, dynamic>{};
    return AppNotification(
      id: _string(row, 'id'),
      type: _string(row, 'type'),
      title: _string(row, 'title'),
      message: _string(row, 'message'),
      payload: payload,
      createdAt: _date(row, 'created_at')!,
      readAt: _date(row, 'read_at'),
    );
  }

  static String _string(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value is String && value.isNotEmpty) return value;
    throw DatabaseAppException(
      'The notification field "$key" is missing or invalid.',
      code: 'NOTIFICATION_FIELD_INVALID',
    );
  }

  static DateTime? _date(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value == null) return null;
    if (value is! String) {
      throw DatabaseAppException(
        'The notification field "$key" is invalid.',
        code: 'NOTIFICATION_DATE_INVALID',
      );
    }
    try {
      return DateTime.parse(value);
    } on FormatException catch (error) {
      throw DatabaseAppException(
        'The notification field "$key" is invalid.',
        code: 'NOTIFICATION_DATE_INVALID',
        cause: error,
      );
    }
  }
}
