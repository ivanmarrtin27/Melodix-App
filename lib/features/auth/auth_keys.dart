import 'package:flutter/foundation.dart';

abstract final class AuthKeys {
  static const loginEmail = Key('login-email');
  static const loginPassword = Key('login-password');
  static const loginSubmit = Key('login-submit');
  static const loginGoogle = Key('login-google');
  static const loginGoRegister = Key('login-go-register');

  static const registerEmail = Key('register-email');
  static const registerPassword = Key('register-password');
  static const registerConfirm = Key('register-confirm');
  static const registerSubmit = Key('register-submit');
  static const registerGoogle = Key('register-google');
  static const registerGoLogin = Key('register-go-login');

  static const logout = Key('profile-logout');
  static const avatar = Key('profile-avatar');
  static const displayName = Key('profile-display-name');
  static const saveDisplayName = Key('profile-save-display-name');
  static const changePhoto = Key('profile-change-photo');
}
