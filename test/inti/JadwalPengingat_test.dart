import 'package:dompet_kos/inti/utils/JadwalPengingat.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('jam yang belum lewat dipakai hari ini', () {
    final hasil =
        JadwalPengingat.berikutnya(DateTime(2026, 10, 1, 8, 0), 21, 0);
    expect(hasil, DateTime(2026, 10, 1, 21, 0));
  });

  test('jam yang sudah lewat digeser ke besok', () {
    final hasil =
        JadwalPengingat.berikutnya(DateTime(2026, 10, 1, 22, 0), 21, 0);
    expect(hasil, DateTime(2026, 10, 2, 21, 0));
  });

  test('tepat pada jam tetap dijadwalkan besok', () {
    final hasil =
        JadwalPengingat.berikutnya(DateTime(2026, 10, 1, 21, 0), 21, 0);
    expect(hasil, DateTime(2026, 10, 2, 21, 0));
  });

  test('menit ikut dipakai', () {
    final hasil =
        JadwalPengingat.berikutnya(DateTime(2026, 10, 1, 8, 0), 19, 30);
    expect(hasil, DateTime(2026, 10, 1, 19, 30));
  });

  test('geser melewati akhir bulan', () {
    final hasil =
        JadwalPengingat.berikutnya(DateTime(2026, 10, 31, 23, 0), 21, 0);
    expect(hasil, DateTime(2026, 11, 1, 21, 0));
  });
}
