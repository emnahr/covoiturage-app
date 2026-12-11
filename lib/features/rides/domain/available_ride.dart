class AvailableRide {
  const AvailableRide({
    required this.id,
    required this.departure,
    required this.destination,
    required this.departureAt,
    required this.totalSeats,
    required this.availableSeats,
    required this.fee,
    this.driverId,
    this.status = 'actif',
  });

  final String id;
  final String? driverId;
  final String departure;
  final String destination;
  final DateTime departureAt;
  final int totalSeats;
  final int availableSeats;
  final double fee;
  final String status;
}
