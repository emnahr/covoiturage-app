class AvailableRide {
  const AvailableRide({
    required this.id,
    required this.departure,
    required this.destination,
    required this.departureAt,
    required this.totalSeats,
    required this.availableSeats,
    required this.fee,
  });

  final String id;
  final String departure;
  final String destination;
  final DateTime departureAt;
  final int totalSeats;
  final int availableSeats;
  final double fee;
}
