import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'api_exception.dart';

/// Penyimpanan data contoh di memori (dengan cadangan SharedPreferences)
/// yang dipakai saat [AppConstants.useDemoMode] aktif.
class DemoStore {
  DemoStore._();

  static const String _storageKey = 'demo_store_v1';

  static List<Map<String, dynamic>>? _destinations;
  static List<Map<String, dynamic>>? _categories;
  static List<Map<String, dynamic>>? _cities;
  static int _nextId = 100;

  /// Menghapus cache memori, dipakai di pengujian.
  static void reset() {
    _destinations = null;
    _categories = null;
    _cities = null;
    _nextId = 100;
  }

  static Future<List<Map<String, dynamic>>> getDestinations() async {
    await _ensureLoaded();
    return _destinations!.map(_copy).toList();
  }

  static Future<Map<String, dynamic>> getDestination(int id) async {
    await _ensureLoaded();
    return _find(_destinations!, id, 'Destinasi');
  }

  static Future<void> createDestination(Map<String, dynamic> data) async {
    await _ensureLoaded();
    _destinations!.add(<String, dynamic>{...data, 'id': _nextId++});
    await _save();
  }

  static Future<void> updateDestination(int id, Map<String, dynamic> data) async {
    await _ensureLoaded();
    _replace(_destinations!, id, data, 'Destinasi');
    await _save();
  }

  static Future<void> deleteDestination(int id) async {
    await _ensureLoaded();
    _remove(_destinations!, id, 'Destinasi');
    await _save();
  }

  static Future<List<Map<String, dynamic>>> getCategories() async {
    await _ensureLoaded();
    return _categories!.map(_copy).toList();
  }

  static Future<Map<String, dynamic>> getCategory(int id) async {
    await _ensureLoaded();
    return _find(_categories!, id, 'Kategori');
  }

  static Future<void> createCategory(Map<String, dynamic> data) async {
    await _ensureLoaded();
    _categories!.add(<String, dynamic>{...data, 'id': _nextId++});
    await _save();
  }

  static Future<void> updateCategory(int id, Map<String, dynamic> data) async {
    await _ensureLoaded();
    _replace(_categories!, id, data, 'Kategori');
    await _save();
  }

  static Future<void> deleteCategory(int id) async {
    await _ensureLoaded();
    _remove(_categories!, id, 'Kategori');
    await _save();
  }

  static Future<List<Map<String, dynamic>>> getCities() async {
    await _ensureLoaded();
    return _cities!.map(_copy).toList();
  }

  static Future<Map<String, dynamic>> getCity(int id) async {
    await _ensureLoaded();
    return _find(_cities!, id, 'Kota');
  }

  static Future<void> createCity(Map<String, dynamic> data) async {
    await _ensureLoaded();
    _cities!.add(<String, dynamic>{...data, 'id': _nextId++});
    await _save();
  }

  static Future<void> updateCity(int id, Map<String, dynamic> data) async {
    await _ensureLoaded();
    _replace(_cities!, id, data, 'Kota');
    await _save();
  }

  static Future<void> deleteCity(int id) async {
    await _ensureLoaded();
    _remove(_cities!, id, 'Kota');
    await _save();
  }

  static Future<void> _ensureLoaded() async {
    if (_destinations != null) {
      return;
    }
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? raw = prefs.getString(_storageKey);
      if (raw != null && raw.trim().isNotEmpty) {
        final Object? decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          _destinations = _readList(decoded['destinations']);
          _categories = _readList(decoded['categories']);
          _cities = _readList(decoded['cities']);
          final Object? nextId = decoded['next_id'];
          _nextId = nextId is int ? nextId : 100;
          return;
        }
      }
    } catch (_) {
      // Abaikan data rusak, kembali ke data contoh.
    }
    _destinations = _seedDestinations();
    _categories = _seedCategories();
    _cities = _seedCities();
    _nextId = 100;
  }

  static Future<void> _save() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _storageKey,
        jsonEncode(<String, dynamic>{
          'destinations': _destinations,
          'categories': _categories,
          'cities': _cities,
          'next_id': _nextId,
        }),
      );
    } catch (_) {
      // Gagal menyimpan tidak menghalangi pemakaian data di memori.
    }
  }

  static List<Map<String, dynamic>> _readList(Object? raw) {
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((Map item) => Map<String, dynamic>.from(item))
          .toList();
    }
    return <Map<String, dynamic>>[];
  }

  static Map<String, dynamic> _copy(Map<String, dynamic> item) {
    return Map<String, dynamic>.from(item);
  }

  static Map<String, dynamic> _find(
    List<Map<String, dynamic>> items,
    int id,
    String label,
  ) {
    for (final Map<String, dynamic> item in items) {
      if (item['id'] == id) {
        return _copy(item);
      }
    }
    throw ApiException('$label tidak ditemukan.', statusCode: 404);
  }

  static void _replace(
    List<Map<String, dynamic>> items,
    int id,
    Map<String, dynamic> data,
    String label,
  ) {
    final int index = items.indexWhere(
      (Map<String, dynamic> item) => item['id'] == id,
    );
    if (index == -1) {
      throw ApiException('$label tidak ditemukan.', statusCode: 404);
    }
    items[index] = <String, dynamic>{...data, 'id': id};
  }

  static void _remove(
    List<Map<String, dynamic>> items,
    int id,
    String label,
  ) {
    final int index = items.indexWhere(
      (Map<String, dynamic> item) => item['id'] == id,
    );
    if (index == -1) {
      throw ApiException('$label tidak ditemukan.', statusCode: 404);
    }
    items.removeAt(index);
  }

  static List<Map<String, dynamic>> _seedDestinations() {
    return <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'name': 'Pantai Kuta',
        'location': 'Badung, Bali',
        'ticket_price': 50000,
        'image_url': '',
        'description': 'Pantai populer dengan sunset yang indah.',
        'category_id': 1,
        'city_id': 1,
      },
      <String, dynamic>{
        'id': 2,
        'name': 'Candi Borobudur',
        'location': 'Magelang, Jawa Tengah',
        'ticket_price': 25000,
        'image_url': '',
        'description': 'Candi Buddha terbesar di Indonesia.',
        'category_id': 2,
        'city_id': 2,
      },
      <String, dynamic>{
        'id': 3,
        'name': 'Danau Toba',
        'location': 'Samosir, Sumatera Utara',
        'ticket_price': 30000,
        'image_url': '',
        'description': 'Danau vulkanik terbesar di dunia.',
        'category_id': 3,
        'city_id': 3,
      },
    ];
  }

  static List<Map<String, dynamic>> _seedCategories() {
    return <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'name': 'Pantai',
        'description': 'Destinasi laut dan pesisir.',
      },
      <String, dynamic>{
        'id': 2,
        'name': 'Sejarah',
        'description': 'Situs bersejarah dan budaya.',
      },
      <String, dynamic>{
        'id': 3,
        'name': 'Alam',
        'description': 'Pegunungan, danau, dan wisata alam.',
      },
    ];
  }

  static List<Map<String, dynamic>> _seedCities() {
    return <Map<String, dynamic>>[
      <String, dynamic>{'id': 1, 'name': 'Badung', 'province': 'Bali'},
      <String, dynamic>{'id': 2, 'name': 'Magelang', 'province': 'Jawa Tengah'},
      <String, dynamic>{'id': 3, 'name': 'Samosir', 'province': 'Sumatera Utara'},
    ];
  }
}
