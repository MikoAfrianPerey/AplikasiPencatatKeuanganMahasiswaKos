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

  group('cari', () {
    final berCatatan = [
      _c(1, 'Makan siang di kantin'),
      _c(2, 'Bensin motor'),
      _c(3, 'MAKAN malam'),
      _c(4, ''),
    ];

    test('kata kunci kosong mengembalikan semua', () {
      expect(FilterTransaksi.cari(berCatatan, ''), hasLength(4));
      expect(FilterTransaksi.cari(berCatatan, '   '), hasLength(4));
    });

    test('mencocokkan catatan tanpa peduli huruf besar', () {
      expect(
        FilterTransaksi.cari(berCatatan, 'makan').map((t) => t.id),
        [1, 3],
      );
    });

    test('spasi di ujung kata kunci diabaikan', () {
      expect(
          FilterTransaksi.cari(berCatatan, '  bensin  ').map((t) => t.id), [2]);
    });

    test('tidak ada yang cocok menghasilkan daftar kosong', () {
      expect(FilterTransaksi.cari(berCatatan, 'kopi'), isEmpty);
    });
  });
}

Transaksi _c(int id, String catatan) => Transaksi(
      id: id,
      idPeriodeBudget: 1,
      idKategori: 1,
      jenisTransaksi: JenisTransaksi.pengeluaran,
      jumlah: 1000,
      catatan: catatan,
      tanggalTransaksi: DateTime(2026, 10, 1),
      dibuatPada: DateTime(2026, 10, 1),
    );
