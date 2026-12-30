import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiClient {
  String baseUrl;
  String? token;

  ApiClient({required this.baseUrl, this.token});

  Map<String, String> _headers() => {
        'Content-Type': 'application/json',
        if (token != null && token!.isNotEmpty) 'Authorization': 'Bearer $token',
      };

  Uri _uri(String path, [Map<String, String>? query]) {
    final cleanedBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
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

  Future<Map<String, dynamic>> get(String path,
      {Map<String, String>? query}) async {
    try {
      final res = await http
          .get(_uri(path, query), headers: _headers())
          .timeout(const Duration(seconds: 8));
      return await _handleResponse(res);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Unable to reach server: $e');
    }
  }

  Future<Map<String, dynamic>> post(String path,
      [Map<String, dynamic>? body]) async {
    try {
      final res = await http
          .post(
            _uri(path),
            headers: _headers(),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(seconds: 8));
      return await _handleResponse(res);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Unable to reach server: $e');
    }
  }

  Future<Map<String, dynamic>> put(
      String path, Map<String, dynamic> body) async {
    try {
      final res = await http
          .put(
            _uri(path),
            headers: _headers(),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 8));
      return await _handleResponse(res);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Unable to reach server: $e');
    }
  }

  Future<Map<String, dynamic>> patch(
      String path, Map<String, dynamic> body) async {
    try {
      final res = await http
          .patch(
            _uri(path),
            headers: _headers(),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 8));
      return await _handleResponse(res);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Unable to reach server: $e');
    }
  }

  Future<Map<String, dynamic>> delete(String path) async {
    try {
      final res = await http
          .delete(_uri(path), headers: _headers())
          .timeout(const Duration(seconds: 8));
      return await _handleResponse(res);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Unable to reach server: $e');
    }
  }
}
