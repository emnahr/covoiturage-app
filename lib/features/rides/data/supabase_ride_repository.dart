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
            'id, depart, arrivee, date_heure, places_totales, '
            'places_restantes, frais',
          )
          .eq('statut', 'actif')
          .gt('places_restantes', 0)
          .gte('date_heure', from.toIso8601String())
          .order('date_heure')
          .limit(limit);

      return result.map(AvailableRideMapper.fromRow).toList(growable: false);
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }
}
