import '../../bookings/domain/booking_repository.dart';
import '../../bookings/domain/ride_reservation.dart';
import '../../rides/domain/available_ride.dart';
import '../../rides/domain/ride_repository.dart';
import '../domain/activity_item.dart';
import '../domain/activity_repository.dart';

final class CompositeActivityRepository implements ActivityRepository {
  const CompositeActivityRepository(this._bookings, this._rides);

  final BookingRepository _bookings;
  final RideRepository _rides;

  @override
  Future<List<ActivityItem>> findForUser(String userId) async {
    final reservations = await _bookings.findMyReservations();
    final trips = await _rides.findMyTrips(userId);

    final items = <ActivityItem>[
      ...reservations.map(_fromReservation),
      ...trips.map(_fromTrip),
    ]..sort((first, second) => second.departureAt.compareTo(first.departureAt));

    return List.unmodifiable(items);
  }

  static ActivityItem _fromReservation(RideReservation reservation) =>
      ActivityItem(
        id: reservation.id,
        kind: ActivityKind.passengerReservation,
        departure: reservation.departure,
        destination: reservation.destination,
        departureAt: reservation.departureAt,
        status: reservation.status,
        seats: reservation.seats,
        fee: reservation.fee,
      );

  static ActivityItem _fromTrip(AvailableRide trip) => ActivityItem(
    id: trip.id,
    kind: ActivityKind.driverTrip,
    departure: trip.departure,
    destination: trip.destination,
    departureAt: trip.departureAt,
    status: trip.status,
    seats: trip.totalSeats,
    fee: trip.fee,
  );
}
