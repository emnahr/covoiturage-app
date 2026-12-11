import 'available_ride.dart';

abstract interface class RideRepository {
  Future<List<AvailableRide>> findUpcomingAvailable({
    required DateTime from,
    int limit = 5,
  });
}
