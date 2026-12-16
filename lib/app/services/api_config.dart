import 'package:flutter/foundation.dart';

/// Resolves the CodeIgniter 4 REST API base URL for the active platform.
abstract final class ApiConfig {
  static const String _envBaseUrl = String.fromEnvironment(
    'REVORA_API_BASE_URL',
  );

  static const String androidUsbFallbackBaseUrl = 'http://127.0.0.1:8080/api';

  static bool get hasCustomBaseUrl => _envBaseUrl.isNotEmpty;

  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl;
    }
    if (kIsWeb) {
      return 'http://localhost:8080/api';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080/api';
    }
    return 'http://localhost:8080/api';
  }

  /// Base origin without the `/api` suffix, used to serve uploaded files.
  static String get originUrl => baseUrl.replaceFirst(RegExp(r'/api/?$'), '');
}
