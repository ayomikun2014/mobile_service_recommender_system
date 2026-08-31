/// Supabase backend configuration.
/// Replace placeholder values with your project's URL and Anonymous Key from Supabase Dashboard -> Settings -> API.
class SupabaseConfig {
  SupabaseConfig._();

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://your-project-ref.supabase.co',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'your-supabase-publishable-key',
  );

  static bool get isConfigured =>
      supabaseUrl != 'https://your-supabase-project.supabase.co' &&
      supabaseAnonKey != 'your-supabase-anon-key' &&
      supabaseUrl.isNotEmpty &&
      supabaseAnonKey.isNotEmpty;
}
