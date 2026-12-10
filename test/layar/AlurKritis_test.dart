import 'dart:io';

import 'package:dompet_kos/data/model/Kategori.dart';
import 'package:dompet_kos/data/model/Transaksi.dart';
import 'package:dompet_kos/data/repository/RepositoryKategori.dart';
import 'package:dompet_kos/data/repository/RepositoryTransaksi.dart';
import 'package:dompet_kos/presentasi/layar/laporan/LayarLaporan.dart';
import 'package:dompet_kos/presentasi/layar/transaksi/LayarTambahTransaksi.dart';
import 'package:dompet_kos/provider/ProviderTransaksi.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

class _KategoriKosong extends RepositoryKategoriMock {
  _KategoriKosong() : super(jeda: Duration.zero);

  @override
  Future<List<Kategori>> ambilSemua() async => const [];
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  testWidgets(
    'edit transaksi saat kategori kosong menampilkan state kosong, tidak crash',
    (tester) async {
      tester.view.physicalSize = const Size(411, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final kategori = _KategoriKosong();
      final transaksi = RepositoryTransaksiMock(jeda: Duration.zero);
      final dimuat = Transaksi(
        id: 1,
        idPeriodeBudget: 1,
        idKategori: 2,
        jenisTransaksi: JenisTransaksi.pengeluaran,
        jumlah: 25000,
        catatan: 'Makan siang',
        tanggalTransaksi: DateTime(2026, 10, 5),
        dibuatPada: DateTime(2026, 10, 5),
      );

      await tester.pumpWidget(MultiProvider(
        providers: [
          Provider<RepositoryKategori>.value(value: kategori),
          Provider<RepositoryTransaksi>.value(value: transaksi),
          ChangeNotifierProvider<ProviderTransaksi>(
            create: (_) => ProviderTransaksi(kategori, transaksi),
          ),
        ],
        child: MaterialApp(
          home: LayarTambahTransaksi(transaksiDiedit: dimuat),
        ),
      ));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Belum Ada Kategori'), findsOneWidget);
      expect(find.text('Simpan Perubahan'), findsNothing);
    },
  );

  testWidgets(
    'laporan tanpa transaksi: tombol ekspor memberi info, tidak menulis berkas',
    (tester) async {
      final kategori = _KategoriKosong();
      final transaksi = RepositoryTransaksiMock(jeda: Duration.zero);

      await tester.pumpWidget(MultiProvider(
        providers: [
          Provider<RepositoryKategori>.value(value: kategori),
          Provider<RepositoryTransaksi>.value(value: transaksi),
        ],
        child: const MaterialApp(home: LayarLaporan()),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Belum Ada Data Laporan'), findsWidgets);

      await tester.tap(find.byIcon(Icons.download));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Belum ada transaksi untuk diekspor.'), findsOneWidget);
      expect(
          Directory.current
              .listSync()
              .whereType<File>()
              .where((f) => f.path.endsWith('.csv')),
          isEmpty);
    },
  );
}
