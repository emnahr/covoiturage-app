import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/config/app_config.dart';
import 'package:mobile_app/core/errors/app_exception.dart';
import 'package:mobile_app/core/errors/supabase_error_mapper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('AppConfig', () {
    test(
      'uses the supplied project URL and client publishable key by default',
      () {
        const config = AppConfig.fromEnvironment();

        expect(config.supabaseUrl, 'https://pkccgbiqoomvjxompfto.supabase.co');
        expect(config.hasSupabaseConfiguration, isTrue);
      },
    );

    test('requires a publishable key before enabling Supabase', () {
      const config = AppConfig(
        supabaseUrl: 'https://project.supabase.co',
        supabasePublishableKey: '',
      );

      expect(config.hasSupabaseConfiguration, isFalse);
      expect(config.hasPartialSupabaseConfiguration, isFalse);
    });

    test('enables Supabase when URL and publishable key are supplied', () {
      const config = AppConfig(
        supabaseUrl: 'https://project.supabase.co',
        supabasePublishableKey: 'public-key',
      );

      expect(config.hasSupabaseConfiguration, isTrue);
      expect(config.hasPartialSupabaseConfiguration, isFalse);
    });

    test('rejects a key when the project URL is missing', () {
      const config = AppConfig(
        supabaseUrl: '',
        supabasePublishableKey: 'public-key',
      );

      expect(config.hasSupabaseConfiguration, isFalse);
      expect(config.hasPartialSupabaseConfiguration, isTrue);
    });
  });

  group('SupabaseErrorMapper', () {
    test('preserves structured auth error fields', () {
      const source = AuthApiException(
        'Invalid credentials',
        statusCode: '400',
        code: 'invalid_credentials',
      );

      final mapped = SupabaseErrorMapper.map(source);

      expect(mapped, isA<AuthenticationAppException>());
      final authError = mapped as AuthenticationAppException;
      expect(authError.message, 'Invalid credentials');
      expect(authError.statusCode, '400');
      expect(authError.code, 'invalid_credentials');
      expect(authError.cause, same(source));
    });

    test(
      'preserves database error fields without suppressing policy errors',
      () {
        const source = PostgrestException(
          message: 'Not allowed',
          code: '42501',
          details: 'row-level security policy',
          hint: 'Check the row policy',
        );

        final mapped = SupabaseErrorMapper.map(source);

        expect(mapped, isA<DatabaseAppException>());
        final databaseError = mapped as DatabaseAppException;
        expect(databaseError.code, '42501');
        expect(databaseError.details, 'row-level security policy');
        expect(databaseError.hint, 'Check the row policy');
      },
    );

    test('maps transport failures to a network error', () {
      final mapped = SupabaseErrorMapper.map(
        const SocketException('No route to host'),
      );

      expect(mapped, isA<NetworkAppException>());
    });
  });
}
