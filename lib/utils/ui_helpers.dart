import 'package:flutter/material.dart';

import '../services/api_exception.dart';
import 'constants.dart';

/// Mengubah angka menjadi format Rupiah, contoh: `Rp 150.000`.
String formatRupiah(num amount) {
  final String digits = amount.round().abs().toString();
  final StringBuffer buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[i]);
  }
  return '${amount < 0 ? '-' : ''}Rp $buffer';
}

/// Mengambil pesan dari [ApiException] atau memakai pesan cadangan.
String errorMessageFrom(Object error, String fallbackMessage) {
  if (error is ApiException) {
    return error.message;
  }
  return fallbackMessage;
}

/// Menampilkan SnackBar sukses atau gagal dengan tampilan yang seragam.
void showAppSnackBar(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: isError ? AppColors.error : AppColors.primaryDark,
        duration: const Duration(seconds: 4),
        content: Row(
          children: <Widget>[
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_outline_rounded,
              color: AppColors.surface,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: AppColors.surface),
              ),
            ),
          ],
        ),
      ),
    );
}
