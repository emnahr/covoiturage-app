import 'ride_reservation.dart';

abstract interface class BookingRepository {
  Future<String> reserveRide({required String rideId, required int seats});

  Future<List<RideReservation>> findMyReservations();

  Future<List<DriverReservationRequest>> findDriverRequests();

  Future<void> decideReservation({
    required String reservationId,
    required String decision,
  });

  Future<bool> verifyBoarding({
    required String reservationId,
    required String secret,
  });
}
