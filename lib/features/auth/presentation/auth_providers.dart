import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/supabase_client_provider.dart';
import '../data/supabase_auth_repository.dart';
import '../data/supabase_auth_service.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_session.dart';

final supabaseAuthServiceProvider = Provider<SupabaseAuthService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) throw const BackendConfigurationException();

  return SupabaseAuthService(client);
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return SupabaseAuthRepository(ref.watch(supabaseAuthServiceProvider));
});

final authSessionProvider = StreamProvider<AuthSession?>((ref) {
  final config = ref.watch(appConfigProvider);
  if (!config.hasSupabaseConfiguration) {
    return Stream<AuthSession?>.error(const BackendConfigurationException());
  }

  try {
    return ref.watch(authRepositoryProvider).watchSession();
  } on AppException catch (error) {
    return Stream<AuthSession?>.error(error);
  }
});

final currentAuthSessionProvider = Provider<AuthSession?>((ref) {
  return ref.watch(authRepositoryProvider).currentSession;
});
