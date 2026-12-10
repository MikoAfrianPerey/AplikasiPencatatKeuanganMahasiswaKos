import 'package:dompet_kos/data/model/Transaksi.dart';
import 'package:dompet_kos/layanan/LayananLokasi.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const dasar = {
    'id': 1,
    'id_periode_budget': 1,
    'id_kategori': 2,
    'jenis_transaksi': 'PENGELUARAN',
    'jumlah': 25000,
    'catatan': 'Makan',
    'tanggal_transaksi': '2026-10-01T00:00:00.000',
    'dibuat_pada': '2026-10-01T01:00:00.000',
  };

  test('transaksi tanpa lokasi tetap valid', () {
    final transaksi = Transaksi.dariMap(dasar);
    expect(transaksi.lokasi, isNull);
  });

  test('lokasi tersimpan dan ikut keMap', () {
    final transaksi = Transaksi.dariMap({
      ...dasar,
      'lokasi': '-6.20000, 106.81667',
    });
    expect(transaksi.lokasi, '-6.20000, 106.81667');
    expect(transaksi.keMap()['lokasi'], '-6.20000, 106.81667');
  });

  test('lokasi bertipe salah ditolak', () {
    expect(
      () => Transaksi.dariMap({...dasar, 'lokasi': 12345}),
      throwsFormatException,
    );
  });

  group('formatKoordinat', () {
    test('dibulatkan ke 3 desimal', () {
      expect(
        LayananLokasi.formatKoordinat(-6.2087634, 106.8455990),
        '-6.209, 106.846',
      );
    });

    test('tidak memuat lebih dari 3 desimal', () {
      final hasil = LayananLokasi.formatKoordinat(-6.2087634, 106.8455990);
      expect(RegExp(r'\.\d{4,}').hasMatch(hasil), isFalse);
    });
  });
}
