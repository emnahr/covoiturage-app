import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/supabase_client_provider.dart';
import '../data/supabase_booking_repository.dart';
import '../domain/booking_repository.dart';
import '../domain/ride_reservation.dart';

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  final database = ref.watch(databaseClientProvider);
  if (database == null) throw const BackendConfigurationException();
  return SupabaseBookingRepository(database);
});

final myReservationsProvider = FutureProvider<List<RideReservation>>((ref) {
  return ref.watch(bookingRepositoryProvider).findMyReservations();
});

final driverRequestsProvider = FutureProvider<List<DriverReservationRequest>>((
  ref,
) {
  return ref.watch(bookingRepositoryProvider).findDriverRequests();
});
