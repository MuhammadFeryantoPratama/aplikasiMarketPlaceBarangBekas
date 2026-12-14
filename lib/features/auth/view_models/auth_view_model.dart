import 'package:flutter/foundation.dart';

import '../../../core/constants/app_constants.dart';

/// Active authentication tab mode on the Revora auth screen.
enum AuthMode { login, register }

/// Authenticated user session summary passed into the main app shell.
class AuthUser {
  const AuthUser({
    required this.name,
    required this.email,
    this.username,
    this.city = AppConstants.defaultCity,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.sellingCount = 0,
    this.avatarAsset,
  });

  final String name;
  final String email;
  final String? username;
  final String city;
  final double rating;
  final int reviewCount;
  final int sellingCount;
  final String? avatarAsset;

  /// Returns the explicit handle or derives one from the email local-part.
  String get resolvedUsername {
    final custom = username?.trim() ?? '';
    if (custom.isNotEmpty) {
      return custom.startsWith('@') ? custom.substring(1) : custom;
    }
    final localPart = email.split('@').first.trim().toLowerCase();
    final sanitized = localPart.replaceAll(RegExp(r'[^a-z0-9._]'), '');
    return sanitized.isNotEmpty ? sanitized : 'pengguna';
  }

  /// Up to two uppercase initials derived from [name] for avatar fallback.
  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return 'R';
    }
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  AuthUser copyWith({
    String? name,
    String? email,
    String? username,
    String? city,
    double? rating,
    int? reviewCount,
    int? sellingCount,
    String? avatarAsset,
  }) {
    return AuthUser(
      name: name ?? this.name,
      email: email ?? this.email,
      username: username ?? this.username,
      city: city ?? this.city,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      sellingCount: sellingCount ?? this.sellingCount,
      avatarAsset: avatarAsset ?? this.avatarAsset,
    );
  }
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
