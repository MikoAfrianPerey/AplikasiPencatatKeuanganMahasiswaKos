import 'package:flutter/material.dart';

class DialogPenjelasanIzin {
  const DialogPenjelasanIzin._();

  static Future<bool> tampilkan(
    BuildContext context, {
    required String judul,
    required String pesan,
  }) async {
    final hasil = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(judul),
        content: Text(pesan),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Nanti'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Lanjutkan'),
          ),
        ],
      ),
    );
    return hasil == true;
  }
}
