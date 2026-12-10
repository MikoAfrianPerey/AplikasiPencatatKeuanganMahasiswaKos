import 'dart:io';

import 'package:dompet_kos/data/model/Kategori.dart';
import 'package:dompet_kos/data/model/Transaksi.dart';
import 'package:dompet_kos/data/repository/RepositoryKategori.dart';
import 'package:dompet_kos/data/repository/RepositoryPeriodeBudget.dart';
import 'package:dompet_kos/data/repository/RepositoryTransaksi.dart';
import 'package:dompet_kos/inti/utils/PesanGalat.dart';
import 'package:dompet_kos/layanan/LayananNotifikasi.dart';
import 'package:dompet_kos/presentasi/layar/dashboard/LayarDashboard.dart';
import 'package:dompet_kos/presentasi/layar/laporan/LayarLaporan.dart';
import 'package:dompet_kos/presentasi/layar/transaksi/LayarRiwayatTransaksi.dart';
import 'package:dompet_kos/provider/ProviderPengaturan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _galat = SocketException('Failed host lookup: 10.0.2.2');

class _KategoriGagal implements RepositoryKategori {
  @override
  Future<List<Kategori>> ambilSemua() async => throw _galat;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _TransaksiGagal implements RepositoryTransaksi {
  @override
  Future<List<Transaksi>> ambilSemua() async => throw _galat;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _bungkus(Widget layar) => MultiProvider(
      providers: [
        Provider<RepositoryKategori>.value(value: _KategoriGagal()),
        Provider<RepositoryTransaksi>.value(value: _TransaksiGagal()),
        Provider<RepositoryPeriodeBudget>.value(
          value: RepositoryPeriodeBudgetMock(jeda: Duration.zero),
        ),
      ],
      child: MaterialApp(home: layar),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('dashboard menampilkan pesan ramah saat server tak terjangkau',
      (tester) async {
    await tester.pumpWidget(_bungkus(const LayarDashboard()));
    await tester.pumpAndSettle();

    expect(find.textContaining('10.0.2.2'), findsNothing);
    expect(find.textContaining('Gagal menghubungi server'), findsOneWidget);
  });

  testWidgets('riwayat menampilkan pesan ramah saat server tak terjangkau',
      (tester) async {
    await tester.pumpWidget(_bungkus(const LayarRiwayatTransaksi()));
    await tester.pumpAndSettle();

    expect(find.textContaining('10.0.2.2'), findsNothing);
    expect(find.textContaining('Gagal menghubungi server'), findsOneWidget);
  });

  testWidgets('laporan menampilkan pesan ramah saat server tak terjangkau',
      (tester) async {
    await tester.pumpWidget(_bungkus(const LayarLaporan()));
    await tester.pumpAndSettle();

    expect(find.textContaining('10.0.2.2'), findsNothing);
    expect(find.textContaining('Gagal menghubungi server'), findsOneWidget);
  });
}
