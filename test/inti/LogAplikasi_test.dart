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
}
