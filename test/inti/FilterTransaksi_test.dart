import 'package:dompet_kos/data/model/Transaksi.dart';
import 'package:dompet_kos/inti/utils/FilterTransaksi.dart';
import 'package:flutter_test/flutter_test.dart';

Transaksi _t(int id, DateTime tanggal) => Transaksi(
      id: id,
      idPeriodeBudget: 1,
      idKategori: 1,
      jenisTransaksi: JenisTransaksi.pengeluaran,
      jumlah: 1000,
      tanggalTransaksi: tanggal,
      dibuatPada: tanggal,
    );

void main() {
  final data = [
    _t(1, DateTime(2026, 10, 1)),
    _t(2, DateTime(2026, 10, 15, 13, 45)),
    _t(3, DateTime(2026, 10, 31, 23, 59)),
    _t(4, DateTime(2026, 11, 1)),
  ];

  test('tanpa filter mengembalikan semua', () {
    expect(FilterTransaksi.rentang(data), hasLength(4));
  });

  test('rentang inklusif pada kedua ujung', () {
    final hasil = FilterTransaksi.rentang(
      data,
      mulai: DateTime(2026, 10, 1),
      akhir: DateTime(2026, 10, 31),
    );
    expect(hasil.map((t) => t.id), [1, 2, 3]);
  });

  test('akhir di hari yang sama tetap ikut walau ada jam', () {
    final hasil = FilterTransaksi.rentang(
      data,
      mulai: DateTime(2026, 10, 31),
      akhir: DateTime(2026, 10, 31),
    );
    expect(hasil.map((t) => t.id), [3]);
  });

  test('mulai saja', () {
    final hasil = FilterTransaksi.rentang(data, mulai: DateTime(2026, 10, 15));
    expect(hasil.map((t) => t.id), [2, 3, 4]);
  });

  test('akhir saja', () {
    final hasil = FilterTransaksi.rentang(data, akhir: DateTime(2026, 10, 1));
    expect(hasil.map((t) => t.id), [1]);
  });

  test('rentang kosong', () {
    expect(
      FilterTransaksi.rentang(
        data,
        mulai: DateTime(2027, 1, 1),
        akhir: DateTime(2027, 1, 31),
      ),
      isEmpty,
    );
  });
}
