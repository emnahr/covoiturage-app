import '../../../core/errors/app_exception.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../../../core/network/database_client.dart';
import '../domain/booking_repository.dart';
import '../domain/ride_reservation.dart';

final class SupabaseBookingRepository implements BookingRepository {
  const SupabaseBookingRepository(this._database);

  final DatabaseClient _database;

  @override
  Future<String> reserveRide({
    required String rideId,
    required int seats,
  }) async {
    try {
      final result = await _database.rpc(
        'wassalni_reserver_trajet',
        params: {'p_trajet_id': rideId, 'p_nombre_places': seats},
      );
      if (result is String && result.isNotEmpty) return result;
      throw const DatabaseAppException(
        'The booking function returned an invalid reservation identifier.',
        code: 'RESERVATION_ID_INVALID',
      );
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }

  @override
  Future<List<RideReservation>> findMyReservations() async {
    try {
      final rows = await _database.rpc('wassalni_mes_reservations');
      return _asRows(
        rows,
        'RESERVATION_LIST_INVALID',
      ).map(_reservationFromRow).toList(growable: false);
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }

  @override
  Future<List<DriverReservationRequest>> findDriverRequests() async {
    try {
      final rows = await _database.rpc('wassalni_lister_demandes_conducteur');
      return _asRows(
        rows,
        'DRIVER_REQUEST_LIST_INVALID',
      ).map(_driverRequestFromRow).toList(growable: false);
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }

  @override
  Future<void> decideReservation({
    required String reservationId,
    required String decision,
  }) async {
    try {
      await _database.rpc(
        'wassalni_decider_reservation',
        params: {'p_reservation_id': reservationId, 'p_decision': decision},
      );
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }

  @override
  Future<bool> verifyBoarding({
    required String reservationId,
    required String secret,
  }) async {
    try {
      final result = await _database.rpc(
        'wassalni_verifier_embarquement',
        params: {'p_reservation_id': reservationId, 'p_code_secret': secret},
      );
      if (result is bool) return result;
      throw const DatabaseAppException(
        'The boarding validation function returned an invalid response.',
        code: 'BOARDING_RESULT_INVALID',
      );
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }

  static List<Map<String, dynamic>> _asRows(Object? result, String code) {
    if (result is! List) {
      throw DatabaseAppException(
        'Supabase returned an invalid list.',
        code: code,
      );
    }
    return result
        .map((row) {
          if (row is! Map<String, dynamic>) {
            throw DatabaseAppException(
              'Supabase returned an invalid row.',
              code: code,
            );
          }
          return row;
        })
        .toList(growable: false);
  }

  static RideReservation _reservationFromRow(Map<String, dynamic> row) {
    return RideReservation(
      id: _string(row, 'id'),
      tripId: _string(row, 'trajet_id'),
      departure: _string(row, 'depart'),
      destination: _string(row, 'arrivee'),
      departureAt: _date(row, 'date_heure'),
      fee: _number(row, 'frais'),
      seats: _integer(row, 'nombre_places'),
      status: _string(row, 'statut'),
      createdAt: _date(row, 'created_at'),
      boardedAt: _optionalDate(row['embarquee_at']),
    );
  }

  static DriverReservationRequest _driverRequestFromRow(
    Map<String, dynamic> row,
  ) {
    return DriverReservationRequest(
      id: _string(row, 'id'),
      tripId: _string(row, 'trajet_id'),
      passengerId: _string(row, 'passager_id'),
      passengerName: _string(row, 'passager_nom'),
      departure: _string(row, 'depart'),
      destination: _string(row, 'arrivee'),
      departureAt: _date(row, 'date_heure'),
      seats: _integer(row, 'nombre_places'),
      status: _string(row, 'statut'),
      createdAt: _date(row, 'created_at'),
    );
  }

  static String _string(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value is String && value.isNotEmpty) return value;
    throw DatabaseAppException(
      'The backend field "$key" is missing or invalid.',
      code: 'BOOKING_FIELD_INVALID',
    );
  }

  static int _integer(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value is int) return value;
    throw DatabaseAppException(
      'The backend field "$key" is missing or invalid.',
      code: 'BOOKING_FIELD_INVALID',
    );
  }

  static double _number(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value is num && value.isFinite) return value.toDouble();
    throw DatabaseAppException(
      'The backend field "$key" is missing or invalid.',
      code: 'BOOKING_FIELD_INVALID',
    );
  }

  static DateTime _date(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value is! String) {
      throw DatabaseAppException(
        'The backend field "$key" is missing or invalid.',
        code: 'BOOKING_FIELD_INVALID',
      );
    }
    try {
      return DateTime.parse(value).toLocal();
    } on FormatException catch (error) {
      throw DatabaseAppException(
        'The backend field "$key" is not a valid date.',
        code: 'BOOKING_DATE_INVALID',
        cause: error,
      );
    }
  }

  static DateTime? _optionalDate(Object? value) {
    if (value == null) return null;
    if (value is! String) {
      throw const DatabaseAppException(
        'The boarding date returned by the backend is invalid.',
        code: 'BOOKING_DATE_INVALID',
      );
    }
    try {
      return DateTime.parse(value);
    } on FormatException catch (error) {
      throw DatabaseAppException(
        'The boarding date returned by the backend is invalid.',
        code: 'BOOKING_DATE_INVALID',
        cause: error,
      );
    }
  }
}
