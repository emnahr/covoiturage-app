import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/errors/app_exception.dart';
import 'package:mobile_app/features/rides/data/available_ride_mapper.dart';

void main() {
  test('maps fields from the supplied trajets schema', () {
    final ride = AvailableRideMapper.fromRow({
      'id': 'ride-1',
      'depart': 'Tunis',
      'arrivee': 'Sousse',
      'date_heure': '2026-12-11T08:30:00',
      'places_totales': 3,
      'places_restantes': 2,
      'frais': 12,
    });

    expect(ride.id, 'ride-1');
    expect(ride.departure, 'Tunis');
    expect(ride.destination, 'Sousse');
    expect(ride.departureAt, DateTime(2026, 12, 11, 8, 30));
    expect(ride.totalSeats, 3);
    expect(ride.availableSeats, 2);
    expect(ride.fee, 12);
  });

  test('rejects malformed rows rather than hiding backend data errors', () {
    expect(
      () => AvailableRideMapper.fromRow({
        'id': 'ride-1',
        'depart': 'Tunis',
        'arrivee': 'Sousse',
        'date_heure': 'not-a-date',
        'places_totales': 3,
        'places_restantes': 2,
        'frais': 12,
      }),
      throwsA(isA<DatabaseAppException>()),
    );
  });
}
