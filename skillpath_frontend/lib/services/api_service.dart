import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/app_strings.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String _baseUrl = AppStrings.apiBaseUrl;
  String? _token;

  String get baseUrl => _baseUrl;
  
  // Allows dynamically switching between localhost and emulator IP
  void setBaseUrl(String newUrl) {
    _baseUrl = newUrl;
  }

  void setToken(String? token) {
    _token = token;
  }

  Map<String, String> _headers({bool requireAuth = true}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (requireAuth && _token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Future<http.Response> get(String path, {bool requireAuth = true}) async {
    final uri = Uri.parse('$_baseUrl$path');
    try {
      final response = await http.get(uri, headers: _headers(requireAuth: requireAuth));
      return response;
    } on http.ClientException catch (e) {
      throw Exception(
        'Unable to reach the API at $_baseUrl. Check that the backend is running and the URL matches your device/emulator: $e',
      );
    } catch (e) {
      throw Exception('GET Request failed: $e');
    }
  }

  Future<http.Response> post(String path, Map<String, dynamic> body, {bool requireAuth = true}) async {
    final uri = Uri.parse('$_baseUrl$path');
    try {
      final response = await http.post(
        uri,
        headers: _headers(requireAuth: requireAuth),
        body: jsonEncode(body),
      );
      return response;
    } on http.ClientException catch (e) {
      throw Exception(
        'Unable to reach the API at $_baseUrl. Check that the backend is running and the URL matches your device/emulator: $e',
      );
    } catch (e) {
      throw Exception('POST Request failed: $e');
    }
  }

  Future<http.Response> put(String path, Map<String, dynamic> body, {bool requireAuth = true}) async {
    final uri = Uri.parse('$_baseUrl$path');
    try {
      final response = await http.put(
        uri,
        headers: _headers(requireAuth: requireAuth),
        body: jsonEncode(body),
      );
      return response;
    } on http.ClientException catch (e) {
      throw Exception(
        'Unable to reach the API at $_baseUrl. Check that the backend is running and the URL matches your device/emulator: $e',
      );
    } catch (e) {
      throw Exception('PUT Request failed: $e');
    }
  }

  Future<http.Response> delete(String path, {bool requireAuth = true}) async {
    final uri = Uri.parse('$_baseUrl$path');
    try {
      final response = await http.delete(uri, headers: _headers(requireAuth: requireAuth));
      return response;
    } on http.ClientException catch (e) {
      throw Exception(
        'Unable to reach the API at $_baseUrl. Check that the backend is running and the URL matches your device/emulator: $e',
      );
    } catch (e) {
      throw Exception('DELETE Request failed: $e');
    }
  }

  // General response parser helper
  dynamic processResponse(http.Response response) {
    dynamic data;
    try {
      data = jsonDecode(response.body);
    } catch (_) {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response.body;
      }
      final fallbackBody = response.body.trim();
      throw Exception(
        fallbackBody.isEmpty
            ? 'Request failed with status ${response.statusCode}'
            : 'Request failed with status ${response.statusCode}: $fallbackBody',
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    final message = data is Map<String, dynamic>
        ? data['message'] ?? 'An error occurred'
        : 'An error occurred';
    throw Exception(message);
  }
}
