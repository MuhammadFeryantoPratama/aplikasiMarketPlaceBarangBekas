import 'dart:async';

import 'package:get/get.dart';

import '../models/auth_user.dart';
import '../services/revora_api_client.dart';

/// GetX MVC controller managing authentication state and active user session.
class AuthController extends GetxController {
  AuthController({
    this._apiClient,
    AuthUser? initialUser,
  }) {
    if (initialUser != null) {
      currentUser.value = initialUser;
      _apiClient?.authToken = initialUser.accessToken;
    }
  }

  final RevoraApiClient? _apiClient;

  final Rxn<AuthUser> currentUser = Rxn<AuthUser>();
  final Rx<AuthMode> mode = AuthMode.login.obs;
  final RxBool obscureLoginPassword = true.obs;
  final RxBool obscureRegisterPassword = true.obs;
  final RxBool isSubmitting = false.obs;

  bool get isAuthenticated => currentUser.value != null;
  bool get isLoginMode => mode.value == AuthMode.login;

  void switchMode(AuthMode nextMode) {
    mode.value = nextMode;
  }

  void toggleLoginPasswordVisibility() {
    obscureLoginPassword.toggle();
  }

  void toggleRegisterPasswordVisibility() {
    obscureRegisterPassword.toggle();
  }

  /// Authenticates via CI4 `/api/auth/login`, falling back locally if offline.
  Future<AuthUser> loginRemote({
    required String email,
    required String password,
  }) async {
    final client = _apiClient;
    if (client == null) {
      final user = login(email: email, password: password);
      currentUser.value = user;
      return user;
    }

    isSubmitting.value = true;
    try {
      final response = await client.post(
        '/auth/login',
        body: <String, dynamic>{
          'email': email.trim(),
          'password': password,
        },
      );
      final data = response['data'] as Map<String, dynamic>;
      final token = data['access_token']?.toString();
      client.authToken = token;
      final user = AuthUser.fromJson(
        data['user'] as Map<String, dynamic>,
        accessToken: token,
      );
      currentUser.value = user;
      return user;
    } on ApiConnectionException {
      final user = login(email: email, password: password);
      currentUser.value = user;
      return user;
    } finally {
      isSubmitting.value = false;
    }
  }

  /// Registers via CI4 `/api/auth/register`, falling back locally if offline.
  Future<AuthUser> registerRemote({
    required String name,
    required String email,
    required String password,
  }) async {
    final client = _apiClient;
    if (client == null) {
      final user = register(name: name, email: email, password: password);
      currentUser.value = user;
      return user;
    }

    isSubmitting.value = true;
    try {
      final response = await client.post(
        '/auth/register',
        body: <String, dynamic>{
          'name': name.trim(),
          'email': email.trim(),
          'password': password,
        },
      );
      final data = response['data'] as Map<String, dynamic>;
      final token = data['access_token']?.toString();
      client.authToken = token;
      final user = AuthUser.fromJson(
        data['user'] as Map<String, dynamic>,
        accessToken: token,
      );
      currentUser.value = user;
      return user;
    } on ApiConnectionException {
      final user = register(name: name, email: email, password: password);
      currentUser.value = user;
      return user;
    } finally {
      isSubmitting.value = false;
    }
  }

  void updateUser(AuthUser updatedUser) {
    currentUser.value = updatedUser;
    final client = _apiClient;
    if (client != null && (client.authToken?.isNotEmpty ?? false)) {
      unawaited(
        client
            .patch(
              '/users/me',
              body: <String, dynamic>{
                'name': updatedUser.name,
                'username': updatedUser.resolvedUsername,
                'city': updatedUser.city,
              },
            )
            .catchError((_) => <String, dynamic>{}),
      );
    }
  }

  void incrementSellingCount() {
    final user = currentUser.value;
    if (user != null) {
      currentUser.value = user.copyWith(sellingCount: user.sellingCount + 1);
    }
  }

  void logout() {
    _apiClient?.authToken = null;
    currentUser.value = null;
    mode.value = AuthMode.login;
    obscureLoginPassword.value = true;
    obscureRegisterPassword.value = true;
  }

  /// Creates an authenticated local session for login fallback/testing.
  AuthUser login({
    required String email,
    required String password,
  }) {
    final normalizedEmail = email.trim();
    final derivedName = _deriveDisplayName(normalizedEmail);
    return AuthUser(name: derivedName, email: normalizedEmail);
  }

  /// Creates an authenticated local session for registration fallback/testing.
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
