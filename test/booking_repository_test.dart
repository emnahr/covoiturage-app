import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/network/database_client.dart';
import 'package:mobile_app/features/bookings/data/supabase_booking_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('reservation creation calls the atomic booking RPC contract', () async {
    final database = _FakeDatabase({
      'wassalni_reserver_trajet': 'reservation-1',
    });
    final repository = SupabaseBookingRepository(database);

    final id = await repository.reserveRide(rideId: 'trip-1', seats: 2);

    expect(id, 'reservation-1');
    expect(database.calls.single.function, 'wassalni_reserver_trajet');
    expect(database.calls.single.params, {
      'p_trajet_id': 'trip-1',
      'p_nombre_places': 2,
    });
  });

  test(
    'driver decision and boarding validation use the specified RPCs',
    () async {
      final database = _FakeDatabase({
        'wassalni_decider_reservation': null,
        'wassalni_verifier_embarquement': true,
      });
      final repository = SupabaseBookingRepository(database);

      await repository.decideReservation(
        reservationId: 'reservation-1',
        decision: 'accepter',
      );
      final boarded = await repository.verifyBoarding(
        reservationId: 'reservation-1',
        secret: 'secret-code',
      );

      expect(boarded, isTrue);
      expect(database.calls.map((call) => call.function), [
        'wassalni_decider_reservation',
        'wassalni_verifier_embarquement',
      ]);
      expect(database.calls[0].params, {
        'p_reservation_id': 'reservation-1',
        'p_decision': 'accepter',
      });
      expect(database.calls[1].params, {
        'p_reservation_id': 'reservation-1',
        'p_code_secret': 'secret-code',
      });
    },
  );

  test(
    'reservation read RPC maps the supplied reservation response fields',
    () async {
      final database = _FakeDatabase({
        'wassalni_mes_reservations': [
          {
            'id': 'reservation-1',
            'trajet_id': 'trip-1',
            'depart': 'Tunis',
            'arrivee': 'Sousse',
            'date_heure': '2026-12-12T08:30:00Z',
            'frais': 12,
            'nombre_places': 2,
            'statut': 'en_attente',
            'created_at': '2026-12-10T18:00:00Z',
            'embarquee_at': null,
          },
        ],
      });

      final reservations = await SupabaseBookingRepository(database)
          .findMyReservations();

      expect(reservations, hasLength(1));
      expect(reservations.single.tripId, 'trip-1');
      expect(reservations.single.seats, 2);
      expect(reservations.single.status, 'en_attente');
    },
  );
}

class _FakeDatabase implements DatabaseClient {
  _FakeDatabase(this.responses);

  final Map<String, Object?> responses;
  final List<_RpcCall> calls = [];

  @override
  SupabaseQueryBuilder from(String table) =>
      throw UnsupportedError('Table access is not expected in this test.');

  @override
  Future<Object?> rpc(String function, {Map<String, dynamic>? params}) async {
    calls.add(_RpcCall(function, params));
    return responses[function];
  }
}

class _RpcCall {
  const _RpcCall(this.function, this.params);

  final String function;
  final Map<String, dynamic>? params;
}
