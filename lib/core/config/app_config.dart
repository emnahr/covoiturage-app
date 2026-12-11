class AppConfig {
  const AppConfig({
    required this.supabaseUrl,
    required this.supabasePublishableKey,
  });

  const AppConfig.fromEnvironment()
    : supabaseUrl = const String.fromEnvironment(
        'SUPABASE_URL',
        defaultValue: 'https://pkccgbiqoomvjxompfto.supabase.co',
      ),
      supabasePublishableKey = const String.fromEnvironment(
        'SUPABASE_PUBLISHABLE_KEY',
        defaultValue: 'sb_publishable_Yt1gx1k3CCxKo6qldJgS1Q_FuYNlAjG',
      );

  final String supabaseUrl;
  final String supabasePublishableKey;

  bool get hasSupabaseConfiguration =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.trim().isNotEmpty;

  bool get hasPartialSupabaseConfiguration =>
      supabasePublishableKey.trim().isNotEmpty && supabaseUrl.trim().isEmpty;
}
