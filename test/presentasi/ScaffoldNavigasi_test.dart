import 'package:dompet_kos/presentasi/layar/shell/LayarShell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _ruteUji = '/uji';

Widget _aplikasi() => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      routes: {
        _ruteUji: (_) => const ScaffoldNavigasi(child: Text('Layar Di-push')),
      },
      home: const ScaffoldNavigasi(child: Text('Layar Utama')),
    );

void main() {
  testWidgets('NavigationBar tampil pada layar utama', (tester) async {
    await tester.pumpWidget(_aplikasi());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);
  });

  testWidgets('NavigationBar disembunyikan pada layar yang di-push',
      (tester) async {
    await tester.pumpWidget(_aplikasi());
    await tester.pumpAndSettle();

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed(_ruteUji);
    await tester.pumpAndSettle();

    expect(find.text('Layar Di-push'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('NavigationBar kembali tampil setelah layar push ditutup',
      (tester) async {
    await tester.pumpWidget(_aplikasi());
    await tester.pumpAndSettle();

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed(_ruteUji);
    await tester.pumpAndSettle();
    navigator.pop();
    await tester.pumpAndSettle();

    expect(find.text('Layar Utama'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
