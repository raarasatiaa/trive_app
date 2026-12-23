import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/expense.dart';
import '../utils/constants.dart';
import 'api_helpers.dart';
import 'auth_service.dart';
import 'demo_store.dart';

/// Layanan CRUD untuk resource pengeluaran.
class ExpenseService {
  ExpenseService._();

  static Future<List<Expense>> getExpenses() async {
    if (AppConstants.useDemoMode) {
      return (await DemoStore.getExpenses()).map(Expense.fromJson).toList();
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.get(Uri.parse(AppConstants.expensesEndpoint), headers: headers),
    );
    ensureSuccess(response, fallbackMessage: 'Gagal memuat pengeluaran.');
    return readJsonList(
      response,
      fallbackMessage: 'Format data pengeluaran tidak valid.',
    ).map(Expense.fromJson).toList();
  }

  static Future<Expense> getExpense(int id) async {
    if (AppConstants.useDemoMode) {
      return Expense.fromJson(await DemoStore.getExpense(id));
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.get(
        Uri.parse('${AppConstants.expensesEndpoint}/$id'),
        headers: headers,
      ),
    );
    ensureSuccess(response, fallbackMessage: 'Gagal memuat detail pengeluaran.');
    return Expense.fromJson(
      readJsonObject(
        response,
        fallbackMessage: 'Format data pengeluaran tidak valid.',
      ),
    );
  }

  static Future<void> createExpense(Expense expense) async {
    final Map<String, dynamic> payload = expense.toJson()..remove('id');
    if (AppConstants.useDemoMode) {
      await DemoStore.createExpense(payload);
      return;
    }
    final Map<String, String> headers = await _jsonHeaders();
    final http.Response response = await sendRequest(
      () => http.post(
        Uri.parse(AppConstants.expensesEndpoint),
        headers: headers,
        body: jsonEncode(payload),
      ),
    );
    ensureSuccess(response, fallbackMessage: 'Gagal menambahkan pengeluaran.');
  }

  static Future<void> updateExpense(Expense expense) async {
    final Map<String, dynamic> payload = expense.toJson()..remove('id');
    if (AppConstants.useDemoMode) {
      await DemoStore.updateExpense(expense.id, payload);
      return;
    }
    final Map<String, String> headers = await _jsonHeaders();
    final http.Response response = await sendRequest(
      () => http.put(
        Uri.parse('${AppConstants.expensesEndpoint}/${expense.id}'),
        headers: headers,
        body: jsonEncode(payload),
      ),
    );
    ensureSuccess(response, fallbackMessage: 'Gagal memperbarui pengeluaran.');
  }

  static Future<void> deleteExpense(int id) async {
    if (AppConstants.useDemoMode) {
      await DemoStore.deleteExpense(id);
      return;
    }
    final Map<String, String> headers = await AuthService.getAuthHeaders();
    final http.Response response = await sendRequest(
      () => http.delete(
        Uri.parse('${AppConstants.expensesEndpoint}/$id'),
        headers: headers,
      ),
    );
    ensureSuccess(response, fallbackMessage: 'Gagal menghapus pengeluaran.');
  }

  static Future<Map<String, String>> _jsonHeaders() async {
    return <String, String>{
      ...await AuthService.getAuthHeaders(),
      'Content-Type': 'application/json',
    };
  }
}
