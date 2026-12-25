import 'package:flutter/material.dart';

Future<bool> safeAction(
    BuildContext context, Future<void> Function() action) async {
  try {
    await action();
    return true;
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Operasi penyimpanan gagal. Coba lagi.')));
    }
    return false;
  }
}
