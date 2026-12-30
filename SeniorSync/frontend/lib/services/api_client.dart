import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../config/api_config.dart';

enum ApiErrorType {
  connectionTimeout,
  sendTimeout,
  receiveTimeout,
  serverUnavailable,
  unauthorized,
  forbidden,
  databaseUnavailable,
  validation,
  serverError,
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final bool isNetworkError;
  final ApiErrorType type;

  ApiException(
    this.message, {
    this.statusCode,
    this.isNetworkError = false,
    this.type = ApiErrorType.serverError,
  });

  @override
  String toString() => message;
}

class HealthCheckResult {
  final bool reachable;
  final bool databaseConnected;
  final String message;

  const HealthCheckResult({
    required this.reachable,
    required this.databaseConnected,
    required this.message,
  });
}

class ApiClient {
  String baseUrl;
  String? token;

  ApiClient({required String baseUrl, this.token})
      : baseUrl = normalizeBaseUrl(baseUrl);

  /// Normalizes user-entered server URLs cleanly:
  /// - Trims whitespace & trailing slashes
  /// - Prepends `http://` if no scheme is given
  /// - Strips accidentally pasted endpoint paths such as `/api/health` or `/health`
  /// - Appends `/api` if missing
  static String normalizeBaseUrl(String raw) {
    var cleaned = raw.trim();
    if (cleaned.isEmpty) return ApiConfig.defaultBaseUrl;
    if (!cleaned.startsWith('http://') && !cleaned.startsWith('https://')) {
      cleaned = 'http://$cleaned';
    }
    while (cleaned.endsWith('/')) {
      cleaned = cleaned.substring(0, cleaned.length - 1);
    }
    const endpointSuffixes = [
      '/api/health',
      '/api/auth/register',
      '/api/auth/login',
      '/health',
      '/api',
    ];
    var stripped = true;
    while (stripped) {
      stripped = false;
      for (final suffix in endpointSuffixes) {
        if (cleaned.endsWith(suffix)) {
          cleaned = cleaned.substring(0, cleaned.length - suffix.length);
          stripped = true;
          break;
        }
      }
      while (cleaned.endsWith('/')) {
        cleaned = cleaned.substring(0, cleaned.length - 1);
      }
    }
    return '$cleaned/api';
  }

  Uri _uri(String path, [Map<String, String>? query]) {
    final cleanedBase = normalizeBaseUrl(baseUrl);
    final cleanedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$cleanedBase$cleanedPath').replace(queryParameters: query);
  }

  Future<Map<String, dynamic>> _execute({
    required String method,
    required String path,
    Map<String, String>? query,
    Map<String, dynamic>? body,
    Duration? connectTimeout,
    Duration? sendTimeout,
    Duration? receiveTimeout,
  }) async {
    final uri = _uri(path, query);
    final cTimeout = connectTimeout ?? ApiConfig.connectTimeout;
    final sTimeout = sendTimeout ?? ApiConfig.sendTimeout;
    final rTimeout = receiveTimeout ?? ApiConfig.receiveTimeout;

    final client = HttpClient()..connectionTimeout = cTimeout;
    try {
      // 1. Open TCP connection (respects connectionTimeout).
      final request = await client.openUrl(method, uri).timeout(
            cTimeout,
            onTimeout: () => throw _buildConnectionTimeout(uri),
          );

      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set(
        HttpHeaders.contentTypeHeader,
        'application/json; charset=utf-8',
      );
      if (token != null && token!.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }

      // 2. Send request body (respects sendTimeout).
      if (body != null) {
        final encoded = utf8.encode(jsonEncode(body));
        request.contentLength = encoded.length;
        request.add(encoded);
      }

      final response = await request.close().timeout(
            sTimeout,
            onTimeout: () => throw ApiException(
              'Timed out sending request to ${uri.host}:${uri.port}. Check your Wi-Fi connection and try again.',
              isNetworkError: true,
              type: ApiErrorType.sendTimeout,
            ),
          );

      // 3. Receive & decode response body (respects receiveTimeout).
      final responseBody = await utf8.decoder
          .bind(response)
          .join()
          .timeout(
            rTimeout,
            onTimeout: () => throw ApiException(
              'Server at ${uri.host}:${uri.port} took too long to respond. Please check MongoDB connectivity and try again.',
              isNetworkError: true,
              type: ApiErrorType.receiveTimeout,
            ),
          );

      return _parseResponse(response.statusCode, responseBody);
    } on ApiException {
      rethrow;
    } on SocketException catch (e) {
      throw _buildSocketError(uri, e);
    } on TimeoutException {
      throw _buildConnectionTimeout(uri);
    } on HttpException catch (e) {
      throw ApiException(
        'HTTP connection error with ${uri.host}:${uri.port}: ${e.message}',
        isNetworkError: true,
        type: ApiErrorType.serverUnavailable,
      );
    } catch (_) {
      throw ApiException(
        'Server unavailable at ${uri.host}:${uri.port}. Check your Wi-Fi and Server URL.',
        isNetworkError: true,
        type: ApiErrorType.serverUnavailable,
      );
    } finally {
      client.close(force: true);
    }
  }

