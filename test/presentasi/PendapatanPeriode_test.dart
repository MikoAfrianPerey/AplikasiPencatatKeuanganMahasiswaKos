import 'package:dompet_kos/data/model/Transaksi.dart';
import 'package:dompet_kos/data/repository/RepositoryKategori.dart';
import 'package:dompet_kos/data/repository/RepositoryPeriodeBudget.dart';
import 'package:dompet_kos/data/repository/RepositoryTransaksi.dart';
import 'package:dompet_kos/inti/tema/Tema.dart';
import 'package:dompet_kos/presentasi/layar/dashboard/LayarDashboard.dart';
import 'package:dompet_kos/presentasi/widget/KartuSaldo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

Widget _dashboard({
  required RepositoryPeriodeBudget periode,
  required RepositoryTransaksi transaksi,
  required RepositoryKategori kategori,
}) =>
    MultiProvider(
      providers: [
        Provider<RepositoryPeriodeBudget>.value(value: periode),
        Provider<RepositoryTransaksi>.value(value: transaksi),
        Provider<RepositoryKategori>.value(value: kategori),
      ],
      child: MaterialApp(theme: Tema.terang, home: const LayarDashboard()),
    );

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  testWidgets(
    'nominal periode yang disimpan tampil sebagai sisa saldo di dashboard',
    (tester) async {
      tester.view.physicalSize = const Size(411, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final kategori = RepositoryKategoriMock(jeda: Duration.zero);
      final transaksi = RepositoryTransaksiMock(jeda: Duration.zero);
      final periode = RepositoryPeriodeBudgetMock(jeda: Duration.zero);
      await tester.runAsync(() async {
        await periode.buatPeriode(
          totalPemasukan: 2500000,
          batasKategori: {1: 1000000},
        );
      });

      await tester.pumpWidget(_dashboard(
        periode: periode,
        transaksi: transaksi,
        kategori: kategori,
      ));
      await tester.pumpAndSettle();

      final saldo = tester.widget<KartuSaldo>(find.byType(KartuSaldo));
      expect(saldo.sisaSaldo, 2500000);
      expect(saldo.totalPemasukan, 2500000);
    },
  );

  testWidgets(
    'pengeluaran mengurangi nominal periode, bukan dihitung dari nol',
    (tester) async {
      tester.view.physicalSize = const Size(411, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final kategori = RepositoryKategoriMock(jeda: Duration.zero);
      final transaksi = RepositoryTransaksiMock(jeda: Duration.zero);
      final periode = RepositoryPeriodeBudgetMock(jeda: Duration.zero);
      await tester.runAsync(() async {
        await periode.buatPeriode(
          totalPemasukan: 2500000,
          batasKategori: {1: 1000000},
        );
        await transaksi.buat(
          idKategori: 1,
          jumlah: 300000,
          jenis: JenisTransaksi.pengeluaran,
          tanggal: DateTime.now(),
        );
      });

      await tester.pumpWidget(_dashboard(
        periode: periode,
        transaksi: transaksi,
        kategori: kategori,
      ));
      await tester.pumpAndSettle();

      final saldo = tester.widget<KartuSaldo>(find.byType(KartuSaldo));
      expect(saldo.sisaSaldo, 2200000);
      expect(saldo.totalPengeluaran, 300000);
    },
  );

  testWidgets(
    'pemasukan tambahan dalam periode menambah saldo',
    (tester) async {
      tester.view.physicalSize = const Size(411, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final kategori = RepositoryKategoriMock(jeda: Duration.zero);
      final transaksi = RepositoryTransaksiMock(jeda: Duration.zero);
      final periode = RepositoryPeriodeBudgetMock(jeda: Duration.zero);
      await tester.runAsync(() async {
        await periode.buatPeriode(
          totalPemasukan: 2500000,
          batasKategori: {1: 1000000},
        );
        await transaksi.buat(
          idKategori: 1,
          jumlah: 1000000,
          jenis: JenisTransaksi.pemasukan,
          tanggal: DateTime.now(),
        );
      });

      await tester.pumpWidget(_dashboard(
        periode: periode,
        transaksi: transaksi,
        kategori: kategori,
      ));
      await tester.pumpAndSettle();

      final saldo = tester.widget<KartuSaldo>(find.byType(KartuSaldo));
      expect(saldo.sisaSaldo, 3500000);
      expect(saldo.totalPemasukan, 3500000);
    },
  );

  testWidgets(
    'pemasukan tambahan menutup saldo minus',
    (tester) async {
      tester.view.physicalSize = const Size(411, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final kategori = RepositoryKategoriMock(jeda: Duration.zero);
      final transaksi = RepositoryTransaksiMock(jeda: Duration.zero);
      final periode = RepositoryPeriodeBudgetMock(jeda: Duration.zero);
      await tester.runAsync(() async {
        await periode.buatPeriode(
          totalPemasukan: 1000000,
          batasKategori: {1: 1000000},
        );
        await transaksi.buat(
          idKategori: 1,
          jumlah: 1500000,
          jenis: JenisTransaksi.pengeluaran,
          tanggal: DateTime.now(),
        );
        await transaksi.buat(
          idKategori: 1,
          jumlah: 800000,
          jenis: JenisTransaksi.pemasukan,
          tanggal: DateTime.now(),
        );
      });

      await tester.pumpWidget(_dashboard(
        periode: periode,
        transaksi: transaksi,
        kategori: kategori,
      ));
      await tester.pumpAndSettle();

      final saldo = tester.widget<KartuSaldo>(find.byType(KartuSaldo));
      expect(saldo.sisaSaldo, 300000);
    },
  );

  testWidgets(
    'tanpa periode aktif saldo tetap nol',
    (tester) async {
      tester.view.physicalSize = const Size(411, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_dashboard(
        periode: RepositoryPeriodeBudgetMock(jeda: Duration.zero),
        transaksi: RepositoryTransaksiMock(jeda: Duration.zero),
        kategori: RepositoryKategoriMock(jeda: Duration.zero),
      ));
      await tester.pumpAndSettle();

      final saldo = tester.widget<KartuSaldo>(find.byType(KartuSaldo));
      expect(saldo.sisaSaldo, 0);
      expect(saldo.saatBuatPeriode, isNotNull);
    },
  );
}
