import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../utils/constants.dart';
import 'api_helpers.dart';
import 'auth_service.dart';
import 'demo_store.dart';

/// Layanan CRUD untuk resource kategori.
class CategoryService {
  CategoryService._();

  /// GET daftar kategori.
  static Future<List<Category>> getCategories() async {
    if (AppConstants.useDemoMode) {
      final List<Map<String, dynamic>> items = await DemoStore.getCategories();
      return items.map(Category.fromJson).toList();
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.get(
        Uri.parse(AppConstants.categoriesEndpoint),
        headers: headers,
      ),
    );

    ensureSuccess(response, fallbackMessage: 'Gagal memuat daftar kategori.');
    final List<Map<String, dynamic>> items = readJsonList(
      response,
      fallbackMessage: 'Format data kategori tidak valid.',
    );
    return items.map(Category.fromJson).toList();
  }

  /// GET detail kategori berdasarkan [id].
  static Future<Category> getCategory(int id) async {
    if (AppConstants.useDemoMode) {
      return Category.fromJson(await DemoStore.getCategory(id));
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.get(
        Uri.parse('${AppConstants.categoriesEndpoint}/$id'),
        headers: headers,
      ),
    );

    ensureSuccess(response, fallbackMessage: 'Gagal memuat detail kategori.');
    final Map<String, dynamic> data = readJsonObject(
      response,
      fallbackMessage: 'Format data kategori tidak valid.',
    );
    return Category.fromJson(data);
  }

  /// POST kategori baru.
  static Future<void> createCategory(Category category) async {
    final Map<String, dynamic> payload = category.toJson()..remove('id');
    if (AppConstants.useDemoMode) {
      await DemoStore.createCategory(payload);
      return;
    }
    final Map<String, String> headers = await _jsonHeaders();
    final http.Response response = await sendRequest(
      () => http.post(
        Uri.parse(AppConstants.categoriesEndpoint),
        headers: headers,
        body: jsonEncode(payload),
      ),
    );

    ensureSuccess(response, fallbackMessage: 'Gagal menambahkan kategori.');
  }

  /// PUT kategori yang sudah ada.
  static Future<void> updateCategory(Category category) async {
    final Map<String, dynamic> payload = category.toJson()..remove('id');
    if (AppConstants.useDemoMode) {
      await DemoStore.updateCategory(category.id, payload);
      return;
    }
    final Map<String, String> headers = await _jsonHeaders();
    final http.Response response = await sendRequest(
      () => http.put(
        Uri.parse('${AppConstants.categoriesEndpoint}/${category.id}'),
        headers: headers,
        body: jsonEncode(payload),
      ),
    );

    ensureSuccess(response, fallbackMessage: 'Gagal memperbarui kategori.');
  }

  /// DELETE kategori berdasarkan [id].
  static Future<void> deleteCategory(int id) async {
    if (AppConstants.useDemoMode) {
      await DemoStore.deleteCategory(id);
      return;
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.delete(
        Uri.parse('${AppConstants.categoriesEndpoint}/$id'),
        headers: headers,
      ),
    );

    ensureSuccess(response, fallbackMessage: 'Gagal menghapus kategori.');
  }

  static Future<Map<String, String>> _jsonHeaders() async {
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    return <String, String>{...headers, 'Content-Type': 'application/json'};
  }
}