  ApiException _buildConnectionTimeout(Uri uri) {
    return ApiException(
      'Connection timed out reaching ${uri.host}:${uri.port}. Ensure the Node.js backend is running on port 3000 and your device uses the laptop LAN IP (or 10.0.2.2 on Emulator).',
      isNetworkError: true,
      type: ApiErrorType.connectionTimeout,
    );
  }

  ApiException _buildSocketError(Uri uri, SocketException e) {
    final lower = e.message.toLowerCase();
    if (lower.contains('refused')) {
      return ApiException(
        'Connection refused by ${uri.host}:${uri.port}. Start the SeniorSync Node.js backend (npm start) and allow port 3000 in Windows Firewall.',
        isNetworkError: true,
        type: ApiErrorType.serverUnavailable,
      );
    }
    return ApiException(
      'Server unavailable at ${uri.host}:${uri.port}. Check Wi-Fi connectivity and verify the Server URL.',
      isNetworkError: true,
      type: ApiErrorType.serverUnavailable,
    );
  }

  Map<String, dynamic> _parseResponse(int statusCode, String responseBody) {
    Map<String, dynamic> data = {};
    if (responseBody.isNotEmpty) {
      try {
        final decoded = jsonDecode(responseBody);
        if (decoded is Map<String, dynamic>) {
          data = decoded;
        }
      } catch (_) {
        // Leave data empty if server sent non-JSON text.
      }
    }

    if (statusCode >= 200 && statusCode < 300) {
      return data;
    }

    final backendError = data['error']?.toString();
    if (statusCode == 401) {
      throw ApiException(
        backendError ?? 'Authentication failed. Please check your credentials.',
        statusCode: 401,
        type: ApiErrorType.unauthorized,
      );
    }
    if (statusCode == 403) {
      throw ApiException(
        backendError ?? 'Access denied for this account.',
        statusCode: 403,
        type: ApiErrorType.forbidden,
      );
    }
    if (statusCode == 503) {
      throw ApiException(
        backendError ??
            'Database unavailable. Ensure MongoDB is running and MONGODB_URI is configured.',
        statusCode: 503,
        type: ApiErrorType.databaseUnavailable,
      );
    }
    throw ApiException(
      backendError ?? 'Request failed ($statusCode).',
      statusCode: statusCode,
      type: statusCode >= 400 && statusCode < 500
          ? ApiErrorType.validation
          : ApiErrorType.serverError,
    );
  }

  Future<HealthCheckResult> checkHealthDetailed() async {
    try {
      final data = await _execute(
        method: 'GET',
        path: '/health',
        connectTimeout: ApiConfig.healthCheckTimeout,
        sendTimeout: ApiConfig.healthCheckTimeout,
        receiveTimeout: ApiConfig.healthCheckTimeout,
      );
      final dbState = data['database']?.toString();
      final storage = data['storage']?.toString();
      final dbConnected = dbState == 'connected' || dbState == 'local';
      return HealthCheckResult(
        reachable: true,
        databaseConnected: dbConnected,
        message: storage == 'local'
            ? 'Connected to SeniorSync API (local storage mode). Set MONGODB_URI for MongoDB Atlas.'
            : dbConnected
                ? 'Connected to SeniorSync API & MongoDB!'
                : 'API is reachable, but MongoDB is disconnected. Check MONGODB_URI in backend/.env.',
      );
    } on ApiException catch (e) {
      return HealthCheckResult(
        reachable: false,
        databaseConnected: false,
        message: e.message,
      );
    }
  }

  Future<bool> checkHealth() async {
    final result = await checkHealthDetailed();
    return result.reachable;
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? query,
    Duration? timeout,
  }) {
    return _execute(
      method: 'GET',
      path: path,
      query: query,
      receiveTimeout: timeout,
    );
  }

  Future<Map<String, dynamic>> post(
    String path, [
    Map<String, dynamic>? body,
    Duration? timeout,
  ]) {
    return _execute(
      method: 'POST',
      path: path,
      body: body,
      connectTimeout: timeout,
      receiveTimeout: timeout,
    );
  }

  Future<Map<String, dynamic>> put(
    String path,
    Map<String, dynamic> body, {
    Duration? timeout,
  }) {
    return _execute(
      method: 'PUT',
      path: path,
      body: body,
      receiveTimeout: timeout,
    );
  }

  Future<Map<String, dynamic>> patch(
    String path,
    Map<String, dynamic> body, {
    Duration? timeout,
  }) {
    return _execute(
      method: 'PATCH',
      path: path,
      body: body,
      receiveTimeout: timeout,
    );
  }

  Future<Map<String, dynamic>> delete(
    String path, {
    Duration? timeout,
  }) {
    return _execute(
      method: 'DELETE',
      path: path,
      receiveTimeout: timeout,
    );
  }
}
