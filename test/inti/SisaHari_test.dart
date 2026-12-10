import 'package:dompet_kos/inti/utils/SisaHari.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('hari terakhir bulan terhitung satu hari, bukan nol', () {
    expect(SisaHari.hitung(DateTime(2026, 10, 31, 9, 30)), 1);
  });

  test('hari pertama bulan menghitung seluruh bulan', () {
    expect(SisaHari.hitung(DateTime(2026, 10, 1, 0, 5)), 31);
  });

  test('tengah bulan menghitung hari ini dan sesudahnya', () {
    expect(SisaHari.hitung(DateTime(2026, 10, 15, 23, 0)), 17);
  });

  test('bulan Februari tahun kabisat', () {
    expect(SisaHari.hitung(DateTime(2028, 2, 1)), 29);
  });
}
