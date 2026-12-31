import 'dart:async';
import 'dart:convert';
import 'dart:io';

class ApiResponse<T> {
  const ApiResponse._({
    required this.isSuccess,
    this.data,
    this.errorMessage,
    this.statusCode,
  });

  factory ApiResponse.success(T data, {int? statusCode}) => ApiResponse._(
        isSuccess: true,
        data: data,
        statusCode: statusCode,
      );

  factory ApiResponse.failure(String message, {int? statusCode}) => ApiResponse._(
        isSuccess: false,
        errorMessage: message,
        statusCode: statusCode,
      );

  final bool isSuccess;
  final T? data;
  final String? errorMessage;
  final int? statusCode;
}

/// Secure, lightweight HTTP client with HTTPS enforcement, timeouts,
/// and structured error handling (no external dependencies required).
class PlayviaApiClient {
  PlayviaApiClient({
    required this.baseUrl,
    this.timeout = const Duration(seconds: 10),
  });

  final String baseUrl;
  final Duration timeout;
  String? _authToken;

  void setAuthToken(String? token) {
    _authToken = token;
  }

  Future<ApiResponse<Map<String, dynamic>>> getJson(String path) async {
    return _request('GET', path);
  }

  Future<ApiResponse<Map<String, dynamic>>> postJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    return _request('POST', path, body: body);
  }

  Future<ApiResponse<Map<String, dynamic>>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    if (uri.scheme != 'https') {
      return ApiResponse.failure('Insecure connection blocked. HTTPS is required.');
    }

    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client.openUrl(method, uri).timeout(timeout);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      if (_authToken != null && _authToken!.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_authToken');
      }
      if (body != null) {
        request.headers.contentType = ContentType.json;
        request.write(jsonEncode(body));
      }

      final response = await request.close().timeout(timeout);
      final raw = await response.transform(utf8.decoder).join().timeout(timeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = raw.isEmpty ? <String, dynamic>{} : jsonDecode(raw) as Map<String, dynamic>;
        return ApiResponse.success(decoded, statusCode: response.statusCode);
      }

      return ApiResponse.failure(
        'Server returned an error (${response.statusCode}). Please try again.',
        statusCode: response.statusCode,
      );
    } on SocketException {
      return ApiResponse.failure('No internet connection. Please check your network.');
    } on TimeoutException {
      return ApiResponse.failure('Request timed out. Please try again.');
    } on FormatException {
      return ApiResponse.failure('Received an unexpected response format.');
    } catch (_) {
      return ApiResponse.failure('Something went wrong. Please try again later.');
    } finally {
      client.close(force: true);
    }
  }
}
