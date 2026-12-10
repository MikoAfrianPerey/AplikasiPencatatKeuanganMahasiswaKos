import 'package:dompet_kos/inti/utils/PemetaIkon.dart';
import 'package:dompet_kos/inti/utils/PemformatMataUang.dart';
import 'package:dompet_kos/inti/utils/PemformatTanggal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  group('PemformatMataUang - format', () {
    test('memformat 0', () {
      expect(PemformatMataUang.format(0), contains('0'));
    });

    test('memformat ribuan dengan titik', () {
      expect(PemformatMataUang.format(1500000), 'Rp 1.500.000');
    });

    test('memformat jutaan besar', () {
      expect(PemformatMataUang.format(9070000), 'Rp 9.070.000');
    });

    test('memformat tanpa desimal', () {
      final hasil = PemformatMataUang.format(1000);
      expect(hasil.contains(','), isFalse);
    });

    test('memformat angka kecil', () {
      expect(PemformatMataUang.format(5), 'Rp 5');
    });
  });

  group('PemformatTanggal - formatPendek', () {
    test('format d MMM yyyy', () {
      expect(
          PemformatTanggal.formatPendek(DateTime(2026, 11, 20)), '20 Nov 2026');
    });

    test('format awal bulan', () {
      expect(PemformatTanggal.formatPendek(DateTime(2026, 1, 1)), '1 Jan 2026');
    });
  });

  group('PemformatTanggal - formatPanjang', () {
    test('memuat nama hari dan bulan panjang', () {
      final hasil = PemformatTanggal.formatPanjang(DateTime(2026, 11, 20));
      expect(hasil, contains('November'));
      expect(hasil, contains('2026'));
    });
  });

  group('PemformatTanggal - namaBulan', () {
    test('namaBulan memakai locale Indonesia', () {
      expect(PemformatTanggal.namaBulan(10, 2026), 'Oktober 2026');
    });
  });

  group('PemetaIkon - dariNama', () {
    test('mengembalikan ikon dikenal', () {
      expect(PemetaIkon.dariNama('restaurant'), Icons.restaurant);
      expect(PemetaIkon.dariNama('home'), Icons.home);
      expect(PemetaIkon.dariNama('directions_bus'), Icons.directions_bus);
    });

    test('fallback ke category untuk nama tidak dikenal', () {
      expect(PemetaIkon.dariNama('tidak_ada'), Icons.category);
    });

    test('fallback untuk string kosong', () {
      expect(PemetaIkon.dariNama(''), Icons.category);
    });
  });
}
