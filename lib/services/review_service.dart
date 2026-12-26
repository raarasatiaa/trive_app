import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/review.dart';
import '../utils/constants.dart';
import 'api_helpers.dart';
import 'auth_service.dart';
import 'demo_store.dart';

/// Layanan CRUD untuk resource review destinasi.
class ReviewService {
  ReviewService._();

  /// GET daftar review.
  static Future<List<Review>> getReviews() async {
    if (AppConstants.useDemoMode) {
      final List<Map<String, dynamic>> items = await DemoStore.getReviews();
      return items.map(Review.fromJson).toList();
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.get(Uri.parse(AppConstants.reviewsEndpoint), headers: headers),
    );

    ensureSuccess(response, fallbackMessage: 'Gagal memuat daftar review.');
    final List<Map<String, dynamic>> items = readJsonList(
      response,
      fallbackMessage: 'Format data review tidak valid.',
    );
    return items.map(Review.fromJson).toList();
  }

  /// GET detail review berdasarkan [id].
  static Future<Review> getReview(int id) async {
    if (AppConstants.useDemoMode) {
      return Review.fromJson(await DemoStore.getReview(id));
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.get(
        Uri.parse('${AppConstants.reviewsEndpoint}/$id'),
        headers: headers,
      ),
    );

    ensureSuccess(response, fallbackMessage: 'Gagal memuat detail review.');
    final Map<String, dynamic> data = readJsonObject(
      response,
      fallbackMessage: 'Format data review tidak valid.',
    );
    return Review.fromJson(data);
  }

  /// POST review baru.
  static Future<void> createReview(Review review) async {
    final Map<String, dynamic> payload = review.toJson()..remove('id');
    if (AppConstants.useDemoMode) {
      await DemoStore.createReview(payload);
      return;
    }
    final Map<String, String> headers = await _jsonHeaders();
    final http.Response response = await sendRequest(
      () => http.post(
        Uri.parse(AppConstants.reviewsEndpoint),
        headers: headers,
        body: jsonEncode(payload),
      ),
    );

    ensureSuccess(response, fallbackMessage: 'Gagal menambahkan review.');
  }

  /// PUT review yang sudah ada.
  static Future<void> updateReview(Review review) async {
    final Map<String, dynamic> payload = review.toJson()..remove('id');
    if (AppConstants.useDemoMode) {
      await DemoStore.updateReview(review.id, payload);
      return;
    }
    final Map<String, String> headers = await _jsonHeaders();
    final http.Response response = await sendRequest(
      () => http.put(
        Uri.parse('${AppConstants.reviewsEndpoint}/${review.id}'),
        headers: headers,
        body: jsonEncode(payload),
      ),
    );

    ensureSuccess(response, fallbackMessage: 'Gagal memperbarui review.');
  }

  /// DELETE review berdasarkan [id].
  static Future<void> deleteReview(int id) async {
    if (AppConstants.useDemoMode) {
      await DemoStore.deleteReview(id);
      return;
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.delete(
        Uri.parse('${AppConstants.reviewsEndpoint}/$id'),
        headers: headers,
      ),
    );

    ensureSuccess(response, fallbackMessage: 'Gagal menghapus review.');
  }

  static Future<Map<String, String>> _jsonHeaders() async {
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    return <String, String>{...headers, 'Content-Type': 'application/json'};
  }
}
