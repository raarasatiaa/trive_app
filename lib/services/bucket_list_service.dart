import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/bucket_list.dart';
import '../utils/constants.dart';
import 'api_helpers.dart';
import 'auth_service.dart';
import 'demo_store.dart';

/// Layanan CRUD untuk resource bucket list.
class BucketListService {
  BucketListService._();

  /// GET daftar bucket list.
  static Future<List<BucketList>> getBucketLists() async {
    if (AppConstants.useDemoMode) {
      final List<Map<String, dynamic>> items =
          await DemoStore.getBucketLists();
      return items.map(BucketList.fromJson).toList();
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.get(
        Uri.parse(AppConstants.bucketListsEndpoint),
        headers: headers,
      ),
    );

    ensureSuccess(
      response,
      fallbackMessage: 'Gagal memuat daftar bucket list.',
    );
    final List<Map<String, dynamic>> items = readJsonList(
      response,
      fallbackMessage: 'Format data bucket list tidak valid.',
    );
    return items.map(BucketList.fromJson).toList();
  }

  /// GET detail bucket list berdasarkan [id].
  static Future<BucketList> getBucketList(int id) async {
    if (AppConstants.useDemoMode) {
      return BucketList.fromJson(await DemoStore.getBucketList(id));
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.get(
        Uri.parse('${AppConstants.bucketListsEndpoint}/$id'),
        headers: headers,
      ),
    );

    ensureSuccess(
      response,
      fallbackMessage: 'Gagal memuat detail bucket list.',
    );
    final Map<String, dynamic> data = readJsonObject(
      response,
      fallbackMessage: 'Format data bucket list tidak valid.',
    );
    return BucketList.fromJson(data);
  }

  /// POST bucket list baru.
  static Future<void> createBucketList(BucketList item) async {
    final Map<String, dynamic> payload = item.toJson()..remove('id');
    if (AppConstants.useDemoMode) {
      await DemoStore.createBucketList(payload);
      return;
    }
    final Map<String, String> headers = await _jsonHeaders();
    final http.Response response = await sendRequest(
      () => http.post(
        Uri.parse(AppConstants.bucketListsEndpoint),
        headers: headers,
        body: jsonEncode(payload),
      ),
    );

    ensureSuccess(response, fallbackMessage: 'Gagal menambahkan bucket list.');
  }

  /// PUT bucket list yang sudah ada.
  static Future<void> updateBucketList(BucketList item) async {
    final Map<String, dynamic> payload = item.toJson()..remove('id');
    if (AppConstants.useDemoMode) {
      await DemoStore.updateBucketList(item.id, payload);
      return;
    }
    final Map<String, String> headers = await _jsonHeaders();
    final http.Response response = await sendRequest(
      () => http.put(
        Uri.parse('${AppConstants.bucketListsEndpoint}/${item.id}'),
        headers: headers,
        body: jsonEncode(payload),
      ),
    );

    ensureSuccess(response, fallbackMessage: 'Gagal memperbarui bucket list.');
  }

  /// DELETE bucket list berdasarkan [id].
  static Future<void> deleteBucketList(int id) async {
    if (AppConstants.useDemoMode) {
      await DemoStore.deleteBucketList(id);
      return;
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.delete(
        Uri.parse('${AppConstants.bucketListsEndpoint}/$id'),
        headers: headers,
      ),
    );

    ensureSuccess(response, fallbackMessage: 'Gagal menghapus bucket list.');
  }

  static Future<Map<String, String>> _jsonHeaders() async {
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    return <String, String>{...headers, 'Content-Type': 'application/json'};
  }
}
