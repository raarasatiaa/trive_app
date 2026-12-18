import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/constants.dart';

/// Hasil operasi login yang aman ditampilkan ke pengguna.
class AuthResult {
  const AuthResult._({required this.success, required this.message});

  const AuthResult.success() : this._(success: true, message: '');

  const AuthResult.failure(String message)
    : this._(success: false, message: message);

  final bool success;
  final String message;
}

/// Layanan autentikasi Trive.
///
/// Semua komunikasi HTTP dan penyimpanan token berada di kelas ini.
class AuthService {
  AuthService._();

  static const String _tokenKey = 'auth_token';

  /// Login dengan email atau username, lalu simpan token bila berhasil.
  static Future<AuthResult> login({
    required String identifier,
    required String password,
  }) async {
    if (AppConstants.useDemoMode) {
      return _demoLogin(identifier: identifier, password: password);
    }
    try {
      final http.Response response = await http
          .post(
            Uri.parse(AppConstants.loginEndpoint),
            headers: const <String, String>{
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(<String, String>{
              'identifier': identifier.trim(),
              'password': password,
            }),
          )
          .timeout(AppConstants.requestTimeout);

      final Map<String, dynamic>? body = _decodeBody(response.body);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final String message =
            _readMessage(body) ?? 'Email/username atau password salah.';
        return AuthResult.failure(message);
      }

      final String? token = _readToken(body);
      if (token == null) {
        return const AuthResult.failure(
          'Token tidak ditemukan pada respons server.',
        );
      }

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final bool saved = await prefs.setString(_tokenKey, token);
      if (!saved) {
        return const AuthResult.failure(
          'Gagal menyimpan sesi login. Silakan coba lagi.',
        );
      }

      return const AuthResult.success();
    } on TimeoutException {
      return const AuthResult.failure(
        'Waktu koneksi habis. Periksa jaringan Anda dan coba lagi.',
      );
    } on SocketException {
      return const AuthResult.failure(
        'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
      );
    } on http.ClientException {
      return const AuthResult.failure(
        'Koneksi terputus. Periksa jaringan Anda dan coba lagi.',
      );
    } on FormatException {
      return const AuthResult.failure('Respons server tidak valid.');
    } catch (_) {
      return const AuthResult.failure('Terjadi kesalahan. Silakan coba lagi.');
    }
  }

  static Future<AuthResult> _demoLogin({
    required String identifier,
    required String password,
  }) async {
    final String input = identifier.trim().toLowerCase();
    final bool matches =
        (input == AppConstants.demoIdentifier || input == 'demo') &&
        password == AppConstants.demoPassword;
    if (!matches) {
      return const AuthResult.failure('Email/username atau password salah.');
    }
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final bool saved = await prefs.setString(
        _tokenKey,
        AppConstants.demoToken,
      );
      if (!saved) {
        return const AuthResult.failure(
          'Gagal menyimpan sesi login. Silakan coba lagi.',
        );
      }
      return const AuthResult.success();
    } catch (_) {
      return const AuthResult.failure('Terjadi kesalahan. Silakan coba lagi.');
    }
  }

  /// Mengambil token yang tersimpan, atau `null` bila belum login.
  static Future<String?> getToken() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(_tokenKey);
      if (token == null || token.trim().isEmpty) {
        return null;
      }
      return token;
    } catch (_) {
      return null;
    }
  }

  /// Header siap pakai untuk endpoint yang membutuhkan autentikasi.
  static Future<Map<String, String>> getAuthHeaders() async {
    final String? token = await getToken();
    if (token == null) {
      return const <String, String>{'Accept': 'application/json'};
    }
    return <String, String>{
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  /// Memeriksa apakah pengguna masih memiliki sesi tersimpan.
  static Future<bool> isLoggedIn() async {
    final String? token = await getToken();
    return token != null;
  }

  /// Menghapus token sehingga pengguna keluar dari aplikasi.
  static Future<void> logout() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
    } catch (_) {
      return;
    }
  }

  static Map<String, dynamic>? _decodeBody(String body) {
    if (body.trim().isEmpty) {
      return null;
    }
    try {
      final Object? decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  static String? _readToken(Map<String, dynamic>? body) {
    if (body == null) {
      return null;
    }
    final Object? data = body['data'];
    final Object? rawToken =
        body['token'] ?? (data is Map<String, dynamic> ? data['token'] : null);
    if (rawToken is String && rawToken.trim().isNotEmpty) {
      return rawToken.trim();
    }
    return null;
  }

  static String? _readMessage(Map<String, dynamic>? body) {
    if (body == null) {
      return null;
    }
    final Object? data = body['data'];
    final Object? rawMessage =
        body['message'] ??
        body['error'] ??
        (data is Map<String, dynamic> ? data['message'] : null);
    if (rawMessage is String && rawMessage.trim().isNotEmpty) {
      return rawMessage.trim();
    }
    return null;
  }
}
