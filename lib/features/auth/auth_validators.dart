/// Comprobaciones locales de formulario para las pantallas mock de acceso. Sin llamadas de red.
abstract final class AuthValidators {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static const demoIdentifier = 'admin';

  static bool isDemoIdentifier(String? value) {
    return (value?.trim() ?? '').toLowerCase() == demoIdentifier;
  }

  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return 'Introduce un correo electrónico';
    }
    if (!_emailPattern.hasMatch(email)) {
      return 'El correo no es válido';
    }
    return null;
  }

  /// El acceso acepta el usuario demo `admin` (sin distinguir mayúsculas) o un correo válido.
  static String? loginIdentifier(String? value) {
    final identifier = value?.trim() ?? '';
    if (identifier.isEmpty) {
      return 'Introduce un usuario o correo';
    }
    if (isDemoIdentifier(identifier)) {
      return null;
    }
    if (!_emailPattern.hasMatch(identifier)) {
      return 'Introduce un usuario o correo válido';
    }
    return null;
  }

  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Introduce una contraseña';
    }
    return null;
  }

  static String? registerPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Introduce una contraseña';
    }
    if (value.length < 8) {
      return 'La contraseña debe tener al menos 8 caracteres';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Confirma la contraseña';
    }
    if (value != password) {
      return 'Las contraseñas no coinciden';
    }
    return null;
  }
}
