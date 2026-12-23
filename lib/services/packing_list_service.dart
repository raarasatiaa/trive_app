import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/packing_item.dart';
import '../utils/constants.dart';
import 'api_helpers.dart';
import 'auth_service.dart';
import 'demo_store.dart';

/// Layanan CRUD untuk resource packing list.
class PackingListService {
  PackingListService._();

  static Future<List<PackingItem>> getPackingLists() async {
    if (AppConstants.useDemoMode) {
      return (await DemoStore.getPackingLists())
          .map(PackingItem.fromJson)
          .toList();
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.get(Uri.parse(AppConstants.packingListsEndpoint), headers: headers),
    );
    ensureSuccess(response, fallbackMessage: 'Gagal memuat packing list.');
    return readJsonList(
      response,
      fallbackMessage: 'Format data packing list tidak valid.',
    ).map(PackingItem.fromJson).toList();
  }

  static Future<PackingItem> getPackingList(int id) async {
    if (AppConstants.useDemoMode) {
      return PackingItem.fromJson(await DemoStore.getPackingList(id));
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.get(
        Uri.parse('${AppConstants.packingListsEndpoint}/$id'),
        headers: headers,
      ),
    );
    ensureSuccess(response, fallbackMessage: 'Gagal memuat detail packing list.');
    return PackingItem.fromJson(
      readJsonObject(
        response,
        fallbackMessage: 'Format data packing list tidak valid.',
      ),
    );
  }

  static Future<void> createPackingList(PackingItem item) async {
    final Map<String, dynamic> payload = item.toJson()..remove('id');
    if (AppConstants.useDemoMode) {
      await DemoStore.createPackingList(payload);
      return;
    }
    final Map<String, String> headers = await _jsonHeaders();
    final http.Response response = await sendRequest(
      () => http.post(
        Uri.parse(AppConstants.packingListsEndpoint),
        headers: headers,
        body: jsonEncode(payload),
      ),
    );
    ensureSuccess(response, fallbackMessage: 'Gagal menambahkan item packing list.');
  }

  static Future<void> updatePackingList(PackingItem item) async {
    final Map<String, dynamic> payload = item.toJson()..remove('id');
    if (AppConstants.useDemoMode) {
      await DemoStore.updatePackingList(item.id, payload);
      return;
    }
    final Map<String, String> headers = await _jsonHeaders();
    final http.Response response = await sendRequest(
      () => http.put(
        Uri.parse('${AppConstants.packingListsEndpoint}/${item.id}'),
        headers: headers,
        body: jsonEncode(payload),
      ),
    );
    ensureSuccess(response, fallbackMessage: 'Gagal memperbarui packing list.');
  }

  static Future<void> deletePackingList(int id) async {
    if (AppConstants.useDemoMode) {
      await DemoStore.deletePackingList(id);
      return;
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.delete(
        Uri.parse('${AppConstants.packingListsEndpoint}/$id'),
        headers: headers,
      ),
    );
    ensureSuccess(response, fallbackMessage: 'Gagal menghapus packing list.');
  }

  static Future<Map<String, String>> _jsonHeaders() async {
    return <String, String>{
      ...await AuthService.getAuthHeaders(),
      'Content-Type': 'application/json',
    };
  }
}
