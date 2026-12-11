import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/supabase_client_provider.dart';
import '../../auth/presentation/auth_providers.dart';
import '../data/supabase_notification_repository.dart';
import '../domain/app_notification.dart';
import '../domain/notification_repository.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final database = ref.watch(databaseClientProvider);
  if (database == null) throw const BackendConfigurationException();
  return SupabaseNotificationRepository(database);
});

final notificationsProvider = FutureProvider<List<AppNotification>>((
  ref,
) async {
  final session = await ref.watch(authSessionProvider.future);
  if (session == null) return const [];
  return ref.watch(notificationRepositoryProvider).findForUser(session.user.id);
});
