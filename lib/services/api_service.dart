import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';

class ApiService {
  static Future<Map<String, String>> _headers({bool jsonBody = true}) async {
    final token = await ApiConfig.getToken();
    return {
      if (jsonBody) 'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static dynamic _decode(http.Response response) {
    if (response.body.isEmpty) return null;
    try {
      return jsonDecode(response.body);
    } catch (_) {
      return response.body;
    }
  }

  static void _check(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final body = _decode(response);
      throw Exception('HTTP ${response.statusCode}: ${body is Map ? body['message'] ?? body : body}');
    }
  }

  static Future<dynamic> get(String path) async {
    final response = await http.get(Uri.parse('${ApiConfig.baseUrl}$path'), headers: await _headers(jsonBody: false));
    _check(response);
    return _decode(response);
  }

  static Future<dynamic> post(String path, Map<String, dynamic> data) async {
    final response = await http.post(Uri.parse('${ApiConfig.baseUrl}$path'), headers: await _headers(), body: jsonEncode(data));
    _check(response);
    return _decode(response);
  }

  static Future<dynamic> put(String path, Map<String, dynamic> data) async {
    final response = await http.put(Uri.parse('${ApiConfig.baseUrl}$path'), headers: await _headers(), body: jsonEncode(data));
    _check(response);
    return _decode(response);
  }

  static Future<void> delete(String path) async {
    final response = await http.delete(Uri.parse('${ApiConfig.baseUrl}$path'), headers: await _headers(jsonBody: false));
    _check(response);
  }
}
