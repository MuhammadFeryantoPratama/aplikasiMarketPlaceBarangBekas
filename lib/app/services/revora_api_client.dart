import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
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
        _resolvedBaseUrl = baseUrl ?? ApiConfig.baseUrl,
        _allowAndroidUsbFallback =
            baseUrl == null && !ApiConfig.hasCustomBaseUrl;

  final http.Client _httpClient;
  String _resolvedBaseUrl;
  final bool _allowAndroidUsbFallback;
  String? authToken;

  static const Duration _timeout = Duration(seconds: 8);
  static const Duration _uploadTimeout = Duration(seconds: 20);

  Uri _buildUri(String path, [Map<String, String>? queryParameters]) {
    final normalizedBase = _resolvedBaseUrl.endsWith('/')
        ? _resolvedBaseUrl.substring(0, _resolvedBaseUrl.length - 1)
        : _resolvedBaseUrl;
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

  /// Uploads a multipart file (`bytes` or native `filePath`) to [path].
  Future<Map<String, dynamic>> uploadMultipart(
    String path, {
    required String fieldName,
    String? filePath,
    Uint8List? bytes,
    String filename = 'upload.jpg',
    Map<String, String>? fields,
  }) async {
    final request = http.MultipartRequest('POST', _buildUri(path));
    request.headers['Accept'] = 'application/json';
    final token = authToken;
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    if (fields != null) {
      request.fields.addAll(fields);
    }
    if (bytes != null) {
      request.files.add(
        http.MultipartFile.fromBytes(fieldName, bytes, filename: filename),
      );
    } else if (filePath != null && filePath.isNotEmpty) {
      request.files.add(
        await http.MultipartFile.fromPath(fieldName, filePath, filename: filename),
      );
    } else {
      throw const ApiConnectionException('Berkas unggahan tidak tersedia.');
    }

    late final http.StreamedResponse streamed;
    late final http.Response response;
    try {
      streamed = await _httpClient.send(request).timeout(_uploadTimeout);
      response = await http.Response.fromStream(streamed).timeout(_uploadTimeout);
    } on TimeoutException catch (e) {
      throw ApiConnectionException('Request timeout: ${e.message ?? ''}');
    } catch (e) {
      throw ApiConnectionException(e.toString());
    }
    return _decodeResponse(response.statusCode, response.body);
  }

  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() requestFn,
  ) async {
    try {
      return await _executeRequest(requestFn);
    } on ApiConnectionException {
      if (_shouldRetryAndroidUsbFallback()) {
        final previousBaseUrl = _resolvedBaseUrl;
        _resolvedBaseUrl = ApiConfig.androidUsbFallbackBaseUrl;
        try {
          return await _executeRequest(requestFn);
        } on ApiConnectionException {
          _resolvedBaseUrl = previousBaseUrl;
          rethrow;
        }
      }
      rethrow;
    }
  }

  bool _shouldRetryAndroidUsbFallback() {
    return _allowAndroidUsbFallback &&
        !kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android &&
        _resolvedBaseUrl != ApiConfig.androidUsbFallbackBaseUrl;
  }

  Future<Map<String, dynamic>> _executeRequest(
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
    return _decodeResponse(response.statusCode, response.body);
  }

  Map<String, dynamic> _decodeResponse(int statusCode, String body) {
    Map<String, dynamic> decoded;
    try {
      final raw = jsonDecode(body);
      decoded = raw is Map<String, dynamic>
          ? raw
          : <String, dynamic>{'data': raw};
    } catch (_) {
      throw ApiConnectionException(
        'Respons non-JSON dari server (HTTP $statusCode)',
      );
    }

    final success = decoded['success'] == true;
    if (statusCode >= 200 && statusCode < 300 && success) {
      return decoded;
    }

    final errorObj = decoded['error'];
    if (errorObj is Map<String, dynamic>) {
      throw ApiServerException(
        statusCode: statusCode,
        code: (errorObj['code'] ?? 'SERVER_ERROR').toString(),
        message: (errorObj['message'] ?? 'Terjadi kesalahan server.').toString(),
      );
    }

    throw ApiServerException(
      statusCode: statusCode,
      code: 'HTTP_$statusCode',
      message: 'Permintaan gagal (HTTP $statusCode).',
    );
  }
}
