import 'package:dompet_kos/data/repository/RepositoryKategori.dart';
import 'package:dompet_kos/data/repository/RepositoryPeriodeBudget.dart';
import 'package:dompet_kos/inti/routing/RuteAplikasi.dart';
import 'package:dompet_kos/presentasi/layar/onboarding/LayarOnboarding.dart';
import 'package:dompet_kos/provider/ProviderOnboarding.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

const labelPengaturan = 'Layar Pengaturan Asal';
const labelDashboard = 'Dashboard Pengganti';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  testWidgets(
    'onboarding yang dibuka dari layar lain kembali ke layar asal, bukan '
    'mengganti seluruh stack',
    (tester) async {
      tester.view.physicalSize = const Size(411, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final kategori = RepositoryKategoriMock(jeda: Duration.zero);
      kategori.isiKategoriDefault();
      final periode = RepositoryPeriodeBudgetMock(jeda: Duration.zero);

      await tester.pumpWidget(MultiProvider(
        providers: [
          Provider<RepositoryKategori>.value(value: kategori),
          Provider<RepositoryPeriodeBudget>.value(value: periode),
          ChangeNotifierProvider<ProviderOnboarding>(
            create: (_) => ProviderOnboarding(kategori, periode),
          ),
        ],
        child: MaterialApp(
          routes: {
            RuteAplikasi.onboarding: (_) => const LayarOnboarding(),
            RuteAplikasi.dashboard: (_) =>
                const Scaffold(body: Text(labelDashboard)),
          },
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, RuteAplikasi.onboarding),
                  child: const Text(labelPengaturan),
                ),
              ),
            ),
          ),
        ),
      ));

      await tester.tap(find.text(labelPengaturan));
      await tester.pumpAndSettle();
      expect(find.text('Total Pemasukan Bulanan'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, '1000000');
      await tester.tap(find.text('Mulai Kelola Uang'));
      await tester.pumpAndSettle();

      expect(find.text(labelPengaturan), findsOneWidget);
      expect(find.text(labelDashboard), findsNothing);
    },
  );
}
