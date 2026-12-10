import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class PenyimpanLaporan {
  const PenyimpanLaporan._();

  static Future<String> simpanCsv(
    String isi, {
    required String namaBerkas,
    Future<Directory> Function()? direktori,
  }) async {
    final folder = await (direktori ?? getApplicationDocumentsDirectory)();
    final berkas = File(path.join(folder.path, namaBerkas));
    await berkas.writeAsString(isi, flush: true);
    return berkas.path;
  }

  static String namaBerkasHarian(DateTime sekarang) {
    final bulan = sekarang.month.toString().padLeft(2, '0');
    final hari = sekarang.day.toString().padLeft(2, '0');
    return 'dompetkos_${sekarang.year}$bulan$hari.csv';
  }
}
