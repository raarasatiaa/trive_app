import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'api_exception.dart';

/// Penyimpanan data contoh di memori (dengan cadangan SharedPreferences)
/// yang dipakai saat [AppConstants.useDemoMode] aktif.
class DemoStore {
  DemoStore._();

  static const String _storageKey = 'demo_store_v3';

  static List<Map<String, dynamic>>? _destinations;
  static List<Map<String, dynamic>>? _categories;
  static List<Map<String, dynamic>>? _cities;
  static List<Map<String, dynamic>>? _packingLists;
  static List<Map<String, dynamic>>? _expenses;
  static List<Map<String, dynamic>>? _budgets;
  static List<Map<String, dynamic>>? _reviews;
  static List<Map<String, dynamic>>? _bucketLists;
  static List<Map<String, dynamic>>? _travelTips;
  static List<Map<String, dynamic>>? _trips;
  static List<Map<String, dynamic>>? _itineraries;
  static List<Map<String, dynamic>>? _accommodations;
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
    _trips = null;
    _itineraries = null;
    _accommodations = null;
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

  static Future<List<Map<String, dynamic>>> getTrips() async {
    await _ensureLoaded();
    return _trips!.map(_copy).toList();
  }

  static Future<Map<String, dynamic>> getTrip(int id) async {
    await _ensureLoaded();
    return _find(_trips!, id, 'Trip');
  }

  static Future<Map<String, dynamic>> createTrip(
    Map<String, dynamic> data,
  ) async {
    await _ensureLoaded();
    final Map<String, dynamic> created = <String, dynamic>{
      ...data,
      'id': _nextId++,
    };
    _trips!.add(created);
    await _save();
    return _copy(created);
  }

  static Future<Map<String, dynamic>> updateTrip(
    int id,
    Map<String, dynamic> data,
  ) async {
    await _ensureLoaded();
    _replace(_trips!, id, data, 'Trip');
    await _save();
    return _find(_trips!, id, 'Trip');
  }

  static Future<void> deleteTrip(int id) async {
    await _ensureLoaded();
    _remove(_trips!, id, 'Trip');
    _itineraries!.removeWhere(
      (Map<String, dynamic> item) => item['trip_id'] == id,
    );
    _accommodations!.removeWhere(
      (Map<String, dynamic> item) => item['trip_id'] == id,
    );
    await _save();
  }

  static Future<List<Map<String, dynamic>>> getItinerariesByTrip(
    int tripId,
  ) async {
    await _ensureLoaded();
    return _itineraries!
        .where((Map<String, dynamic> item) => item['trip_id'] == tripId)
        .map(_copy)
        .toList();
  }

  static Future<Map<String, dynamic>> createItinerary(
    Map<String, dynamic> data,
  ) async {
    await _ensureLoaded();
    final Map<String, dynamic> created = <String, dynamic>{
      ...data,
      'id': _nextId++,
    };
    _itineraries!.add(created);
    await _save();
    return _copy(created);
  }

  static Future<Map<String, dynamic>> updateItinerary(
    int id,
    Map<String, dynamic> data,
  ) async {
    await _ensureLoaded();
    _replace(_itineraries!, id, data, 'Itinerary');
    await _save();
    return _find(_itineraries!, id, 'Itinerary');
  }

  static Future<void> deleteItinerary(int id) async {
    await _ensureLoaded();
    _remove(_itineraries!, id, 'Itinerary');
    await _save();
  }

  static Future<List<Map<String, dynamic>>> getAccommodationsByTrip(
    int tripId,
  ) async {
    await _ensureLoaded();
    return _accommodations!
        .where((Map<String, dynamic> item) => item['trip_id'] == tripId)
        .map(_copy)
        .toList();
  }

  static Future<Map<String, dynamic>> createAccommodation(
    int tripId,
    Map<String, dynamic> data,
  ) async {
    await _ensureLoaded();
    final Map<String, dynamic> created = <String, dynamic>{
      ...data,
      'trip_id': tripId,
      'id': _nextId++,
    };
    _accommodations!.add(created);
    await _save();
    return _copy(created);
  }

