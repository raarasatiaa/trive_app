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
  static List<Map<String, dynamic>>? _packingLists;
  static List<Map<String, dynamic>>? _expenses;
  static List<Map<String, dynamic>>? _budgets;
  static List<Map<String, dynamic>>? _reviews;
  static List<Map<String, dynamic>>? _bucketLists;
  static List<Map<String, dynamic>>? _travelTips;
  static int _nextId = 100;

  /// Menghapus cache memori, dipakai di pengujian.
  static void reset() {
    _destinations = null;
    _categories = null;
    _cities = null;
    _packingLists = null;
    _expenses = null;
    _budgets = null;
    _reviews = null;
    _bucketLists = null;
    _travelTips = null;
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

  static Future<List<Map<String, dynamic>>> getPackingLists() async {
    await _ensureLoaded();
    return _packingLists!.map(_copy).toList();
  }

  static Future<Map<String, dynamic>> getPackingList(int id) async {
    await _ensureLoaded();
    return _find(_packingLists!, id, 'Item packing list');
  }

  static Future<void> createPackingList(Map<String, dynamic> data) async {
    await _ensureLoaded();
    _packingLists!.add(<String, dynamic>{...data, 'id': _nextId++});
    await _save();
  }

  static Future<void> updatePackingList(
    int id,
    Map<String, dynamic> data,
  ) async {
    await _ensureLoaded();
    _replace(_packingLists!, id, data, 'Item packing list');
    await _save();
  }

  static Future<void> deletePackingList(int id) async {
    await _ensureLoaded();
    _remove(_packingLists!, id, 'Item packing list');
    await _save();
  }

  static Future<List<Map<String, dynamic>>> getExpenses() async {
    await _ensureLoaded();
    return _expenses!.map(_copy).toList();
  }

  static Future<Map<String, dynamic>> getExpense(int id) async {
    await _ensureLoaded();
    return _find(_expenses!, id, 'Pengeluaran');
  }

  static Future<void> createExpense(Map<String, dynamic> data) async {
    await _ensureLoaded();
    _expenses!.add(<String, dynamic>{...data, 'id': _nextId++});
    await _save();
  }

  static Future<void> updateExpense(int id, Map<String, dynamic> data) async {
    await _ensureLoaded();
    _replace(_expenses!, id, data, 'Pengeluaran');
    await _save();
  }

  static Future<void> deleteExpense(int id) async {
    await _ensureLoaded();
    _remove(_expenses!, id, 'Pengeluaran');
    await _save();
  }

  static Future<List<Map<String, dynamic>>> getBudgets() async {
    await _ensureLoaded();
    return _budgets!.map(_copy).toList();
  }

  static Future<Map<String, dynamic>> getBudget(int id) async {
    await _ensureLoaded();
    return _find(_budgets!, id, 'Budget');
  }

  static Future<void> createBudget(Map<String, dynamic> data) async {
    await _ensureLoaded();
    _budgets!.add(<String, dynamic>{...data, 'id': _nextId++});
    await _save();
  }

  static Future<void> updateBudget(int id, Map<String, dynamic> data) async {
    await _ensureLoaded();
    _replace(_budgets!, id, data, 'Budget');
    await _save();
  }

  static Future<void> deleteBudget(int id) async {
    await _ensureLoaded();
    _remove(_budgets!, id, 'Budget');
    await _save();
  }

  static Future<List<Map<String, dynamic>>> getReviews() async {
    await _ensureLoaded();
    return _reviews!.map(_copy).toList();
  }

  static Future<Map<String, dynamic>> getReview(int id) async {
    await _ensureLoaded();
    return _find(_reviews!, id, 'Review');
  }

  static Future<void> createReview(Map<String, dynamic> data) async {
    await _ensureLoaded();
    _reviews!.add(<String, dynamic>{...data, 'id': _nextId++});
    await _save();
  }

  static Future<void> updateReview(int id, Map<String, dynamic> data) async {
    await _ensureLoaded();
    _replace(_reviews!, id, data, 'Review');
    await _save();
  }

  static Future<void> deleteReview(int id) async {
    await _ensureLoaded();
    _remove(_reviews!, id, 'Review');
    await _save();
  }

  static Future<List<Map<String, dynamic>>> getBucketLists() async {
    await _ensureLoaded();
    return _bucketLists!.map(_copy).toList();
  }

  static Future<Map<String, dynamic>> getBucketList(int id) async {
    await _ensureLoaded();
    return _find(_bucketLists!, id, 'Bucket list');
  }

  static Future<void> createBucketList(Map<String, dynamic> data) async {
    await _ensureLoaded();
    _bucketLists!.add(<String, dynamic>{...data, 'id': _nextId++});
    await _save();
  }

  static Future<void> updateBucketList(
    int id,
    Map<String, dynamic> data,
  ) async {
    await _ensureLoaded();
    _replace(_bucketLists!, id, data, 'Bucket list');
    await _save();
  }

  static Future<void> deleteBucketList(int id) async {
    await _ensureLoaded();
    _remove(_bucketLists!, id, 'Bucket list');
    await _save();
  }

  static Future<List<Map<String, dynamic>>> getTravelTips() async {
    await _ensureLoaded();
    return _travelTips!.map(_copy).toList();
  }

  static Future<Map<String, dynamic>> getTravelTip(int id) async {
    await _ensureLoaded();
    return _find(_travelTips!, id, 'Tips perjalanan');
  }

  static Future<void> createTravelTip(Map<String, dynamic> data) async {
    await _ensureLoaded();
    _travelTips!.add(<String, dynamic>{...data, 'id': _nextId++});
    await _save();
  }

  static Future<void> updateTravelTip(
    int id,
    Map<String, dynamic> data,
  ) async {
    await _ensureLoaded();
    _replace(_travelTips!, id, data, 'Tips perjalanan');
    await _save();
  }

  static Future<void> deleteTravelTip(int id) async {
    await _ensureLoaded();
    _remove(_travelTips!, id, 'Tips perjalanan');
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
          _packingLists = decoded.containsKey('packing_lists')
              ? _readList(decoded['packing_lists'])
              : _seedPackingLists();
          _expenses = decoded.containsKey('expenses')
              ? _readList(decoded['expenses'])
              : _seedExpenses();
          _budgets = decoded.containsKey('budgets')
              ? _readList(decoded['budgets'])
              : _seedBudgets();
          _reviews = decoded.containsKey('reviews')
              ? _readList(decoded['reviews'])
              : _seedReviews();
          _bucketLists = decoded.containsKey('bucket_lists')
              ? _readList(decoded['bucket_lists'])
              : _seedBucketLists();
          _travelTips = decoded.containsKey('travel_tips')
              ? _readList(decoded['travel_tips'])
              : _seedTravelTips();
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
    _packingLists = _seedPackingLists();
    _expenses = _seedExpenses();
    _budgets = _seedBudgets();
    _reviews = _seedReviews();
    _bucketLists = _seedBucketLists();
    _travelTips = _seedTravelTips();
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
          'packing_lists': _packingLists,
          'expenses': _expenses,
          'budgets': _budgets,
          'reviews': _reviews,
          'bucket_lists': _bucketLists,
          'travel_tips': _travelTips,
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

  static List<Map<String, dynamic>> _seedPackingLists() {
    return <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'item_name': 'Paspor',
        'quantity': 1,
        'is_packed': true,
      },
      <String, dynamic>{
        'id': 2,
        'item_name': 'Kaos',
        'quantity': 3,
        'is_packed': false,
      },
    ];
  }

  static List<Map<String, dynamic>> _seedExpenses() {
    return <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'title': 'Tiket pesawat',
        'category': 'Transportasi',
        'amount': 850000,
        'date': '2026-12-20',
      },
      <String, dynamic>{
        'id': 2,
        'title': 'Makan siang',
        'category': 'Makanan',
        'amount': 75000,
        'date': '2026-12-21',
      },
    ];
  }

  static List<Map<String, dynamic>> _seedBudgets() {
    return <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'title': 'Transportasi',
        'limit_amount': 2000000,
        'category': 'Transportasi',
      },
      <String, dynamic>{
        'id': 2,
        'title': 'Konsumsi',
        'limit_amount': 750000,
        'category': 'Makanan',
      },
    ];
  }

  static List<Map<String, dynamic>> _seedReviews() {
    return <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'destination_name': 'Pantai Kuta',
        'rating': 5,
        'comment': 'Pantai bersih dengan sunset yang indah.',
      },
      <String, dynamic>{
        'id': 2,
        'destination_name': 'Candi Borobudur',
        'rating': 4,
        'comment': 'Bangunan bersejarah yang sangat mengesankan.',
      },
    ];
  }

  static List<Map<String, dynamic>> _seedBucketLists() {
    return <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'place_name': 'Danau Toba',
        'target_date': '2027-06-15',
        'notes': 'Sewa perahu dan menginap di Pulau Samosir.',
      },
      <String, dynamic>{
        'id': 2,
        'place_name': 'Raja Ampat',
        'target_date': '2027-12-10',
        'notes': 'Coba snorkeling di sekitar Pulau Wayag.',
      },
    ];
  }

  static List<Map<String, dynamic>> _seedTravelTips() {
    return <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'title': 'Pesan tiket lebih awal',
        'category': 'Transportasi',
        'content': 'Pesan tiket pesawat dan penginapan jauh hari agar harga lebih murah.',
      },
      <String, dynamic>{
        'id': 2,
        'title': 'Bawa uang tunai secukupnya',
        'category': 'Keuangan',
        'content': 'Siapkan uang tunai untuk warung lokal dan parkir yang belum menerima kartu.',
      },
    ];
  }
}
