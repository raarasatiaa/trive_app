import 'dart:ui' show Color;

/// Nilai tetap yang dipakai di seluruh aplikasi Trive.
class AppConstants {
  AppConstants._();

  /// Alamat dasar REST API. Ganti dengan URL backend saat tersedia.
  static const String baseUrl = 'https://api.example.com/api';

  /// Mode demo: login, katalog, dan data perjalanan memakai penyimpanan lokal.
  /// Ubah ke `false` saat backend asli sudah tersedia.
  static bool useDemoMode = true;

  /// Akun contoh untuk mode demo.
  static const String demoIdentifier = 'demo@trive.id';
  static const String demoPassword = 'password123';
  static const String demoToken = 'demo-token';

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
  static const String packingListsEndpoint = '$baseUrl/packing_lists';
  static const String expensesEndpoint = '$baseUrl/expenses';
  static const String budgetsEndpoint = '$baseUrl/budgets';

  /// Endpoint pengalaman dan informasi (Anggota 4).
  static const String reviewsEndpoint = '$baseUrl/reviews';
  static const String bucketListsEndpoint = '$baseUrl/bucket_lists';
  static const String travelTipsEndpoint = '$baseUrl/travel_tips';
}

/// Palet warna modern untuk tema Trive Travel.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF0F766E);
  static const Color primaryDark = Color(0xFF115E59);
  static const Color primaryLight = Color(0xFF14B8A6);
  static const Color primarySoft = Color(0xFFCCFBF1);
  static const Color accent = Color(0xFFF59E0B);
  static const Color accentSoft = Color(0xFFFEF3C7);
  static const Color background = Color(0xFFF4F7F6);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF1F5F9);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color border = Color(0xFFE2E8F0);
  static const Color success = Color(0xFF16A34A);
  static const Color successSoft = Color(0xFFDCFCE7);
  static const Color error = Color(0xFFDC2626);
}
