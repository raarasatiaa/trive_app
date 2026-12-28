import '../models/trip.dart';
import '../utils/constants.dart';
import 'api_service.dart';
import 'demo_store.dart';

class TripService {
  static List<dynamic> _items(dynamic response) =>
      response is List ? response : (response is Map && response['data'] is List ? response['data'] as List : []);

  Future<List<Trip>> getTrips() async {
    if (AppConstants.useDemoMode) {
      final List<Map<String, dynamic>> raw = await DemoStore.getTrips();
      return raw.map(Trip.fromJson).toList();
    }
    return _items(await ApiService.get('/trips'))
        .map((e) => Trip.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<Trip> getTrip(int id) async {
    if (AppConstants.useDemoMode) {
      return Trip.fromJson(await DemoStore.getTrip(id));
    }
    final response = await ApiService.get('/trips/$id');
    final data = response is Map && response['data'] is Map ? response['data'] : response;
    return Trip.fromJson(Map<String, dynamic>.from(data));
  }

  Future<Trip> createTrip(Trip trip) async {
    if (AppConstants.useDemoMode) {
      return Trip.fromJson(await DemoStore.createTrip(trip.toJson()));
    }
    final response = await ApiService.post('/trips', trip.toJson());
    final data = response is Map && response['data'] is Map ? response['data'] : response;
    return Trip.fromJson(Map<String, dynamic>.from(data));
  }

  Future<Trip> updateTrip(Trip trip) async {
    if (AppConstants.useDemoMode) {
      return Trip.fromJson(
        await DemoStore.updateTrip(trip.id ?? 0, trip.toJson()),
      );
    }
    final response = await ApiService.put('/trips/${trip.id}', trip.toJson());
    final data = response is Map && response['data'] is Map ? response['data'] : response;
    return Trip.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> deleteTrip(int id) async {
    if (AppConstants.useDemoMode) {
      await DemoStore.deleteTrip(id);
      return;
    }
    await ApiService.delete('/trips/$id');
  }
}
