import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';

/// Thrown when the CI4 REST API returns a structured 4xx/5xx error response.
class ApiServerException implements Exception {
  const ApiServerException({
    required this.statusCode,
    required this.code,
    required this.message,
  });

  final int statusCode;
  final String code;
  final String message;

  @override
  String toString() => 'ApiServerException($statusCode, $code): $message';
}

/// Thrown when the client cannot reach the CI4 server (offline / test env).
class ApiConnectionException implements Exception {
  const ApiConnectionException(this.message);

  final String message;

  @override
  String toString() => 'ApiConnectionException: $message';
}

/// HTTP service communicating with the CodeIgniter 4 `/api` backend.
class RevoraApiClient {
  RevoraApiClient({
    http.Client? httpClient,
    String? baseUrl,
    this.authToken,
  })  : _httpClient = httpClient ?? http.Client(),
        _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _httpClient;
  final String _baseUrl;
  String? authToken;

  static const Duration _timeout = Duration(seconds: 4);

  Uri _buildUri(String path, [Map<String, String>? queryParameters]) {
    final normalizedBase = _baseUrl.endsWith('/')
        ? _baseUrl.substring(0, _baseUrl.length - 1)
        : _baseUrl;
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$normalizedBase$normalizedPath');
    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }
    return uri.replace(queryParameters: queryParameters);
  }

  Map<String, String> _headers() {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    final token = authToken;
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? queryParameters,
  }) {
    return _send(
      () => _httpClient.get(
        _buildUri(path, queryParameters),
        headers: _headers(),
      ),
    );
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  }) {
    return _send(
      () => _httpClient.post(
        _buildUri(path),
        headers: _headers(),
        body: jsonEncode(body ?? const <String, dynamic>{}),
      ),
    );
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
  }) {
    return _send(
      () => _httpClient.patch(
        _buildUri(path),
        headers: _headers(),
        body: jsonEncode(body ?? const <String, dynamic>{}),
      ),
    );
  }

  Future<Map<String, dynamic>> delete(String path) {
    return _send(
      () => _httpClient.delete(
        _buildUri(path),
        headers: _headers(),
      ),
    );
  }

  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() requestFn,
  ) async {
    late final http.Response response;
    try {
      response = await requestFn().timeout(_timeout);
    } on TimeoutException catch (e) {
      throw ApiConnectionException('Request timeout: ${e.message ?? ''}');
    } catch (e) {
      throw ApiConnectionException(e.toString());
    }

    Map<String, dynamic> decoded;
    try {
      final raw = jsonDecode(response.body);
      decoded = raw is Map<String, dynamic>
          ? raw
          : <String, dynamic>{'data': raw};
    } catch (_) {
      throw ApiConnectionException(
        'Respons non-JSON dari server (HTTP ${response.statusCode})',
      );
    }

    final success = decoded['success'] == true;
    if (response.statusCode >= 200 && response.statusCode < 300 && success) {
      return decoded;
    }

    final errorObj = decoded['error'];
    if (errorObj is Map<String, dynamic>) {
      throw ApiServerException(
        statusCode: response.statusCode,
        code: (errorObj['code'] ?? 'SERVER_ERROR').toString(),
        message: (errorObj['message'] ?? 'Terjadi kesalahan server.').toString(),
      );
    }

    throw ApiServerException(
      statusCode: response.statusCode,
      code: 'HTTP_${response.statusCode}',
      message: 'Permintaan gagal (HTTP ${response.statusCode}).',
    );
  }
}
