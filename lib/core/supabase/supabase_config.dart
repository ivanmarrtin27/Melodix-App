/// Datos públicos del proyecto Supabase. La clave publicable puede ir en el cliente.
/// La clave de YouTube Data API vive solo en secretos de la Edge Function.
abstract final class SupabaseConfig {
  static const String url = 'https://dcbpqkabfkcodwakgykl.supabase.co';

  /// Clave publicable del proyecto. No es la service role ni una clave de YouTube.
  static const String publishableKey =
      'sb_publishable_IBTdH19CxiSRbhWfIHBQuQ_I_1pk3qT';
}
