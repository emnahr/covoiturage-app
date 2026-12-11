import '../../../core/errors/app_exception.dart';
import '../domain/available_ride.dart';

abstract final class AvailableRideMapper {
  static AvailableRide fromRow(Map<String, dynamic> row) {
    final driverId = row['conducteur_id'];
    if (driverId != null && driverId is! String) {
      throw const DatabaseAppException(
        'The ride driver identifier is invalid.',
        code: 'RIDE_DRIVER_ID_INVALID',
      );
    }

    final id = _requiredString(row, 'id');
    final departure = _requiredString(row, 'depart');
    final destination = _requiredString(row, 'arrivee');
    final departureAtValue = _requiredString(row, 'date_heure');
    final totalSeats = _requiredInt(row, 'places_totales');
    final availableSeats = _requiredInt(row, 'places_restantes');
    final feeValue = row['frais'];
    final statusValue = row['statut'];
    if (statusValue != null && statusValue is! String) {
      throw const DatabaseAppException(
        'The ride status is invalid.',
        code: 'RIDE_STATUS_INVALID',
      );
    }

    if (feeValue is! num || !feeValue.isFinite) {
      throw const DatabaseAppException(
        'The ride fee is missing or invalid.',
        code: 'RIDE_FEE_INVALID',
      );
    }

    final DateTime departureAt;
    try {
      departureAt = DateTime.parse(departureAtValue).toLocal();
    } on FormatException catch (error) {
      throw DatabaseAppException(
        'The ride departure time is invalid.',
        code: 'RIDE_DATETIME_INVALID',
        cause: error,
      );
    }

    return AvailableRide(
      id: id,
      driverId: driverId as String?,
      departure: departure,
      destination: destination,
      departureAt: departureAt,
      totalSeats: totalSeats,
      availableSeats: availableSeats,
      fee: feeValue.toDouble(),
      status: statusValue ?? 'actif',
    );
  }

  static String _requiredString(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value is String && value.trim().isNotEmpty) return value;
    throw DatabaseAppException(
      'The ride field "$key" is missing or invalid.',
      code: 'RIDE_FIELD_INVALID',
    );
  }

  static int _requiredInt(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value is int) return value;
    throw DatabaseAppException(
      'The ride field "$key" is missing or invalid.',
      code: 'RIDE_FIELD_INVALID',
    );
  }
}
