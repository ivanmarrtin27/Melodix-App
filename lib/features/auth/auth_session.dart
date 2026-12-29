/// In-memory session used until Supabase Auth is configured.
class AuthSession {
  const AuthSession({required this.email, this.displayName});

  /// Login identifier: demo `admin` or a normalized email.
  final String email;

  /// Optional local name shown on Profile. Not a real account field.
  final String? displayName;

  /// First letter of [email] (`admin` → `A`, email → first character).
  String get avatarInitial {
    final value = email.trim();
    if (value.isEmpty) {
      return '?';
    }
    return value.substring(0, 1).toUpperCase();
  }

  String get visibleName {
    final name = displayName?.trim() ?? '';
    return name.isEmpty ? email : name;
  }

  AuthSession copyWith({String? displayName, bool clearDisplayName = false}) {
    return AuthSession(
      email: email,
      displayName: clearDisplayName ? null : (displayName ?? this.displayName),
    );
  }
}
