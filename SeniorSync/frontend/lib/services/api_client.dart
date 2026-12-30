import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final bool isNetworkError;

  ApiException(
    this.message, {
    this.statusCode,
    this.isNetworkError = false,
  });

  @override
  String toString() => message;
}

class ApiClient {
  String baseUrl;
  String? token;

  ApiClient({required String baseUrl, this.token})
      : baseUrl = normalizeBaseUrl(baseUrl);

  /// Normalizes user-entered server URLs cleanly:
  /// - Trims whitespace & trailing slashes
  /// - Prepends `http://` if no scheme is given
  /// - Appends `/api` if missing
  static String normalizeBaseUrl(String raw) {
    var cleaned = raw.trim();
    if (cleaned.isEmpty) return 'http://10.0.2.2:3000/api';
    if (!cleaned.startsWith('http://') && !cleaned.startsWith('https://')) {
      cleaned = 'http://$cleaned';
    }
    while (cleaned.endsWith('/')) {
      cleaned = cleaned.substring(0, cleaned.length - 1);
    }
    if (!cleaned.endsWith('/api')) {
      cleaned = '$cleaned/api';
    }
    return cleaned;
  }

  Map<String, String> _headers() => {
        'Content-Type': 'application/json',
        if (token != null && token!.isNotEmpty) 'Authorization': 'Bearer $token',
      };

  Uri _uri(String path, [Map<String, String>? query]) {
    final cleanedBase = normalizeBaseUrl(baseUrl);
    final cleanedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$cleanedBase$cleanedPath').replace(queryParameters: query);
  }

  Future<Map<String, dynamic>> _handleResponse(http.Response res) async {
    Map<String, dynamic> data = {};
    if (res.body.isNotEmpty) {
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) {
        data = decoded;
      }
    }
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return data;
    }
    throw ApiException(
      data['error']?.toString() ?? 'Request failed (${res.statusCode})',
      statusCode: res.statusCode,
    );
  }

  ApiException _mapNetworkError(Object e) {
    if (e is TimeoutException) {
      return ApiException(
        'Could not connect to the SeniorSync server (timed out). Make sure the backend is running and Server URL is set to your PC IP (not 10.0.2.2 on a real phone).',
        isNetworkError: true,
      );
    }
    if (e is SocketException) {
      return ApiException(
        'Server is unreachable at $baseUrl. Check your Wi-Fi connection or update the Server URL.',
        isNetworkError: true,
      );
    }
    return ApiException(
      'Unable to reach the server right now. Check the Server URL or try again.',
      isNetworkError: true,
    );
  }

  Future<bool> checkHealth() async {
    try {
      final res = await http
          .get(_uri('/health'), headers: _headers())
          .timeout(const Duration(seconds: 4));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? query,
    Duration timeout = const Duration(seconds: 8),
  }) async {
    try {
      final res = await http
          .get(_uri(path, query), headers: _headers())
          .timeout(timeout);
      return await _handleResponse(res);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw _mapNetworkError(e);
    }
  }

  Future<Map<String, dynamic>> post(
    String path, [
    Map<String, dynamic>? body,
    Duration timeout = const Duration(seconds: 8),
  ]) async {
    try {
      final res = await http
          .post(
            _uri(path),
            headers: _headers(),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(timeout);
      return await _handleResponse(res);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw _mapNetworkError(e);
    }
  }

  Future<Map<String, dynamic>> put(
    String path,
    Map<String, dynamic> body, {
    Duration timeout = const Duration(seconds: 8),
  }) async {
    try {
      final res = await http
          .put(
            _uri(path),
            headers: _headers(),
            body: jsonEncode(body),
          )
          .timeout(timeout);
      return await _handleResponse(res);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw _mapNetworkError(e);
    }
  }

  Future<Map<String, dynamic>> patch(
    String path,
    Map<String, dynamic> body, {
    Duration timeout = const Duration(seconds: 8),
  }) async {
    try {
      final res = await http
          .patch(
            _uri(path),
            headers: _headers(),
            body: jsonEncode(body),
          )
          .timeout(timeout);
      return await _handleResponse(res);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw _mapNetworkError(e);
    }
  }

  Future<Map<String, dynamic>> delete(
    String path, {
    Duration timeout = const Duration(seconds: 8),
  }) async {
    try {
      final res = await http
          .delete(_uri(path), headers: _headers())
          .timeout(timeout);
      return await _handleResponse(res);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw _mapNetworkError(e);
    }
  }
}
