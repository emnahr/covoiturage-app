import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../bookings/presentation/booking_providers.dart';
import '../../rides/presentation/ride_providers.dart';
import '../data/composite_activity_repository.dart';
import '../domain/activity_item.dart';
import '../domain/activity_repository.dart';

final activityRepositoryProvider = Provider<ActivityRepository>((ref) {
  return CompositeActivityRepository(
    ref.watch(bookingRepositoryProvider),
    ref.watch(rideRepositoryProvider),
  );
});

final activityProvider = FutureProvider.family<List<ActivityItem>, String>((
  ref,
  userId,
) {
  return ref.watch(activityRepositoryProvider).findForUser(userId);
});
