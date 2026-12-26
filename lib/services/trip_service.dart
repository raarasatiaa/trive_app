import '../models/trip.dart';
import 'api_service.dart';

class TripService {
  static List<dynamic> _items(dynamic response) =>
      response is List ? response : (response is Map && response['data'] is List ? response['data'] as List : []);

  Future<List<Trip>> getTrips() async =>
      _items(await ApiService.get('/trips')).map((e) => Trip.fromJson(Map<String, dynamic>.from(e))).toList();

  Future<Trip> getTrip(int id) async {
    final response = await ApiService.get('/trips/$id');
    final data = response is Map && response['data'] is Map ? response['data'] : response;
    return Trip.fromJson(Map<String, dynamic>.from(data));
  }

  Future<Trip> createTrip(Trip trip) async {
    final response = await ApiService.post('/trips', trip.toJson());
    final data = response is Map && response['data'] is Map ? response['data'] : response;
    return Trip.fromJson(Map<String, dynamic>.from(data));
  }

  Future<Trip> updateTrip(Trip trip) async {
    final response = await ApiService.put('/trips/${trip.id}', trip.toJson());
    final data = response is Map && response['data'] is Map ? response['data'] : response;
    return Trip.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> deleteTrip(int id) => ApiService.delete('/trips/$id');
}
