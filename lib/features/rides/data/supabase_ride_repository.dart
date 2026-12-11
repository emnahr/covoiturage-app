import '../../../core/errors/app_exception.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../../../core/network/database_client.dart';
import '../domain/available_ride.dart';
import '../domain/ride_repository.dart';
import 'available_ride_mapper.dart';

final class SupabaseRideRepository implements RideRepository {
  const SupabaseRideRepository(this._database);

  final DatabaseClient _database;

  @override
  Future<List<AvailableRide>> findUpcomingAvailable({
    required DateTime from,
    int limit = 5,
  }) async {
    try {
      final result = await _database
          .from('trajets')
          .select(
            'id, conducteur_id, depart, arrivee, date_heure, places_totales, '
            'places_restantes, frais',
          )
          .eq('statut', 'actif')
          .gt('places_restantes', 0)
          .gte('date_heure', from.toUtc().toIso8601String())
          .order('date_heure')
          .limit(limit);

      return result.map(AvailableRideMapper.fromRow).toList(growable: false);
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }

  @override
  Future<List<AvailableRide>> search({
    String? departure,
    String? destination,
    DateTime? date,
  }) async {
    try {
      var query = _database
          .from('trajets')
          .select(
            'id, conducteur_id, depart, arrivee, date_heure, places_totales, '
            'places_restantes, frais',
          )
          .eq('statut', 'actif')
          .gt('places_restantes', 0)
          .gte('date_heure', DateTime.now().toUtc().toIso8601String());
      final departureFilter = departure?.trim();
      final destinationFilter = destination?.trim();
      if (departureFilter != null && departureFilter.isNotEmpty) {
        query = query.ilike('depart', '%$departureFilter%');
      }
      if (destinationFilter != null && destinationFilter.isNotEmpty) {
        query = query.ilike('arrivee', '%$destinationFilter%');
      }
      if (date != null) {
        final start = DateTime(date.year, date.month, date.day).toUtc();
        final end = start.add(const Duration(days: 1));
        query = query
            .gte('date_heure', start.toIso8601String())
            .lt('date_heure', end.toIso8601String());
      }
      final result = await query.order('date_heure').limit(100);
      return result.map(AvailableRideMapper.fromRow).toList(growable: false);
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }

  @override
  Future<AvailableRide> findById(String rideId) async {
    try {
      final result = await _database
          .from('trajets')
          .select(
            'id, conducteur_id, depart, arrivee, date_heure, places_totales, '
            'places_restantes, frais',
          )
          .eq('id', rideId)
          .single();
      return AvailableRideMapper.fromRow(result);
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }

  @override
  Future<List<AvailableRide>> findMyTrips(String driverId) async {
    try {
      final result = await _database
          .from('trajets')
          .select(
            'id, conducteur_id, depart, arrivee, date_heure, places_totales, '
            'places_restantes, frais, statut',
          )
          .eq('conducteur_id', driverId)
          .order('date_heure', ascending: false)
          .limit(100);
      return result.map(AvailableRideMapper.fromRow).toList(growable: false);
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }

  @override
  Future<String> publish({
    required String departure,
    required String destination,
    required DateTime departureAt,
    required int seats,
    required double fee,
  }) async {
    try {
      final result = await _database.rpc(
        'wassalni_publier_trajet',
        params: {
          'p_depart': departure.trim(),
          'p_arrivee': destination.trim(),
          'p_date_heure': departureAt.toUtc().toIso8601String(),
          'p_places_totales': seats,
          'p_frais': fee,
        },
      );
      if (result is String && result.isNotEmpty) return result;
      throw const DatabaseAppException(
        'The trip publishing function returned an invalid identifier.',
        code: 'RIDE_ID_INVALID',
      );
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }
}
