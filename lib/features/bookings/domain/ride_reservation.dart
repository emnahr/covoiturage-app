class RideReservation {
  const RideReservation({
    required this.id,
    required this.tripId,
    required this.departure,
    required this.destination,
    required this.departureAt,
    required this.fee,
    required this.seats,
    required this.status,
    required this.createdAt,
    this.boardedAt,
  });

  final String id;
  final String tripId;
  final String departure;
  final String destination;
  final DateTime departureAt;
  final double fee;
  final int seats;
  final String status;
  final DateTime createdAt;
  final DateTime? boardedAt;
}

class DriverReservationRequest {
  const DriverReservationRequest({
    required this.id,
    required this.tripId,
    required this.passengerId,
    required this.passengerName,
    required this.departure,
    required this.destination,
    required this.departureAt,
    required this.seats,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String tripId;
  final String passengerId;
  final String passengerName;
  final String departure;
  final String destination;
  final DateTime departureAt;
  final int seats;
  final String status;
  final DateTime createdAt;
}
