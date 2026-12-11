import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/utils/app_logger.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _installErrorHandlers();

  const config = AppConfig.fromEnvironment();
  if (config.hasPartialSupabaseConfiguration) {
    throw StateError(
      'SUPABASE_URL must be configured when SUPABASE_PUBLISHABLE_KEY is provided.',
    );
  }

  if (config.hasSupabaseConfiguration) {
    final url = Uri.tryParse(config.supabaseUrl);
    if (url == null ||
        !url.hasAuthority ||
        (url.scheme != 'https' && url.scheme != 'http')) {
      throw ArgumentError.value(
        config.supabaseUrl,
        'SUPABASE_URL',
        'Expected an absolute http(s) URL.',
      );
    }

    await Supabase.initialize(
      url: config.supabaseUrl,
      publishableKey: config.supabasePublishableKey,
    );
    AppLogger.info('Supabase initialized from runtime configuration.');
  } else {
    AppLogger.warning(
      'SUPABASE_PUBLISHABLE_KEY is missing. Supabase-backed operations are unavailable.',
    );
  }

  runApp(const ProviderScope(child: WassalniApp()));
}

void _installErrorHandlers() {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    AppLogger.error(
      'Flutter framework error',
      details.exception,
      details.stack ?? StackTrace.current,
    );
  };

  PlatformDispatcher.instance.onError = (error, stackTrace) {
    AppLogger.error('Uncaught platform error', error, stackTrace);
    return false;
  };
}
