import 'dart:io';

import 'package:dompet_kos/inti/utils/PenyimpanLaporan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('simpanCsv menulis isi ke nama berkas di folder yang diberikan',
      () async {
    final folder = await Directory.systemTemp.createTemp('dompetkos_uji');
    addTearDown(() => folder.delete(recursive: true));

    final hasil = await PenyimpanLaporan.simpanCsv(
      'Tanggal,Jenis\n',
      namaBerkas: PenyimpanLaporan.namaBerkasHarian(DateTime(2026, 10, 5)),
      direktori: () async => folder,
    );

    expect(hasil, endsWith('dompetkos_20261005.csv'));
    expect(File(hasil).readAsStringSync(), 'Tanggal,Jenis\n');
  });

  test('namaBerkasHarian memakai nol depan untuk bulan dan hari', () {
    expect(
      PenyimpanLaporan.namaBerkasHarian(DateTime(2026, 1, 2)),
      'dompetkos_20260102.csv',
    );
  });

  test('pilihFolder memakai folder eksternal bila tersedia', () async {
    final eksternal = await Directory.systemTemp.createTemp('dompetkos_eks');
    final cadangan = await Directory.systemTemp.createTemp('dompetkos_cad');
    addTearDown(() => eksternal.delete(recursive: true));
    addTearDown(() => cadangan.delete(recursive: true));

    final hasil = await PenyimpanLaporan.pilihFolder(
      eksternal: () async => eksternal,
      cadangan: () async => cadangan,
    );
    expect(hasil.path, eksternal.path);
  });

  test('pilihFolder mundur ke folder cadangan bila eksternal null', () async {
    final cadangan = await Directory.systemTemp.createTemp('dompetkos_cad');
    addTearDown(() => cadangan.delete(recursive: true));

    final hasil = await PenyimpanLaporan.pilihFolder(
      eksternal: () async => null,
      cadangan: () async => cadangan,
    );
    expect(hasil.path, cadangan.path);
  });
}
