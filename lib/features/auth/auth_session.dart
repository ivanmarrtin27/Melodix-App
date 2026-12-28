/// In-memory session used until Supabase Auth is configured.
class AuthSession {
  const AuthSession({required this.email});

  final String email;
}
