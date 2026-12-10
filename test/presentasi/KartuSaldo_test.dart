import 'package:dompet_kos/inti/tema/Tema.dart';
import 'package:dompet_kos/inti/utils/PemformatMataUang.dart';
import 'package:dompet_kos/presentasi/widget/KartuSaldo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _bungkus(Widget kartu) =>
    MaterialApp(theme: Tema.terang, home: Scaffold(body: kartu));

void main() {
  testWidgets('menampilkan lencana batas aman harian bila saldo dan hari > 0',
      (tester) async {
    await tester.pumpWidget(_bungkus(const KartuSaldo(
      sisaSaldo: 300000,
      totalPemasukan: 1000000,
      totalPengeluaran: 700000,
      sisaHari: 10,
    )));
    await tester.pumpAndSettle();

    expect(find.text('Batas aman harian'), findsOneWidget);
    expect(find.text(PemformatMataUang.format(30000)), findsOneWidget);
  });

  testWidgets('lencana tidak tampil saat sisa hari nol', (tester) async {
    await tester.pumpWidget(_bungkus(const KartuSaldo(
      sisaSaldo: 300000,
      totalPemasukan: 1000000,
      totalPengeluaran: 700000,
      sisaHari: 0,
    )));
    await tester.pumpAndSettle();

    expect(find.text('Batas aman harian'), findsNothing);
  });

  testWidgets('tanpa periode aktif menampilkan tombol Buat Periode Baru',
      (tester) async {
    var ditekan = false;
    await tester.pumpWidget(_bungkus(KartuSaldo(
      sisaSaldo: 0,
      totalPemasukan: 0,
      totalPengeluaran: 0,
      sisaHari: 5,
      saatBuatPeriode: () => ditekan = true,
    )));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Buat Periode Baru'));
    expect(ditekan, isTrue);
  });

  testWidgets('label periode lama tetap dipertahankan', (tester) async {
    await tester.pumpWidget(_bungkus(const KartuSaldo(
      sisaSaldo: 1000,
      totalPemasukan: 2000,
      totalPengeluaran: 1000,
      sisaHari: 3,
      labelPeriode: 'Oktober 2026',
    )));
    await tester.pumpAndSettle();

    expect(find.text('Sisa Saldo — Oktober 2026'), findsOneWidget);
    expect(find.text('Buat Periode Baru'), findsNothing);
  });
}
