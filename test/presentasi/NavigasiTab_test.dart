import 'package:dompet_kos/inti/routing/RuteAplikasi.dart';
import 'package:dompet_kos/presentasi/layar/shell/LayarShell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _aplikasi() => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      initialRoute: RuteAplikasi.dashboard,
      routes: {
        RuteAplikasi.dashboard: (_) =>
            const ScaffoldNavigasi(child: Text('ISI BERANDA')),
        RuteAplikasi.riwayatTransaksi: (_) =>
            const ScaffoldNavigasi(child: Text('ISI RIWAYAT')),
        RuteAplikasi.laporan: (_) =>
            const ScaffoldNavigasi(child: Text('ISI LAPORAN')),
        RuteAplikasi.pengaturan: (_) =>
            const ScaffoldNavigasi(child: Text('ISI PENGATURAN')),
      },
    );

NavigationBar _bar(WidgetTester tester) =>
    tester.widget<NavigationBar>(find.byType(NavigationBar));

void main() {
  testWidgets('tab yang sedang terbuka ditandai sesuai rutenya',
      (tester) async {
    await tester.pumpWidget(_aplikasi());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();

    expect(find.text('ISI RIWAYAT'), findsOneWidget);
    expect(_bar(tester).selectedIndex, 1);
  });

  testWidgets('menekan Beranda dari tab lain kembali ke Beranda',
      (tester) async {
    await tester.pumpWidget(_aplikasi());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();
    expect(_bar(tester).selectedIndex, 1);

    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();

    expect(find.text('ISI BERANDA'), findsOneWidget);
    expect(_bar(tester).selectedIndex, 0);
  });

  testWidgets('setiap tab menandai dirinya bila dibuka langsung',
      (tester) async {
    await tester.pumpWidget(_aplikasi());
    await tester.pumpAndSettle();

    for (final (indeks, label) in [
      (1, 'Riwayat'),
      (2, 'Laporan'),
      (3, 'Pengaturan'),
      (0, 'Beranda'),
    ]) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(_bar(tester).selectedIndex, indeks, reason: 'tab $label');
    }
  });
}
