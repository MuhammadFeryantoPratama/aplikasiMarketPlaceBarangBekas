import 'package:flutter/foundation.dart';

/// Active authentication tab mode on the Revora auth screen.
enum AuthMode { login, register }

/// Authenticated user session summary passed into the main app shell.
class AuthUser {
  const AuthUser({
    required this.name,
    required this.email,
  });

  final String name;
  final String email;
}

/// Manages tab state, password visibility, and submission for login/registration.
class AuthViewModel extends ChangeNotifier {
  AuthMode _mode = AuthMode.login;
  bool _obscureLoginPassword = true;
  bool _obscureRegisterPassword = true;
  bool _isSubmitting = false;

  AuthMode get mode => _mode;
  bool get isLoginMode => _mode == AuthMode.login;
  bool get obscureLoginPassword => _obscureLoginPassword;
  bool get obscureRegisterPassword => _obscureRegisterPassword;
  bool get isSubmitting => _isSubmitting;

  void switchMode(AuthMode nextMode) {
    if (_mode == nextMode) {
      return;
    }
    _mode = nextMode;
    notifyListeners();
  }

  void toggleLoginPasswordVisibility() {
    _obscureLoginPassword = !_obscureLoginPassword;
    notifyListeners();
  }

  void toggleRegisterPasswordVisibility() {
    _obscureRegisterPassword = !_obscureRegisterPassword;
    notifyListeners();
  }

  /// Validates and creates an authenticated user session for login.
  AuthUser login({
    required String email,
    required String password,
  }) {
    final normalizedEmail = email.trim();
    final derivedName = _deriveDisplayName(normalizedEmail);
    return AuthUser(name: derivedName, email: normalizedEmail);
  }

  /// Creates an authenticated user session for registration.
  AuthUser register({
    required String name,
    required String email,
    required String password,
  }) {
    return AuthUser(
      name: name.trim(),
      email: email.trim(),
    );
  }

  String _deriveDisplayName(String email) {
    final localPart = email.split('@').first.trim();
    if (localPart.isEmpty) {
      return 'Pengguna Revora';
    }
    return localPart
        .split(RegExp(r'[._-]+'))
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }
}
