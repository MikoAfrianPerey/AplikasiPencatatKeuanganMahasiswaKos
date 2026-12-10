import 'package:dompet_kos/data/repository/RepositoryKategori.dart';
import 'package:dompet_kos/data/repository/RepositoryPeriodeBudget.dart';
import 'package:dompet_kos/data/repository/RepositoryTransaksi.dart';
import 'package:dompet_kos/inti/routing/RuteAplikasi.dart';
import 'package:dompet_kos/inti/tema/Tema.dart';
import 'package:dompet_kos/presentasi/layar/dashboard/LayarDashboard.dart';
import 'package:dompet_kos/presentasi/layar/onboarding/LayarOnboarding.dart';
import 'package:dompet_kos/presentasi/widget/KartuSaldo.dart';
import 'package:dompet_kos/provider/ProviderOnboarding.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  testWidgets(
    'Simpan periode dari tombol Buat Periode Baru langsung memperbarui '
    'Sisa Saldo tanpa perlu restart',
    (tester) async {
      tester.view.physicalSize = const Size(411, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final kategori = RepositoryKategoriMock(jeda: Duration.zero);
      kategori.isiKategoriDefault();
      final transaksi = RepositoryTransaksiMock(jeda: Duration.zero);
      final periode = RepositoryPeriodeBudgetMock(jeda: Duration.zero);

      await tester.pumpWidget(MultiProvider(
        providers: [
          Provider<RepositoryKategori>.value(value: kategori),
          Provider<RepositoryTransaksi>.value(value: transaksi),
          Provider<RepositoryPeriodeBudget>.value(value: periode),
          ChangeNotifierProvider<ProviderOnboarding>(
            create: (_) => ProviderOnboarding(kategori, periode),
          ),
        ],
        child: MaterialApp(
          theme: Tema.terang,
          initialRoute: RuteAplikasi.dashboard,
          routes: {
            RuteAplikasi.dashboard: (_) => const LayarDashboard(),
            RuteAplikasi.onboarding: (_) => const LayarOnboarding(),
          },
        ),
      ));
      await tester.pumpAndSettle();

      var saldo = tester.widget<KartuSaldo>(find.byType(KartuSaldo));
      expect(saldo.sisaSaldo, 0);
      expect(saldo.saatBuatPeriode, isNotNull);

      await tester.tap(find.text('Buat Periode Baru'));
      await tester.pumpAndSettle();
      expect(find.text('Total Pemasukan Bulanan'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, '2500000');
      await tester.tap(find.text('Mulai Kelola Uang'));
      await tester.pumpAndSettle();

      saldo = tester.widget<KartuSaldo>(find.byType(KartuSaldo));
      expect(saldo.sisaSaldo, 2500000);
      expect(saldo.totalPemasukan, 2500000);
      expect(saldo.saatBuatPeriode, isNull);
    },
  );
}
