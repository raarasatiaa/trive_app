import '../models/itinerary.dart';
import 'api_service.dart';

class ItineraryService {
  List<dynamic> _items(dynamic r) => r is List ? r : (r is Map && r['data'] is List ? r['data'] as List : []);

  Future<List<Itinerary>> getByTrip(int tripId) async =>
      _items(await ApiService.get('/trips/$tripId/itineraries'))
          .map((e) => Itinerary.fromJson(Map<String, dynamic>.from(e))).toList();

  Future<Itinerary> create(Itinerary item) async {
    final r = await ApiService.post('/itineraries', item.toJson());
    final d = r is Map && r['data'] is Map ? r['data'] : r;
    return Itinerary.fromJson(Map<String, dynamic>.from(d));
  }

  Future<Itinerary> update(Itinerary item) async {
    final r = await ApiService.put('/itineraries/${item.id}', item.toJson());
    final d = r is Map && r['data'] is Map ? r['data'] : r;
    return Itinerary.fromJson(Map<String, dynamic>.from(d));
  }

  Future<void> delete(int id) => ApiService.delete('/itineraries/$id');
}
