import 'available_ride.dart';

abstract interface class RideRepository {
  Future<List<AvailableRide>> findUpcomingAvailable({
    required DateTime from,
    int limit = 5,
  });

  Future<List<AvailableRide>> search({
    String? departure,
    String? destination,
    DateTime? date,
  });

  Future<AvailableRide> findById(String rideId);

  Future<List<AvailableRide>> findMyTrips(String driverId);

  Future<String> publish({
    required String departure,
    required String destination,
    required DateTime departureAt,
    required int seats,
    required double fee,
  });
}
