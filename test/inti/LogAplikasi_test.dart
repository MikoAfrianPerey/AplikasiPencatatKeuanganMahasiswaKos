import 'package:dompet_kos/inti/utils/LogAplikasi.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LogAplikasi - level', () {
    test('debug tidak melempar', () {
      expect(() => LogAplikasi.debug('pesan debug'), returnsNormally);
    });

    test('info tidak melempar', () {
      expect(() => LogAplikasi.info('pesan info'), returnsNormally);
    });

    test('peringatan tidak melempar', () {
      expect(() => LogAplikasi.peringatan('pesan peringatan'), returnsNormally);
    });

    test('error tanpa detail tidak melempar', () {
      expect(() => LogAplikasi.error('pesan error'), returnsNormally);
    });

    test('error dengan exception tidak melempar', () {
      expect(
        () => LogAplikasi.error('gagal', error: Exception('x')),
        returnsNormally,
      );
    });

    test('error dengan stack trace tidak melempar', () {
      expect(
        () => LogAplikasi.error('gagal', stack: StackTrace.current),
        returnsNormally,
      );
    });
  });

  group('gerbang rilis', () {
    test('debug dan info ditahan pada rilis', () {
      expect(LogAplikasi.bolehTulis(LevelLog.debug, rilis: true), isFalse);
      expect(LogAplikasi.bolehTulis(LevelLog.info, rilis: true), isFalse);
    });

    test('peringatan dan error tetap ditulis pada rilis', () {
      expect(LogAplikasi.bolehTulis(LevelLog.peringatan, rilis: true), isTrue);
      expect(LogAplikasi.bolehTulis(LevelLog.error, rilis: true), isTrue);
    });

    test('semua level ditulis saat debug', () {
      for (final level in LevelLog.values) {
        expect(LogAplikasi.bolehTulis(level, rilis: false), isTrue);
      }
    });

    test('ringkasan permintaan membuang query string', () {
      final hasil = LogAplikasi.ringkasPermintaan(
        'DELETE',
        Uri.parse('http://10.0.2.2:8080/transaksi?id=42'),
      );
      expect(hasil, 'API DELETE /transaksi');
      expect(hasil, isNot(contains('id=42')));
    });
  });
}
