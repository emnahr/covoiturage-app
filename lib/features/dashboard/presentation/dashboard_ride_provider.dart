import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../rides/domain/available_ride.dart';
import '../../rides/presentation/ride_providers.dart';

final dashboardAvailableRidesProvider = FutureProvider<List<AvailableRide>>((
  ref,
) {
  return ref
      .watch(rideRepositoryProvider)
      .findUpcomingAvailable(from: DateTime.now());
});
