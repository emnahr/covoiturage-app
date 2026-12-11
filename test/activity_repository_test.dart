import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/features/activity/data/composite_activity_repository.dart';
import 'package:mobile_app/features/activity/domain/activity_item.dart';
import 'package:mobile_app/features/bookings/domain/booking_repository.dart';
import 'package:mobile_app/features/bookings/domain/ride_reservation.dart';
import 'package:mobile_app/features/rides/domain/available_ride.dart';
import 'package:mobile_app/features/rides/domain/ride_repository.dart';

void main() {
  test(
    'activity combines owned trips and reservations by departure time',
    () async {
      final repository = CompositeActivityRepository(
        _BookingRepository([
          RideReservation(
            id: 'reservation-1',
            tripId: 'trip-1',
            departure: 'Tunis',
            destination: 'Sousse',
            departureAt: DateTime(2026, 12, 12, 8),
            fee: 10,
            seats: 2,
            status: 'en_attente',
            createdAt: DateTime(2026, 12, 1),
          ),
        ]),
        _RideRepository([
          AvailableRide(
            id: 'trip-2',
            departure: 'Sousse',
            destination: 'Tunis',
            departureAt: DateTime(2026, 12, 13, 9),
            totalSeats: 3,
            availableSeats: 3,
            fee: 8,
          ),
        ]),
      );

      final activity = await repository.findForUser('user-1');

      expect(activity.map((item) => item.id), ['trip-2', 'reservation-1']);
      expect(activity.first.kind, ActivityKind.driverTrip);
      expect(activity.last.kind, ActivityKind.passengerReservation);
    },
  );
}

class _BookingRepository implements BookingRepository {
  _BookingRepository(this.reservations);

  final List<RideReservation> reservations;

  @override
  Future<List<RideReservation>> findMyReservations() async => reservations;

  @override
  Future<String> reserveRide({required String rideId, required int seats}) =>
      throw UnimplementedError();

  @override
  Future<List<DriverReservationRequest>> findDriverRequests() =>
      throw UnimplementedError();

  @override
  Future<void> decideReservation({
    required String reservationId,
    required String decision,
  }) => throw UnimplementedError();

  @override
  Future<bool> verifyBoarding({
    required String reservationId,
    required String secret,
  }) => throw UnimplementedError();
}

class _RideRepository implements RideRepository {
  _RideRepository(this.trips);

  final List<AvailableRide> trips;

  @override
  Future<List<AvailableRide>> findMyTrips(String driverId) async => trips;

  @override
  Future<List<AvailableRide>> findUpcomingAvailable({
    required DateTime from,
    int limit = 5,
  }) => throw UnimplementedError();

  @override
  Future<List<AvailableRide>> search({
    String? departure,
    String? destination,
    DateTime? date,
  }) => throw UnimplementedError();

  @override
  Future<AvailableRide> findById(String rideId) => throw UnimplementedError();

  @override
  Future<String> publish({
    required String departure,
    required String destination,
    required DateTime departureAt,
    required int seats,
    required double fee,
  }) => throw UnimplementedError();
}
