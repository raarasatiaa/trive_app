/// Sesuaikan baseUrl dengan alamat backend.
/// Android emulator biasanya memakai 10.0.2.2, bukan localhost.
/// Contoh: http://10.0.2.2:8000/api
class ApiConfig {
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  /// Isi dengan token dari AuthService yang sudah dibuat Anggota 1.
  /// Ganti implementasi method ini agar mengambil token dari penyimpanan aplikasi.
  static Future<String?> getToken() async {
    // TODO: Sambungkan ke AuthService/secure storage project.
    return null;
  }
}
