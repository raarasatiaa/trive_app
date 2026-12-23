import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// REST API palsu di memori untuk menguji service dan layar Trive.
class FakeApi {
  FakeApi({
    List<Map<String, dynamic>>? destinations,
    List<Map<String, dynamic>>? categories,
    List<Map<String, dynamic>>? cities,
    List<Map<String, dynamic>>? packingLists,
    List<Map<String, dynamic>>? expenses,
    List<Map<String, dynamic>>? budgets,
    this.expectedToken = 'mock-token',
  }) : destinations = destinations ?? _seedDestinations(),
       categories = categories ?? _seedCategories(),
       cities = cities ?? _seedCities(),
       packingLists = packingLists ?? _seedPackingLists(),
       expenses = expenses ?? _seedExpenses(),
       budgets = budgets ?? _seedBudgets();

  final List<Map<String, dynamic>> destinations;
  final List<Map<String, dynamic>> categories;
  final List<Map<String, dynamic>> cities;
  final List<Map<String, dynamic>> packingLists;
  final List<Map<String, dynamic>> expenses;
  final List<Map<String, dynamic>> budgets;
  final List<http.Request> requests = <http.Request>[];
  final String expectedToken;

  int _nextId = 100;

  MockClient get client => MockClient(_handle);

  Future<http.Response> _handle(http.Request request) async {
    requests.add(request);
    final List<String> segments = request.url.pathSegments;

    if (segments.length < 2 || segments.first != 'api') {
      return _json(<String, Object>{
        'message': 'Endpoint tidak ditemukan.',
      }, 404);
    }
    if (request.headers['authorization'] != 'Bearer $expectedToken') {
      return _json(<String, Object>{'message': 'Sesi tidak valid.'}, 401);
    }

    final List<Map<String, dynamic>>? collection = switch (segments[1]) {
      'destinations' => destinations,
      'categories' => categories,
      'cities' => cities,
      'packing_lists' => packingLists,
      'expenses' => expenses,
      'budgets' => budgets,
      _ => null,
    };
    if (collection == null) {
      return _json(<String, Object>{
        'message': 'Endpoint tidak ditemukan.',
      }, 404);
    }

    if (segments.length == 2) {
      if (request.method == 'GET') {
        return _json(<String, Object>{'data': collection}, 200);
      }
      if (request.method == 'POST') {
        final Map<String, dynamic>? body = _decodeBody(request.body);
        if (body == null) {
          return _json(<String, Object>{
            'message': 'Body JSON tidak valid.',
          }, 400);
        }
        final Map<String, dynamic> item = <String, dynamic>{
          ...body,
          'id': _nextId++,
        };
        collection.add(item);
        return _json(<String, Object>{
          'data': item,
          'message': 'Data berhasil ditambahkan.',
        }, 201);
      }
      return _json(<String, Object>{'message': 'Metode tidak didukung.'}, 405);
    }

    if (segments.length != 3) {
      return _json(<String, Object>{
        'message': 'Endpoint tidak ditemukan.',
      }, 404);
    }

    final int? id = int.tryParse(segments[2]);
    if (id == null) {
      return _json(<String, Object>{'message': 'Data tidak ditemukan.'}, 404);
    }

    final int index = collection.indexWhere(
      (Map<String, dynamic> item) => item['id'] == id,
    );
    if (index == -1) {
      return _json(<String, Object>{'message': 'Data tidak ditemukan.'}, 404);
    }

    switch (request.method) {
      case 'GET':
        return _json(<String, Object>{'data': collection[index]}, 200);
      case 'PUT':
        final Map<String, dynamic>? body = _decodeBody(request.body);
        if (body == null) {
          return _json(<String, Object>{
            'message': 'Body JSON tidak valid.',
          }, 400);
        }
        final Map<String, dynamic> updated = <String, dynamic>{
          ...body,
          'id': id,
        };
        collection[index] = updated;
        return _json(<String, Object>{
          'data': updated,
          'message': 'Data berhasil diperbarui.',
        }, 200);
      case 'DELETE':
        collection.removeAt(index);
        return _json(<String, Object>{
          'message': 'Data berhasil dihapus.',
        }, 200);
      default:
        return _json(<String, Object>{
          'message': 'Metode tidak didukung.',
        }, 405);
    }
  }

  Map<String, dynamic>? _decodeBody(String body) {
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

  http.Response _json(Object body, int statusCode) {
    return http.Response(
      jsonEncode(body),
      statusCode,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }

  static List<Map<String, dynamic>> _seedDestinations() {
    return <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'name': 'Pantai Kuta',
        'location': 'Badung, Bali',
        'ticket_price': 50000,
        'image_url': '',
        'description': 'Pantai populer dengan sunset.',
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
    ];
  }

  static List<Map<String, dynamic>> _seedCities() {
    return <Map<String, dynamic>>[
      <String, dynamic>{'id': 1, 'name': 'Badung', 'province': 'Bali'},
      <String, dynamic>{'id': 2, 'name': 'Magelang', 'province': 'Jawa Tengah'},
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
    ];
  }
}
