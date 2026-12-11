import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/supabase_client_provider.dart';
import '../data/supabase_ride_repository.dart';
import '../domain/ride_repository.dart';

final rideRepositoryProvider = Provider<RideRepository>((ref) {
  final database = ref.watch(databaseClientProvider);
  if (database == null) throw const BackendConfigurationException();
  return SupabaseRideRepository(database);
});
