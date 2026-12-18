import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../utils/constants.dart';
import 'api_exception.dart';

/// Menjalankan request HTTP dan mengubah gangguan jaringan menjadi ApiException.
Future<http.Response> sendRequest(
  Future<http.Response> Function() request,
) async {
  try {
    return await request().timeout(AppConstants.requestTimeout);
  } on TimeoutException {
    throw const ApiException(
      'Waktu koneksi habis. Periksa jaringan Anda dan coba lagi.',
    );
  } on IOException {
    throw const ApiException(
      'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
    );
  } on http.ClientException {
    throw const ApiException(
      'Koneksi terputus. Periksa jaringan Anda dan coba lagi.',
    );
  }
}

/// Melempar ApiException jika status respons bukan 2xx.
void ensureSuccess(http.Response response, {required String fallbackMessage}) {
  if (response.statusCode >= 200 && response.statusCode < 300) {
    return;
  }
  throw ApiException(
    _readMessage(response.body) ?? fallbackMessage,
    statusCode: response.statusCode,
  );
}

/// Mengambil daftar JSON dari respons berbentuk array atau `{data: [...]}`.
List<Map<String, dynamic>> readJsonList(
  http.Response response, {
  required String fallbackMessage,
}) {
  final Object? decoded = _decodeBody(
    response.body,
    fallbackMessage: fallbackMessage,
  );

  Object? rawList;
  if (decoded is List) {
    rawList = decoded;
  } else if (decoded is Map<String, dynamic>) {
    final Object? data = decoded['data'];
    if (data is List) {
      rawList = data;
    } else if (data is Map<String, dynamic> && data['data'] is List) {
      rawList = data['data'];
    }
  }

  if (rawList is! List) {
    throw ApiException(fallbackMessage);
  }

  return rawList.map<Map<String, dynamic>>((Object? item) {
    if (item is Map) {
      return Map<String, dynamic>.from(item);
    }
    throw ApiException(fallbackMessage);
  }).toList();
}

/// Mengambil objek JSON dari respons berbentuk objek atau `{data: {...}}`.
Map<String, dynamic> readJsonObject(
  http.Response response, {
  required String fallbackMessage,
}) {
  final Object? decoded = _decodeBody(
    response.body,
    fallbackMessage: fallbackMessage,
  );

  if (decoded is Map<String, dynamic>) {
    final Object? data = decoded['data'];
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    if (!decoded.containsKey('data')) {
      return decoded;
    }
  }

  throw ApiException(fallbackMessage);
}

Object? _decodeBody(String body, {required String fallbackMessage}) {
  if (body.trim().isEmpty) {
    throw ApiException(fallbackMessage);
  }
  try {
    return jsonDecode(body);
  } on FormatException {
    throw ApiException(fallbackMessage);
  }
}

String? _readMessage(String body) {
  if (body.trim().isEmpty) {
    return null;
  }
  try {
    final Object? decoded = jsonDecode(body);
    if (decoded is! Map) {
      return null;
    }

    final Object? data = decoded['data'];
    final Object? rawMessage =
        decoded['message'] ??
        decoded['error'] ??
        (data is Map ? data['message'] : null);

    if (rawMessage is String && rawMessage.trim().isNotEmpty) {
      return rawMessage.trim();
    }
    if (rawMessage is List && rawMessage.isNotEmpty) {
      return rawMessage.first.toString();
    }

    final Object? errors = decoded['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final Object? firstError = errors.values.first;
      if (firstError is List && firstError.isNotEmpty) {
        return firstError.first.toString();
      }
      if (firstError is String && firstError.trim().isNotEmpty) {
        return firstError.trim();
      }
    }
  } on FormatException {
    return null;
  }
  return null;
}
