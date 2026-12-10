import 'package:dompet_kos/inti/state/StatusData.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StatusData - konstruktor', () {
    test('initial: status initial, data null', () {
      final s = const StatusData<String>.initial();
      expect(s.status, Status.initial);
      expect(s.data, isNull);
      expect(s.pesan, isNull);
    });

    test('loading: status loading', () {
      final s = const StatusData<String>.loading();
      expect(s.status, Status.loading);
    });

    test('sukses: membawa data', () {
      final s = StatusData.sukses('hasil');
      expect(s.status, Status.sukses);
      expect(s.data, 'hasil');
    });

    test('kosong: status kosong', () {
      final s = const StatusData<String>.kosong();
      expect(s.status, Status.kosong);
    });

    test('error: membawa pesan', () {
      final s = StatusData.error('gagal');
      expect(s.status, Status.error);
      expect(s.pesan, 'gagal');
    });
  });

  group('StatusData - getter boolean', () {
    test('sedangLoading hanya true saat loading', () {
      expect(const StatusData.initial().sedangLoading, isFalse);
      expect(const StatusData.loading().sedangLoading, isTrue);
    });

    test('adalahSukses', () {
      expect(StatusData.sukses(1).adalahSukses, isTrue);
      expect(const StatusData.error('x').adalahSukses, isFalse);
    });

    test('adalahKosong', () {
      expect(const StatusData.kosong().adalahKosong, isTrue);
      expect(const StatusData.initial().adalahKosong, isFalse);
    });

    test('adalahError', () {
      expect(StatusData.error('x').adalahError, isTrue);
      expect(const StatusData.sukses(1).adalahError, isFalse);
    });
  });

  group('pesanException', () {
    test('menghapus prefix Exception', () {
      expect(
        pesanException(Exception('terjadi kesalahan')),
        'terjadi kesalahan',
      );
    });

    test('mengembalikan teks polos apa adanya', () {
      expect(pesanException('pesan polos'), 'pesan polos');
    });
  });
}
