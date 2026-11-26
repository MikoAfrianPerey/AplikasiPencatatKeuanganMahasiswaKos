import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dompet_kos/presentasi/widget/KeypadAngka.dart';
import 'package:dompet_kos/presentasi/widget/KartuPeringatan.dart';

void main() {
  testWidgets('KeypadAngka menampilkan 12 tombol', (tester) async {
    final ketik = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: KeypadAngka(
            saatKetik: ketik.add,
            saatHapus: () {},
          ),
        ),
      ),
    );
    expect(find.byType(FilledButton), findsNWidgets(12));
  });

  testWidgets('KeypadAngka menekan angka memicu callback', (tester) async {
    final ketik = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: KeypadAngka(
            saatKetik: ketik.add,
            saatHapus: () {},
          ),
        ),
      ),
    );
    await tester.tap(find.text('7'));
    expect(ketik, contains('7'));
  });

  testWidgets('KeypadAngka menekan hapus memicu saatHapus', (tester) async {
    var dihapus = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: KeypadAngka(
            saatKetik: (_) {},
            saatHapus: () => dihapus = true,
          ),
        ),
      ),
    );
    await tester.tap(find.text('⌫'));
    expect(dihapus, isTrue);
  });

  testWidgets('KeypadAngka nonaktif menonaktifkan tombol', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: KeypadAngka(
            nonaktif: true,
            saatKetik: (_) {},
            saatHapus: () {},
          ),
        ),
      ),
    );
    final tombol = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, '7'),
    );
    expect(tombol.onPressed, isNull);
  });

  testWidgets('KartuPeringatan menampilkan pesan', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: KartuPeringatan(pesan: 'Terjadi kesalahan'),
        ),
      ),
    );
    expect(find.text('Terjadi kesalahan'), findsOneWidget);
  });

  testWidgets('KartuPeringatan menampilkan ikon error', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: KartuPeringatan(pesan: 'x'),
        ),
      ),
    );
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
  });
}
