import 'package:dompet_kos/inti/utils/BatasAmanHarian.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('membagi saldo rata ke sisa hari', () {
    expect(BatasAmanHarian.hitung(300000, 10), 30000);
  });

  test('memakai pembagian bulat ke bawah', () {
    expect(BatasAmanHarian.hitung(100000, 3), 33333);
  });

  test('null saat sisa hari nol', () {
    expect(BatasAmanHarian.hitung(50000, 0), isNull);
  });

  test('null saat saldo nol atau negatif', () {
    expect(BatasAmanHarian.hitung(0, 10), isNull);
    expect(BatasAmanHarian.hitung(-5000, 10), isNull);
  });

  test('null saat sisa hari negatif', () {
    expect(BatasAmanHarian.hitung(50000, -1), isNull);
  });

  test('null saat hasil pembulatan nol, bukan lencana Rp 0', () {
    expect(BatasAmanHarian.hitung(5, 10), isNull);
  });
}
