import 'dart:ui' show Color;

/// Nilai tetap yang dipakai di seluruh aplikasi Trive.
class AppConstants {
  AppConstants._();

  /// Alamat dasar REST API. Ganti dengan URL backend saat tersedia.
  static const String baseUrl = 'https://api.example.com/api';

  /// Tagline aplikasi.
  static const String appTagline = 'Plan your trip, live the travel.';

  /// Batas waktu setiap request HTTP.
  static const Duration requestTimeout = Duration(seconds: 15);

  /// Nama route aplikasi.
  static const String loginRoute = '/';
  static const String mainRoute = '/main';

  /// Endpoint login. Body yang dikirim: `identifier` dan `password`.
  static const String loginEndpoint = '$baseUrl/auth/login';

  /// Endpoint katalog destinasi, kategori, dan kota.
  static const String destinationsEndpoint = '$baseUrl/destinations';
  static const String categoriesEndpoint = '$baseUrl/categories';
  static const String citiesEndpoint = '$baseUrl/cities';
}

/// Palet warna minimalis modern untuk tema Trive.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF0F766E);
  static const Color primaryDark = Color(0xFF115E59);
  static const Color primarySoft = Color(0xFFCCFBF1);
  static const Color background = Color(0xFFF8FAF9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color border = Color(0xFFE2E8F0);
  static const Color error = Color(0xFFDC2626);
}
