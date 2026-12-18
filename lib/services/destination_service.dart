import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/destination.dart';
import '../utils/constants.dart';
import 'api_helpers.dart';
import 'auth_service.dart';
import 'demo_store.dart';

/// Layanan CRUD untuk resource destinasi.
class DestinationService {
  DestinationService._();

  /// GET daftar destinasi.
  static Future<List<Destination>> getDestinations() async {
    if (AppConstants.useDemoMode) {
      final List<Map<String, dynamic>> items =
          await DemoStore.getDestinations();
      return items.map(Destination.fromJson).toList();
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.get(
        Uri.parse(AppConstants.destinationsEndpoint),
        headers: headers,
      ),
    );

    ensureSuccess(response, fallbackMessage: 'Gagal memuat daftar destinasi.');
    final List<Map<String, dynamic>> items = readJsonList(
      response,
      fallbackMessage: 'Format data destinasi tidak valid.',
    );
    return items.map(Destination.fromJson).toList();
  }

  /// GET detail destinasi berdasarkan [id].
  static Future<Destination> getDestination(int id) async {
    if (AppConstants.useDemoMode) {
      return Destination.fromJson(await DemoStore.getDestination(id));
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.get(
        Uri.parse('${AppConstants.destinationsEndpoint}/$id'),
        headers: headers,
      ),
    );

    ensureSuccess(response, fallbackMessage: 'Gagal memuat detail destinasi.');
    final Map<String, dynamic> data = readJsonObject(
      response,
      fallbackMessage: 'Format data destinasi tidak valid.',
    );
    return Destination.fromJson(data);
  }

  /// POST destinasi baru.
  static Future<void> createDestination(Destination destination) async {
    final Map<String, dynamic> payload = destination.toJson()..remove('id');
    if (AppConstants.useDemoMode) {
      await DemoStore.createDestination(payload);
      return;
    }
    final Map<String, String> headers = await _jsonHeaders();
    final http.Response response = await sendRequest(
      () => http.post(
        Uri.parse(AppConstants.destinationsEndpoint),
        headers: headers,
        body: jsonEncode(payload),
      ),
    );

    ensureSuccess(response, fallbackMessage: 'Gagal menambahkan destinasi.');
  }

  /// PUT destinasi yang sudah ada.
  static Future<void> updateDestination(Destination destination) async {
    final Map<String, dynamic> payload = destination.toJson()..remove('id');
    if (AppConstants.useDemoMode) {
      await DemoStore.updateDestination(destination.id, payload);
      return;
    }
    final Map<String, String> headers = await _jsonHeaders();
    final http.Response response = await sendRequest(
      () => http.put(
        Uri.parse('${AppConstants.destinationsEndpoint}/${destination.id}'),
        headers: headers,
        body: jsonEncode(payload),
      ),
    );

    ensureSuccess(response, fallbackMessage: 'Gagal memperbarui destinasi.');
  }

  /// DELETE destinasi berdasarkan [id].
  static Future<void> deleteDestination(int id) async {
    if (AppConstants.useDemoMode) {
      await DemoStore.deleteDestination(id);
      return;
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.delete(
        Uri.parse('${AppConstants.destinationsEndpoint}/$id'),
        headers: headers,
      ),
    );

    ensureSuccess(response, fallbackMessage: 'Gagal menghapus destinasi.');
  }

  static Future<Map<String, String>> _jsonHeaders() async {
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    return <String, String>{...headers, 'Content-Type': 'application/json'};
  }
}
