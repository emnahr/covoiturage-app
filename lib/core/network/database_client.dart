import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class DatabaseClient {
  SupabaseQueryBuilder from(String table);

  Future<Object?> rpc(String function, {Map<String, dynamic>? params});
}

final class SupabaseDatabaseClient implements DatabaseClient {
  const SupabaseDatabaseClient(this._client);

  final SupabaseClient _client;

  @override
  SupabaseQueryBuilder from(String table) => _client.from(table);

  @override
  Future<Object?> rpc(String function, {Map<String, dynamic>? params}) async {
    return await _client.rpc(function, params: params);
  }
}
