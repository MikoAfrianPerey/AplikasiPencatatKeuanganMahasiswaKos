import 'package:dompet_kos/data/model/Kategori.dart';
import 'package:dompet_kos/data/model/Transaksi.dart';
import 'package:dompet_kos/inti/utils/DataBeranda.dart';
import 'package:flutter_test/flutter_test.dart';

Transaksi _t({
  required int id,
  required int idKategori,
  required int jumlah,
  required JenisTransaksi jenis,
}) =>
    Transaksi(
      id: id,
      idPeriodeBudget: 1,
      idKategori: idKategori,
      jenisTransaksi: jenis,
      jumlah: jumlah,
      catatan: '',
      tanggalTransaksi: DateTime(2026, 11, id),
      dibuatPada: DateTime(2026, 11, id),
    );

Kategori _k(int id, String nama) => Kategori(
      id: id,
      nama: nama,
      namaIkon: 'category',
      nilaiWarna: 0xFF000000,
      dibuatPada: DateTime(2026, 10, 1),
    );

void main() {
  group('DataBeranda - cariKategori', () {
    test('menemukan kategori yang cocok', () {
      final data = DataBeranda(
        transaksi: const [],
        kategori: [_k(1, 'Makan'), _k(2, 'Kos')],
      );
      expect(data.cariKategori(2)?.nama, 'Kos');
    });

    test('mengembalikan null untuk id tidak ada', () {
      final data = DataBeranda(
        transaksi: const [],
        kategori: [_k(1, 'Makan')],
      );
      expect(data.cariKategori(99), isNull);
    });

    test('mengembalikan null saat kategori kosong', () {
      final data = DataBeranda(transaksi: const [], kategori: const []);
      expect(data.cariKategori(1), isNull);
    });
  });

  group('DataBeranda - namaKategori', () {
    test('mengembalikan nama kategori', () {
      final data = DataBeranda(
        transaksi: const [],
        kategori: [_k(1, 'Makan')],
      );
      expect(data.namaKategori(1), 'Makan');
    });

    test('mengembalikan Lain-lain untuk id tidak ada', () {
      final data = DataBeranda(transaksi: const [], kategori: const []);
      expect(data.namaKategori(5), 'Lain-lain');
    });
  });

  group('DataBeranda - total', () {
    test('totalPemasukan menjumlahkan pemasukan', () {
      final data = DataBeranda(
        transaksi: [
          _t(
              id: 1,
              idKategori: 1,
              jumlah: 1000,
              jenis: JenisTransaksi.pemasukan),
          _t(
              id: 2,
              idKategori: 1,
              jumlah: 2000,
              jenis: JenisTransaksi.pemasukan),
          _t(
              id: 3,
              idKategori: 1,
              jumlah: 500,
              jenis: JenisTransaksi.pengeluaran),
        ],
        kategori: const [],
      );
      expect(data.totalPemasukan(), 3000);
    });

    test('totalPengeluaran menjumlahkan pengeluaran', () {
      final data = DataBeranda(
        transaksi: [
          _t(
              id: 1,
              idKategori: 1,
              jumlah: 1000,
              jenis: JenisTransaksi.pemasukan),
          _t(
              id: 2,
              idKategori: 1,
              jumlah: 500,
              jenis: JenisTransaksi.pengeluaran),
          _t(
              id: 3,
              idKategori: 1,
              jumlah: 700,
              jenis: JenisTransaksi.pengeluaran),
        ],
        kategori: const [],
      );
      expect(data.totalPengeluaran(), 1200);
    });

    test('total kosong saat tidak ada transaksi', () {
      final data = DataBeranda(transaksi: const [], kategori: const []);
      expect(data.totalPemasukan(), 0);
      expect(data.totalPengeluaran(), 0);
    });
  });

  group('DataBeranda - terbaru', () {
    test('mengambil N transaksi pertama', () {
      final data = DataBeranda(
        transaksi: [
          _t(
              id: 1,
              idKategori: 1,
              jumlah: 100,
              jenis: JenisTransaksi.pengeluaran),
          _t(
              id: 2,
              idKategori: 1,
              jumlah: 200,
              jenis: JenisTransaksi.pengeluaran),
          _t(
              id: 3,
              idKategori: 1,
              jumlah: 300,
              jenis: JenisTransaksi.pengeluaran),
        ],
        kategori: const [],
      );
      expect(data.terbaru(2).length, 2);
      expect(data.terbaru(2).first.id, 1);
    });

    test('mengambil semua bila N melebihi jumlah', () {
      final data = DataBeranda(
        transaksi: [
          _t(
              id: 1,
              idKategori: 1,
              jumlah: 100,
              jenis: JenisTransaksi.pengeluaran),
        ],
        kategori: const [],
      );
      expect(data.terbaru(5).length, 1);
    });

    test('mengambil kosong saat tidak ada transaksi', () {
      final data = DataBeranda(transaksi: const [], kategori: const []);
      expect(data.terbaru(5), isEmpty);
    });
  });

  group('rentang periode', () {
    Transaksi berTanggal(int id, DateTime tanggal, int jumlah) => Transaksi(
          id: id,
          idPeriodeBudget: 1,
          idKategori: 1,
          jenisTransaksi: JenisTransaksi.pengeluaran,
          jumlah: jumlah,
          tanggalTransaksi: tanggal,
          dibuatPada: tanggal,
        );
    final data = DataBeranda(
      transaksi: [
        berTanggal(1, DateTime(2026, 9, 30), 50000),
        berTanggal(2, DateTime(2026, 10, 5), 100000),
        berTanggal(3, DateTime(2026, 10, 20), 200000),
      ],
      kategori: const [],
    );

    test('total hanya menghitung transaksi dalam rentang', () {
      final tersaring = data.denganRentang(
        DateTime(2026, 10, 1),
        DateTime(2026, 10, 31),
      );
      expect(tersaring.totalPengeluaran(), 300000);
    });

    test('transaksi bulan sebelumnya tidak ikut', () {
      final tersaring = data.denganRentang(
        DateTime(2026, 10, 1),
        DateTime(2026, 10, 31),
      );
      expect(tersaring.transaksi.map((t) => t.id), [2, 3]);
    });

    test('kosong: tanpa periode aktif saldo jadi nol', () {
      expect(data.kosong().totalPengeluaran(), 0);
      expect(data.kosong().totalPemasukan(), 0);
    });

    test('nominal periode menjadi pemasukan, bukan hanya transaksi', () {
      final anggaran = data.denganAnggaran(2500000);
      expect(anggaran.totalPemasukan(), 2500000);
      expect(anggaran.totalPengeluaran(), 50000 + 100000 + 200000);
    });

    Transaksi pemasukanPada(int id, DateTime tanggal, int jumlah) => Transaksi(
          id: id,
          idPeriodeBudget: 1,
          idKategori: 1,
          jenisTransaksi: JenisTransaksi.pemasukan,
          jumlah: jumlah,
          tanggalTransaksi: tanggal,
          dibuatPada: tanggal,
        );

    test('pemasukan tambahan dalam periode menambah nominal', () {
      final dataDenganPemasukan = DataBeranda(
        transaksi: [
          ...data.transaksi,
          pemasukanPada(4, DateTime(2026, 10, 10), 500000),
        ],
        kategori: const [],
      );
      final anggaran = dataDenganPemasukan.denganAnggaran(2500000);
      expect(anggaran.totalPemasukan(), 3000000);
      expect(anggaran.totalPengeluaran(), 350000);
    });

    test('pemasukan di luar rentang periode tidak ikut menambah', () {
      final dataDenganPemasukan = DataBeranda(
        transaksi: [
          pemasukanPada(1, DateTime(2026, 9, 30), 500000),
        ],
        kategori: const [],
      );
      final tersaring = dataDenganPemasukan
          .denganRentang(DateTime(2026, 10, 1), DateTime(2026, 10, 31))
          .denganAnggaran(2500000);
      expect(tersaring.totalPemasukan(), 2500000);
    });

    test('anggaran tanpa periode tetap nol', () {
      final tanpaPeriode = data.denganAnggaran(null);
      expect(tanpaPeriode.totalPemasukan(), 0);
      expect(tanpaPeriode.totalPengeluaran(), 350000);
    });

    test('nominal nol tidak membocorkan total transaksi sebagai pemasukan', () {
      expect(data.denganAnggaran(0).totalPemasukan(), 0);
    });
  });
}
