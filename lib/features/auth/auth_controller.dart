import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:melodix/features/auth/auth_session.dart';
import 'package:melodix/features/auth/auth_validators.dart';

/// Las cuentas mock viven solo en memoria de este proceso.
/// Las contraseñas no se hashean y nunca se envían a un backend.
///
/// En cada [build] se siembra una cuenta demo pública (`admin` / `admin`),
/// también tras un hot restart. No se persiste.
class AuthController extends Notifier<AuthSession?> {
  static const demoPassword = 'admin';

  final Map<String, String> _accounts = <String, String>{};

  @override
  AuthSession? build() {
    _accounts[AuthValidators.demoIdentifier] = demoPassword;
    return null;
  }

  bool get isAuthenticated => state != null;

  String? register({
    required String email,
    required String password,
    required String confirmPassword,
  }) {
    final emailError = AuthValidators.email(email);
    if (emailError != null) return emailError;
    final passwordError = AuthValidators.registerPassword(password);
    if (passwordError != null) return passwordError;
    final confirmError = AuthValidators.confirmPassword(
      confirmPassword,
      password,
    );
    if (confirmError != null) return confirmError;

    final normalized = email.trim().toLowerCase();
    if (_accounts.containsKey(normalized)) {
      return 'Ese correo ya está registrado';
    }

    _accounts[normalized] = password;
    state = AuthSession(email: normalized);
    return null;
  }

  String? login({required String identifier, required String password}) {
    final identifierError = AuthValidators.loginIdentifier(identifier);
    if (identifierError != null) return identifierError;
    final passwordError = AuthValidators.loginPassword(password);
    if (passwordError != null) return passwordError;

    final normalized = identifier.trim().toLowerCase();
    final stored = _accounts[normalized];
    if (stored == null || stored != password) {
      return 'Correo o contraseña incorrectos';
    }

    state = AuthSession(email: normalized);
    return null;
  }

  /// Atajo temporal de desarrollo: abre la misma sesión mock que `admin` / `admin`.
  /// No hay OAuth ni red. No usar en una fase de cuenta real.
  void signInAsDemoAdmin() {
    login(identifier: AuthValidators.demoIdentifier, password: demoPassword);
  }

  /// Guarda un nombre local opcional en la sesión mock.
  /// Un texto vacío borra el nombre. Devuelve un error en español o null.
  String? updateDisplayName(String raw) {
    final session = state;
    if (session == null) {
      return 'No hay sesión';
    }

    final trimmed = raw.trim();
    if (trimmed.length > 40) {
      return 'El nombre es demasiado largo';
    }

    state = session.copyWith(
      displayName: trimmed.isEmpty ? null : trimmed,
      clearDisplayName: trimmed.isEmpty,
    );
    return null;
  }

  void logout() {
    state = null;
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthSession?>(
  AuthController.new,
);
