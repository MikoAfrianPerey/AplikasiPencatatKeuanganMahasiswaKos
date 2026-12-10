import 'package:dompet_kos/data/model/Transaksi.dart';
import 'package:dompet_kos/data/repository/RepositoryKategori.dart';
import 'package:dompet_kos/data/repository/RepositoryTransaksi.dart';
import 'package:dompet_kos/inti/tema/Tema.dart';
import 'package:dompet_kos/presentasi/layar/transaksi/LayarRiwayatTransaksi.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  testWidgets('kotak cari menyaring transaksi berdasarkan catatan',
      (tester) async {
    final kategori = RepositoryKategoriMock(jeda: Duration.zero);
    final transaksi = RepositoryTransaksiMock(jeda: Duration.zero);
    await tester.runAsync(() async {
      await transaksi.buat(
        idKategori: 2,
        jumlah: 10000,
        jenis: JenisTransaksi.pengeluaran,
        tanggal: DateTime(2026, 10, 5),
        catatan: 'Makan siang',
      );
      await transaksi.buat(
        idKategori: 2,
        jumlah: 25000,
        jenis: JenisTransaksi.pengeluaran,
        tanggal: DateTime(2026, 10, 6),
        catatan: 'Bensin motor',
      );
    });

    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<RepositoryKategori>.value(value: kategori),
        Provider<RepositoryTransaksi>.value(value: transaksi),
      ],
      child: MaterialApp(
        theme: Tema.terang,
        home: const LayarRiwayatTransaksi(),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Makan siang'), findsOneWidget);
    expect(find.text('Bensin motor'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'bensin');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Makan siang'), findsNothing);
    expect(find.text('Bensin motor'), findsOneWidget);
  });
}
