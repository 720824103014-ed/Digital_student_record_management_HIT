/// Configuration for Supabase PostgreSQL and Storage integration.
///
/// Provide values via `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`
/// or replace the default empty strings when connecting your Supabase project.
class SupabaseConfig {
  const SupabaseConfig._();

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static const String avatarsBucket = 'student-avatars';
  static const String certificatesBucket = 'certificates';

  static bool get isConfigured =>
      supabaseUrl.trim().isNotEmpty && supabaseAnonKey.trim().isNotEmpty;
}
