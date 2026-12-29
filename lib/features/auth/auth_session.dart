/// Sesión en memoria hasta configurar Supabase Auth.
class AuthSession {
  const AuthSession({required this.email, this.displayName});

  /// Identificador de acceso: demo `admin` o un correo normalizado.
  final String email;

  /// Nombre local opcional que se muestra en Perfil. No es un campo de cuenta real.
  final String? displayName;

  /// Primera letra de [email] (`admin` → `A`; correo → el primer carácter).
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
