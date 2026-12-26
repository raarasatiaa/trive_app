import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/travel_tip.dart';
import '../utils/constants.dart';
import 'api_helpers.dart';
import 'auth_service.dart';
import 'demo_store.dart';

/// Layanan CRUD untuk resource tips perjalanan.
class TravelTipService {
  TravelTipService._();

  /// GET daftar tips perjalanan.
  static Future<List<TravelTip>> getTravelTips() async {
    if (AppConstants.useDemoMode) {
      final List<Map<String, dynamic>> items = await DemoStore.getTravelTips();
      return items.map(TravelTip.fromJson).toList();
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.get(
        Uri.parse(AppConstants.travelTipsEndpoint),
        headers: headers,
      ),
    );

    ensureSuccess(
      response,
      fallbackMessage: 'Gagal memuat daftar tips perjalanan.',
    );
    final List<Map<String, dynamic>> items = readJsonList(
      response,
      fallbackMessage: 'Format data tips perjalanan tidak valid.',
    );
    return items.map(TravelTip.fromJson).toList();
  }

  /// GET detail tips perjalanan berdasarkan [id].
  static Future<TravelTip> getTravelTip(int id) async {
    if (AppConstants.useDemoMode) {
      return TravelTip.fromJson(await DemoStore.getTravelTip(id));
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.get(
        Uri.parse('${AppConstants.travelTipsEndpoint}/$id'),
        headers: headers,
      ),
    );

    ensureSuccess(
      response,
      fallbackMessage: 'Gagal memuat detail tips perjalanan.',
    );
    final Map<String, dynamic> data = readJsonObject(
      response,
      fallbackMessage: 'Format data tips perjalanan tidak valid.',
    );
    return TravelTip.fromJson(data);
  }

  /// POST tips perjalanan baru.
  static Future<void> createTravelTip(TravelTip tip) async {
    final Map<String, dynamic> payload = tip.toJson()..remove('id');
    if (AppConstants.useDemoMode) {
      await DemoStore.createTravelTip(payload);
      return;
    }
    final Map<String, String> headers = await _jsonHeaders();
    final http.Response response = await sendRequest(
      () => http.post(
        Uri.parse(AppConstants.travelTipsEndpoint),
        headers: headers,
        body: jsonEncode(payload),
      ),
    );

    ensureSuccess(
      response,
      fallbackMessage: 'Gagal menambahkan tips perjalanan.',
    );
  }

  /// PUT tips perjalanan yang sudah ada.
  static Future<void> updateTravelTip(TravelTip tip) async {
    final Map<String, dynamic> payload = tip.toJson()..remove('id');
    if (AppConstants.useDemoMode) {
      await DemoStore.updateTravelTip(tip.id, payload);
      return;
    }
    final Map<String, String> headers = await _jsonHeaders();
    final http.Response response = await sendRequest(
      () => http.put(
        Uri.parse('${AppConstants.travelTipsEndpoint}/${tip.id}'),
        headers: headers,
        body: jsonEncode(payload),
      ),
    );

    ensureSuccess(
      response,
      fallbackMessage: 'Gagal memperbarui tips perjalanan.',
    );
  }

  /// DELETE tips perjalanan berdasarkan [id].
  static Future<void> deleteTravelTip(int id) async {
    if (AppConstants.useDemoMode) {
      await DemoStore.deleteTravelTip(id);
      return;
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.delete(
        Uri.parse('${AppConstants.travelTipsEndpoint}/$id'),
        headers: headers,
      ),
    );

    ensureSuccess(
      response,
      fallbackMessage: 'Gagal menghapus tips perjalanan.',
    );
  }

  static Future<Map<String, String>> _jsonHeaders() async {
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    return <String, String>{...headers, 'Content-Type': 'application/json'};
  }
}
