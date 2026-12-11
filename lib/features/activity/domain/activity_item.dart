enum ActivityKind { passengerReservation, driverTrip }

class ActivityItem {
  const ActivityItem({
    required this.id,
    required this.kind,
    required this.departure,
    required this.destination,
    required this.departureAt,
    required this.status,
    required this.seats,
    required this.fee,
  });

  final String id;
  final ActivityKind kind;
  final String departure;
  final String destination;
  final DateTime departureAt;
  final String status;
  final int seats;
  final double fee;

  bool get isUpcoming =>
      departureAt.isAfter(DateTime.now()) && status != 'annulee';
}
