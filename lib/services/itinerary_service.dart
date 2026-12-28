import '../models/itinerary.dart';
import '../utils/constants.dart';
import 'api_service.dart';
import 'demo_store.dart';

class ItineraryService {
  List<dynamic> _items(dynamic r) => r is List ? r : (r is Map && r['data'] is List ? r['data'] as List : []);

  Future<List<Itinerary>> getByTrip(int tripId) async {
    if (AppConstants.useDemoMode) {
      final List<Map<String, dynamic>> raw =
          await DemoStore.getItinerariesByTrip(tripId);
      return raw.map(Itinerary.fromJson).toList();
    }
    return _items(await ApiService.get('/trips/$tripId/itineraries'))
        .map((e) => Itinerary.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<Itinerary> create(Itinerary item) async {
    if (AppConstants.useDemoMode) {
      return Itinerary.fromJson(await DemoStore.createItinerary(item.toJson()));
    }
    final r = await ApiService.post('/itineraries', item.toJson());
    final d = r is Map && r['data'] is Map ? r['data'] : r;
    return Itinerary.fromJson(Map<String, dynamic>.from(d));
  }

  Future<Itinerary> update(Itinerary item) async {
    if (AppConstants.useDemoMode) {
      return Itinerary.fromJson(
        await DemoStore.updateItinerary(item.id ?? 0, item.toJson()),
      );
    }
    final r = await ApiService.put('/itineraries/${item.id}', item.toJson());
    final d = r is Map && r['data'] is Map ? r['data'] : r;
    return Itinerary.fromJson(Map<String, dynamic>.from(d));
  }

  Future<void> delete(int id) async {
    if (AppConstants.useDemoMode) {
      await DemoStore.deleteItinerary(id);
      return;
    }
    await ApiService.delete('/itineraries/$id');
  }
}