  static Future<Map<String, dynamic>> updateAccommodation(
    int id,
    Map<String, dynamic> data,
  ) async {
    await _ensureLoaded();
    final Map<String, dynamic> existing = _find(
      _accommodations!,
      id,
      'Akomodasi',
    );
    _replace(_accommodations!, id, <String, dynamic>{
      ...data,
      'trip_id': existing['trip_id'],
    }, 'Akomodasi');
    await _save();
    return _find(_accommodations!, id, 'Akomodasi');
  }

  static Future<void> deleteAccommodation(int id) async {
    await _ensureLoaded();
    _remove(_accommodations!, id, 'Akomodasi');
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
          _trips = decoded.containsKey('trips')
              ? _readList(decoded['trips'])
              : _seedTrips();
          _itineraries = decoded.containsKey('itineraries')
              ? _readList(decoded['itineraries'])
              : _seedItineraries();
          _accommodations = decoded.containsKey('accommodations')
              ? _readList(decoded['accommodations'])
              : _seedAccommodations();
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
    _trips = _seedTrips();
    _itineraries = _seedItineraries();
    _accommodations = _seedAccommodations();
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
          'trips': _trips,
          'itineraries': _itineraries,
          'accommodations': _accommodations,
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
        'image_url':
            'https://images.unsplash.com/photo-1537996194471-e657df975ab4?auto=format&fit=crop&w=900&q=80',
        'description':
            'Pantai ikonik di Bali dengan garis pantai panjang, ombak ramah untuk berselancar pemula, dan panorama sunset keemasan setiap sore.',
        'category_id': 1,
        'city_id': 1,
      },
      <String, dynamic>{
        'id': 2,
        'name': 'Candi Borobudur',
        'location': 'Magelang, Jawa Tengah',
        'ticket_price': 50000,
        'image_url':
            'https://images.unsplash.com/photo-1596402184320-417e7178b2cd?auto=format&fit=crop&w=900&q=80',
        'description':
            'Candi Buddha terbesar di dunia dan warisan budaya UNESCO dengan relief megah serta pemandangan matahari terbit yang menakjubkan.',
        'category_id': 2,
        'city_id': 2,
      },
      <String, dynamic>{
        'id': 3,
        'name': 'Danau Toba',
        'location': 'Samosir, Sumatera Utara',
        'ticket_price': 30000,
        'image_url':
            'https://images.unsplash.com/photo-1501785888041-af3ef285b470?auto=format&fit=crop&w=900&q=80',
        'description':
            'Danau vulkanik terbesar di dunia yang dikelilingi perbukitan hijau sejuk serta budaya Batak yang kental di Pulau Samosir.',
        'category_id': 3,
        'city_id': 3,
      },
      <String, dynamic>{
        'id': 4,
        'name': 'Kepulauan Raja Ampat',
        'location': 'Waisai, Papua Barat',
        'ticket_price': 250000,
        'image_url':
            'https://images.unsplash.com/photo-1516690561799-46d8f74f9abf?auto=format&fit=crop&w=900&q=80',
        'description':
            'Surga bahari dengan gugusan pulau karst Piaynemo dan keanekaragaman hayati bawah laut terbaik di dunia untuk snorkeling maupun diving.',
        'category_id': 1,
        'city_id': 4,
      },
      <String, dynamic>{
        'id': 5,
        'name': 'Gunung Bromo',
        'location': 'Probolinggo, Jawa Timur',
        'ticket_price': 35000,
        'image_url':
            'https://images.unsplash.com/photo-1588668214407-6ea9a6d8c272?auto=format&fit=crop&w=900&q=80',
        'description':
            'Kaldera gunung berapi aktif dengan lautan pasir luas, bukit Teletubbies, dan golden sunrise terbaik dari Penanjakan.',
        'category_id': 6,
        'city_id': 5,
      },
      <String, dynamic>{
        'id': 6,
        'name': 'Labuan Bajo & Pulau Padar',
        'location': 'Manggarai Barat, NTT',
        'ticket_price': 150000,
        'image_url':
            'https://images.unsplash.com/photo-1518548419970-58e3b4079ab2?auto=format&fit=crop&w=900&q=80',
        'description':
            'Gerbang menuju Taman Nasional Komodo dengan trekking ikonik di puncak Pulau Padar dan sailing liveaboard.',
        'category_id': 3,
        'city_id': 6,
      },
      <String, dynamic>{
        'id': 7,
        'name': 'Tegalalang & Ubud',
        'location': 'Gianyar, Bali',
        'ticket_price': 80000,
        'image_url':
            'https://images.unsplash.com/photo-1555400038-63f5ba517a47?auto=format&fit=crop&w=900&q=80',
        'description':
            'Hamparan terasering sawah hijau yang asri, galeri seni tradisional Bali, dan kafe estetik di pusat budaya Ubud.',
        'category_id': 5,
        'city_id': 7,
      },
      <String, dynamic>{
        'id': 8,
        'name': 'Kawah Ijen',
        'location': 'Banyuwangi, Jawa Timur',
        'ticket_price': 100000,
        'image_url':
            'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=900&q=80',
        'description':
            'Kawah belerang berwarna biru toska dengan fenomena langka api biru (Blue Fire) yang hanya terlihat menjelang fajar.',
        'category_id': 6,
        'city_id': 8,
      },
      <String, dynamic>{
        'id': 9,
        'name': 'Malioboro & Keraton',
        'location': 'Yogyakarta, DIY',
        'ticket_price': 15000,
        'image_url':
            'https://images.unsplash.com/photo-1584810359583-96fc3448beaa?auto=format&fit=crop&w=900&q=80',
        'description':
            'Jantung wisata budaya dan kuliner khas Yogyakarta mulai dari gudeg legendaris, batik klasik, hingga pertunjukan seni malam.',
        'category_id': 4,
        'city_id': 9,
      },
      <String, dynamic>{
        'id': 10,
        'name': 'Nusa Penida',
        'location': 'Klungkung, Bali',
        'ticket_price': 75000,
        'image_url':
            'https://images.unsplash.com/photo-1573790387438-4da905039392?auto=format&fit=crop&w=900&q=80',
        'description':
            'Tebing dramatis Kelingking Beach, Angel Billabong, dan perairan jernih tempat berenang bersama pari manta.',
        'category_id': 1,
        'city_id': 1,
      },
      <String, dynamic>{
        'id': 11,
        'name': 'Kota Tua Jakarta',
        'location': 'Jakarta Barat, DKI Jakarta',
        'ticket_price': 10000,
        'image_url':
            'https://images.unsplash.com/photo-1555899434-94d1368aa7af?auto=format&fit=crop&w=900&q=80',
        'description':
            'Kawasan bersejarah bergaya arsitektur kolonial dengan museum Fatahillah, sepeda ontel, dan kuliner Betawi.',
        'category_id': 2,
        'city_id': 10,
      },
      <String, dynamic>{
        'id': 12,
        'name': 'Pantai Pink Lombok',
        'location': 'Lombok Timur, NTB',
        'ticket_price': 40000,
        'image_url':
            'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=900&q=80',
        'description':
            'Pantai unik berpasir merah muda alami dengan air laut sebening kristal yang tenang untuk berenang dan berfoto.',
        'category_id': 1,
        'city_id': 6,
      },
    ];
  }

  static List<Map<String, dynamic>> _seedCategories() {
    return <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'name': 'Pantai',
        'description': 'Destinasi laut, pulau tropis, dan pesisir eksotis.',
      },
      <String, dynamic>{
        'id': 2,
        'name': 'Sejarah',
        'description': 'Candi, museum, dan situs cagar budaya.',
      },
      <String, dynamic>{
        'id': 3,
        'name': 'Alam',
        'description': 'Pegunungan, danau vulkanik, dan taman nasional.',
      },
      <String, dynamic>{
        'id': 4,
        'name': 'Kuliner',
        'description': 'Wisata rasa, pasar malam, dan hidangan khas daerah.',
      },
      <String, dynamic>{
        'id': 5,
        'name': 'Kota & Budaya',
        'description': 'Pusat seni, kampung adat, dan atraksi urban.',
      },
      <String, dynamic>{
        'id': 6,
        'name': 'Petualangan',
        'description': 'Pendakian gunung, trekking, dan olahraga air.',
      },
    ];
  }

  static List<Map<String, dynamic>> _seedCities() {
    return <Map<String, dynamic>>[
      <String, dynamic>{'id': 1, 'name': 'Badung', 'province': 'Bali'},
      <String, dynamic>{'id': 2, 'name': 'Magelang', 'province': 'Jawa Tengah'},
      <String, dynamic>{'id': 3, 'name': 'Samosir', 'province': 'Sumatera Utara'},
      <String, dynamic>{'id': 4, 'name': 'Waisai', 'province': 'Papua Barat'},
      <String, dynamic>{'id': 5, 'name': 'Probolinggo', 'province': 'Jawa Timur'},
      <String, dynamic>{'id': 6, 'name': 'Labuan Bajo', 'province': 'Nusa Tenggara Timur'},
      <String, dynamic>{'id': 7, 'name': 'Gianyar', 'province': 'Bali'},
      <String, dynamic>{'id': 8, 'name': 'Banyuwangi', 'province': 'Jawa Timur'},
      <String, dynamic>{'id': 9, 'name': 'Yogyakarta', 'province': 'DI Yogyakarta'},
      <String, dynamic>{'id': 10, 'name': 'Jakarta Barat', 'province': 'DKI Jakarta'},
    ];
  }

  static List<Map<String, dynamic>> _seedPackingLists() {
    return <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'item_name': 'Paspor & KTP',
        'quantity': 1,
        'is_packed': true,
      },
      <String, dynamic>{
        'id': 2,
        'item_name': 'Kaos Santai & Kemeja',
        'quantity': 4,
        'is_packed': true,
      },
      <String, dynamic>{
        'id': 3,
        'item_name': 'Sunscreen SPF 50+',
        'quantity': 1,
        'is_packed': true,
      },
      <String, dynamic>{
        'id': 4,
        'item_name': 'Powerbank 20.000mAh',
        'quantity': 1,
        'is_packed': false,
      },
      <String, dynamic>{
        'id': 5,
        'item_name': 'Jaket Windbreaker',
        'quantity': 1,
        'is_packed': false,
      },
      <String, dynamic>{
        'id': 6,
        'item_name': 'Kamera Mirrorless & Tripod',
        'quantity': 1,
        'is_packed': true,
      },
      <String, dynamic>{
        'id': 7,
        'item_name': 'Obat-obatan Pribadi & P3K',
        'quantity': 1,
        'is_packed': false,
      },
      <String, dynamic>{
        'id': 8,
        'item_name': 'Sandal Gunung & Sepatu Trekking',
        'quantity': 2,
        'is_packed': false,
      },
    ];
  }

  static List<Map<String, dynamic>> _seedExpenses() {
    return <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'title': 'Tiket Pesawat PP Jakarta - Bali',
        'category': 'Transportasi',
        'amount': 1450000,
        'date': '2026-12-20',
      },
      <String, dynamic>{
        'id': 2,
        'title': 'Resort Ubud 2 Malam',
        'category': 'Akomodasi',
        'amount': 1200000,
        'date': '2026-12-21',
      },
      <String, dynamic>{
        'id': 3,
        'title': 'Makan Siang Seafood Jimbaran',
        'category': 'Makanan',
        'amount': 210000,
        'date': '2026-12-21',
      },
      <String, dynamic>{
        'id': 4,
        'title': 'Sewa Motor Harian (3 Hari)',
        'category': 'Transportasi',
        'amount': 240000,
        'date': '2026-12-22',
      },
      <String, dynamic>{
        'id': 5,
        'title': 'Tiket Fast Boat Nusa Penida',
        'category': 'Tiket Wisata',
        'amount': 300000,
        'date': '2026-12-23',
      },
      <String, dynamic>{
        'id': 6,
        'title': 'Kopi Luwak & Oleh-oleh Khas',
        'category': 'Belanja',
        'amount': 185000,
        'date': '2026-12-24',
      },
    ];
  }

  static List<Map<String, dynamic>> _seedBudgets() {
    return <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'title': 'Transportasi & Tiket',
        'limit_amount': 2500000,
        'category': 'Transportasi',
      },
      <String, dynamic>{
        'id': 2,
        'title': 'Hotel & Penginapan',
        'limit_amount': 2000000,
        'category': 'Akomodasi',
      },
      <String, dynamic>{
        'id': 3,
        'title': 'Kuliner & Jajanan',
        'limit_amount': 1000000,
        'category': 'Makanan',
      },
      <String, dynamic>{
        'id': 4,
        'title': 'Tiket Masuk & Tur',
        'limit_amount': 800000,
        'category': 'Tiket Wisata',
      },
      <String, dynamic>{
        'id': 5,
        'title': 'Oleh-oleh & Belanja',
        'limit_amount': 600000,
        'category': 'Belanja',
      },
    ];
  }

  static List<Map<String, dynamic>> _seedReviews() {
    return <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'destination_name': 'Pantai Kuta',
        'rating': 5,
        'comment': 'Pantai bersih dengan sunset yang sangat indah dan banyak pilihan kuliner sekitar.',
      },
      <String, dynamic>{
        'id': 2,
        'destination_name': 'Candi Borobudur',
        'rating': 5,
        'comment': 'Bangunan bersejarah yang sangat megah, datang saat pagi hari udaranya sejuk sekali.',
      },
      <String, dynamic>{
        'id': 3,
        'destination_name': 'Kepulauan Raja Ampat',
        'rating': 5,
        'comment': 'Air lautnya sebening kaca dan terumbu karangnya masih sangat terjaga.',
      },
      <String, dynamic>{
        'id': 4,
        'destination_name': 'Gunung Bromo',
        'rating': 5,
        'comment': 'Pengalaman naik jeep menembus lautan pasir menuju sunrise Penanjakan tidak terlupakan.',
      },
      <String, dynamic>{
        'id': 5,
        'destination_name': 'Labuan Bajo & Pulau Padar',
        'rating': 4,
        'comment': 'Pemandangan dari puncak Padar luar biasa, siapkan air minum yang cukup saat mendaki.',
      },
      <String, dynamic>{
        'id': 6,
        'destination_name': 'Malioboro & Keraton',
        'rating': 4,
        'comment': 'Suasana malamnya hangat dan ramah pejalan kaki, wajib coba wedang ronde dan gudeg.',
      },
    ];
  }

  static List<Map<String, dynamic>> _seedBucketLists() {
    return <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'place_name': 'Danau Toba & Pulau Samosir',
        'target_date': '2027-06-15',
        'notes': 'Sewa perahu kayu tradisional dan menginap di tepi danau Tuk-Tuk.',
      },
      <String, dynamic>{
        'id': 2,
        'place_name': 'Kepulauan Raja Ampat',
        'target_date': '2027-12-10',
        'notes': 'Snorkeling di sekitar Pulau Wayag dan berfoto di puncak Piaynemo.',
      },
      <String, dynamic>{
        'id': 3,
        'place_name': 'Gunung Bromo & Kawah Ijen',
        'target_date': '2027-08-17',
        'notes': 'Open trip overland Jawa Timur berburu golden sunrise dan Blue Fire.',
      },
      <String, dynamic>{
        'id': 4,
        'place_name': 'Sailing Labuan Bajo',
        'target_date': '2027-09-22',
        'notes': 'Sewa kapal phinisi 3D2N mengunjungi Pulau Komodo, Padar, dan Pink Beach.',
      },
      <String, dynamic>{
        'id': 5,
        'place_name': 'Banda Neira, Maluku',
        'target_date': '2028-04-05',
        'notes': 'Menjelajah Benteng Belgica dan menikmati laut rempah-rempah.',
      },
    ];
  }

  static List<Map<String, dynamic>> _seedTravelTips() {
    return <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'title': 'Pesan tiket & akomodasi lebih awal',
        'category': 'Transportasi',
        'content': 'Pesan tiket pesawat dan penginapan minimal 3-4 minggu sebelum keberangkatan agar harga jauh lebih hemat.',
      },
      <String, dynamic>{
        'id': 2,
        'title': 'Siapkan uang tunai secukupnya',
        'category': 'Keuangan',
        'content': 'Bawa uang tunai pecahan kecil untuk warung lokal, retribusi wisata, dan parkir di daerah terpencil.',
      },
      <String, dynamic>{
        'id': 3,
        'title': 'Gunakan packing cube agar koper rapi',
        'category': 'Persiapan',
        'content': 'Pisahkan pakaian harian, pakaian basah, dan perlengkapan mandi dalam pouch terpisah agar mudah dicari.',
      },
      <String, dynamic>{
        'id': 4,
        'title': 'Simpan salinan dokumen digital',
        'category': 'Keamanan',
        'content': 'Foto KTP, paspor, dan e-ticket lalu simpan di penyimpanan cloud agar tetap aman saat sinyal terbatas.',
      },
      <String, dynamic>{
        'id': 5,
        'title': 'Cek musim & prakiraan cuaca lokal',
        'category': 'Perencanaan',
        'content': 'Beberapa destinasi bahari dan pendakian memiliki musim terbaik tertentu untuk menghindari gelombang tinggi.',
      },
      <String, dynamic>{
        'id': 6,
        'title': 'Datang lebih pagi ke destinasi populer',
        'category': 'Eksplorasi',
        'content': 'Mengunjungi spot wisata pukul 06.00-08.00 pagi membantu menghindari keramaian dan mendapatkan pencahayaan foto terbaik.',
      },
    ];
  }

  static List<Map<String, dynamic>> _seedTrips() {
    return <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'title': 'Liburan Akhir Tahun Bali & Nusa Penida',
        'start_date': '2026-12-20',
        'end_date': '2026-12-24',
        'status': 'ongoing',
      },
      <String, dynamic>{
        'id': 2,
        'title': 'Wisata Sejarah & Kuliner Yogyakarta',
        'start_date': '2027-02-14',
        'end_date': '2027-02-17',
        'status': 'planned',
      },
      <String, dynamic>{
        'id': 3,
        'title': 'Eksplorasi Sunrise Bromo & Kawah Ijen',
        'start_date': '2027-05-01',
        'end_date': '2027-05-04',
        'status': 'planned',
      },
      <String, dynamic>{
        'id': 4,
        'title': 'Sailing Trip Labuan Bajo & Pulau Komodo',
        'start_date': '2027-08-20',
        'end_date': '2027-08-23',
        'status': 'planned',
      },
    ];
  }

  static List<Map<String, dynamic>> _seedItineraries() {
    return <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'trip_id': 1,
        'time': '09:30',
        'activity_name': 'Tiba di Bandara Ngurah Rai & Check-in Hotel',
        'location': 'Kuta, Badung, Bali',
      },
      <String, dynamic>{
        'id': 2,
        'trip_id': 1,
        'time': '16:30',
        'activity_name': 'Menikmati Sunset & Bersantai di Pantai Kuta',
        'location': 'Pantai Kuta, Bali',
      },
      <String, dynamic>{
        'id': 3,
        'trip_id': 1,
        'time': '08:00',
        'activity_name': 'Menyeberang Fast Boat ke Nusa Penida & Kelingking Beach',
        'location': 'Nusa Penida, Klungkung',
      },
      <String, dynamic>{
        'id': 4,
        'trip_id': 2,
        'time': '05:30',
        'activity_name': 'Sunrise Tour di Candi Borobudur',
        'location': 'Magelang, Jawa Tengah',
      },
      <String, dynamic>{
        'id': 5,
        'trip_id': 2,
        'time': '19:00',
        'activity_name': 'Wisata Kuliner & Belanja Batik di Malioboro',
        'location': 'Jl. Malioboro, Yogyakarta',
      },
      <String, dynamic>{
        'id': 6,
        'trip_id': 3,
        'time': '03:00',
        'activity_name': 'Jeep 4x4 menuju Penanjakan Golden Sunrise',
        'location': 'Taman Nasional Bromo Tengger Semeru',
      },
    ];
  }

  static List<Map<String, dynamic>> _seedAccommodations() {
    return <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'trip_id': 1,
        'name': 'Trive Beachfront Resort Kuta',
        'address': 'Jl. Pantai Kuta No. 45, Badung, Bali',
        'price_per_night': 650000,
        'notes': 'Termasuk sarapan pagi & akses kolam renang.',
      },
      <String, dynamic>{
        'id': 2,
        'trip_id': 1,
        'name': 'Ubud Serenity Villa',
        'address': 'Jl. Raya Tegalalang No. 12, Gianyar, Bali',
        'price_per_night': 850000,
        'notes': 'Pemandangan sawah terasering, check-in pukul 14.00.',
      },
      <String, dynamic>{
        'id': 3,
        'trip_id': 2,
        'name': 'Malioboro Heritage Hotel',
        'address': 'Jl. Sosrowijayan No. 8, Yogyakarta',
        'price_per_night': 480000,
        'notes': 'Jalan kaki 3 menit ke Malioboro.',
      },
      <String, dynamic>{
        'id': 4,
        'trip_id': 3,
        'name': 'Bromo Cliffside Lodge',
        'address': 'Cemoro Lawang, Probolinggo, Jawa Timur',
        'price_per_night': 550000,
        'notes': 'Dekat titik kumpul jeep Bromo.',
      },
    ];
  }
}
