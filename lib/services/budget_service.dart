import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/budget.dart';
import '../utils/constants.dart';
import 'api_helpers.dart';
import 'auth_service.dart';
import 'demo_store.dart';

/// Layanan CRUD untuk resource budget.
class BudgetService {
  BudgetService._();

  static Future<List<Budget>> getBudgets() async {
    if (AppConstants.useDemoMode) {
      return (await DemoStore.getBudgets()).map(Budget.fromJson).toList();
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.get(Uri.parse(AppConstants.budgetsEndpoint), headers: headers),
    );
    ensureSuccess(response, fallbackMessage: 'Gagal memuat budget.');
    return readJsonList(
      response,
      fallbackMessage: 'Format data budget tidak valid.',
    ).map(Budget.fromJson).toList();
  }

  static Future<Budget> getBudget(int id) async {
    if (AppConstants.useDemoMode) {
      return Budget.fromJson(await DemoStore.getBudget(id));
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.get(
        Uri.parse('${AppConstants.budgetsEndpoint}/$id'),
        headers: headers,
      ),
    );
    ensureSuccess(response, fallbackMessage: 'Gagal memuat detail budget.');
    return Budget.fromJson(
      readJsonObject(
        response,
        fallbackMessage: 'Format data budget tidak valid.',
      ),
    );
  }

  static Future<void> createBudget(Budget budget) async {
    final Map<String, dynamic> payload = budget.toJson()..remove('id');
    if (AppConstants.useDemoMode) {
      await DemoStore.createBudget(payload);
      return;
    }
    final Map<String, String> headers = await _jsonHeaders();
    final http.Response response = await sendRequest(
      () => http.post(
        Uri.parse(AppConstants.budgetsEndpoint),
        headers: headers,
        body: jsonEncode(payload),
      ),
    );
    ensureSuccess(response, fallbackMessage: 'Gagal menambahkan budget.');
  }

  static Future<void> updateBudget(Budget budget) async {
    final Map<String, dynamic> payload = budget.toJson()..remove('id');
    if (AppConstants.useDemoMode) {
      await DemoStore.updateBudget(budget.id, payload);
      return;
    }
    final Map<String, String> headers = await _jsonHeaders();
    final http.Response response = await sendRequest(
      () => http.put(
        Uri.parse('${AppConstants.budgetsEndpoint}/${budget.id}'),
        headers: headers,
        body: jsonEncode(payload),
      ),
    );
    ensureSuccess(response, fallbackMessage: 'Gagal memperbarui budget.');
  }

  static Future<void> deleteBudget(int id) async {
    if (AppConstants.useDemoMode) {
      await DemoStore.deleteBudget(id);
      return;
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.delete(
        Uri.parse('${AppConstants.budgetsEndpoint}/$id'),
        headers: headers,
      ),
    );
    ensureSuccess(response, fallbackMessage: 'Gagal menghapus budget.');
  }

  static Future<Map<String, String>> _jsonHeaders() async {
    return <String, String>{
      ...await AuthService.getAuthHeaders(),
      'Content-Type': 'application/json',
    };
  }
}
