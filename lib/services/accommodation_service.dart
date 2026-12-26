import '../models/accommodation.dart';
import 'api_service.dart';

class AccommodationService {
  List<dynamic> _items(dynamic r) => r is List ? r : (r is Map && r['data'] is List ? r['data'] as List : []);

  Future<List<Accommodation>> getByTrip(int tripId) async =>
      _items(await ApiService.get('/trips/$tripId/accommodations'))
          .map((e) => Accommodation.fromJson(Map<String, dynamic>.from(e))).toList();

  Future<Accommodation> create(int tripId, Accommodation item) async {
    final r = await ApiService.post('/trips/$tripId/accommodations', item.toJson());
    final d = r is Map && r['data'] is Map ? r['data'] : r;
    return Accommodation.fromJson(Map<String, dynamic>.from(d));
  }

  Future<Accommodation> update(Accommodation item) async {
    final r = await ApiService.put('/accommodations/${item.id}', item.toJson());
    final d = r is Map && r['data'] is Map ? r['data'] : r;
    return Accommodation.fromJson(Map<String, dynamic>.from(d));
  }

  Future<void> delete(int id) => ApiService.delete('/accommodations/$id');
}
