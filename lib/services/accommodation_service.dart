import '../models/accommodation.dart';
import '../utils/constants.dart';
import 'api_service.dart';
import 'demo_store.dart';

class AccommodationService {
  List<dynamic> _items(dynamic r) => r is List ? r : (r is Map && r['data'] is List ? r['data'] as List : []);

  Future<List<Accommodation>> getByTrip(int tripId) async {
    if (AppConstants.useDemoMode) {
      final List<Map<String, dynamic>> raw =
          await DemoStore.getAccommodationsByTrip(tripId);
      return raw.map(Accommodation.fromJson).toList();
    }
    return _items(await ApiService.get('/trips/$tripId/accommodations'))
        .map((e) => Accommodation.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<Accommodation> create(int tripId, Accommodation item) async {
    if (AppConstants.useDemoMode) {
      return Accommodation.fromJson(
        await DemoStore.createAccommodation(tripId, item.toJson()),
      );
    }
    final r = await ApiService.post('/trips/$tripId/accommodations', item.toJson());
    final d = r is Map && r['data'] is Map ? r['data'] : r;
    return Accommodation.fromJson(Map<String, dynamic>.from(d));
  }

  Future<Accommodation> update(Accommodation item) async {
    if (AppConstants.useDemoMode) {
      return Accommodation.fromJson(
        await DemoStore.updateAccommodation(item.id ?? 0, item.toJson()),
      );
    }
    final r = await ApiService.put('/accommodations/${item.id}', item.toJson());
    final d = r is Map && r['data'] is Map ? r['data'] : r;
    return Accommodation.fromJson(Map<String, dynamic>.from(d));
  }

  Future<void> delete(int id) async {
    if (AppConstants.useDemoMode) {
      await DemoStore.deleteAccommodation(id);
      return;
    }
    await ApiService.delete('/accommodations/$id');
  }
}
