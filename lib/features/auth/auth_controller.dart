import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:melodix/features/auth/auth_session.dart';
import 'package:melodix/features/auth/auth_validators.dart';

/// Mock accounts live only in memory for this process.
/// Passwords are not hashed and are never sent to a backend.
///
/// A public demo account (`admin` / `admin`) is seeded on every [build],
/// including after a hot restart. It is not persisted.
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

  /// Stores an optional local display name on the mock session.
  /// Empty input clears the name. Returns a Spanish error or null.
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
