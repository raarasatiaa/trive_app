import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/city.dart';
import '../utils/constants.dart';
import 'api_helpers.dart';
import 'auth_service.dart';
import 'demo_store.dart';

/// Layanan CRUD untuk resource kota.
class CityService {
  CityService._();

  /// GET daftar kota.
  static Future<List<City>> getCities() async {
    if (AppConstants.useDemoMode) {
      final List<Map<String, dynamic>> items = await DemoStore.getCities();
      return items.map(City.fromJson).toList();
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.get(Uri.parse(AppConstants.citiesEndpoint), headers: headers),
    );

    ensureSuccess(response, fallbackMessage: 'Gagal memuat daftar kota.');
    final List<Map<String, dynamic>> items = readJsonList(
      response,
      fallbackMessage: 'Format data kota tidak valid.',
    );
    return items.map(City.fromJson).toList();
  }

  /// GET detail kota berdasarkan [id].
  static Future<City> getCity(int id) async {
    if (AppConstants.useDemoMode) {
      return City.fromJson(await DemoStore.getCity(id));
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.get(
        Uri.parse('${AppConstants.citiesEndpoint}/$id'),
        headers: headers,
      ),
    );

    ensureSuccess(response, fallbackMessage: 'Gagal memuat detail kota.');
    final Map<String, dynamic> data = readJsonObject(
      response,
      fallbackMessage: 'Format data kota tidak valid.',
    );
    return City.fromJson(data);
  }

  /// POST kota baru.
  static Future<void> createCity(City city) async {
    final Map<String, dynamic> payload = city.toJson()..remove('id');
    if (AppConstants.useDemoMode) {
      await DemoStore.createCity(payload);
      return;
    }
    final Map<String, String> headers = await _jsonHeaders();
    final http.Response response = await sendRequest(
      () => http.post(
        Uri.parse(AppConstants.citiesEndpoint),
        headers: headers,
        body: jsonEncode(payload),
      ),
    );

    ensureSuccess(response, fallbackMessage: 'Gagal menambahkan kota.');
  }

  /// PUT kota yang sudah ada.
  static Future<void> updateCity(City city) async {
    final Map<String, dynamic> payload = city.toJson()..remove('id');
    if (AppConstants.useDemoMode) {
      await DemoStore.updateCity(city.id, payload);
      return;
    }
    final Map<String, String> headers = await _jsonHeaders();
    final http.Response response = await sendRequest(
      () => http.put(
        Uri.parse('${AppConstants.citiesEndpoint}/${city.id}'),
        headers: headers,
        body: jsonEncode(payload),
      ),
    );

    ensureSuccess(response, fallbackMessage: 'Gagal memperbarui kota.');
  }

  /// DELETE kota berdasarkan [id].
  static Future<void> deleteCity(int id) async {
    if (AppConstants.useDemoMode) {
      await DemoStore.deleteCity(id);
      return;
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.delete(
        Uri.parse('${AppConstants.citiesEndpoint}/$id'),
        headers: headers,
      ),
    );

    ensureSuccess(response, fallbackMessage: 'Gagal menghapus kota.');
  }

  static Future<Map<String, String>> _jsonHeaders() async {
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    return <String, String>{...headers, 'Content-Type': 'application/json'};
  }
}
