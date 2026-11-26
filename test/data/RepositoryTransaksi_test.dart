import 'package:dompet_kos/data/model/Transaksi.dart';
import 'package:dompet_kos/data/repository/RepositoryTransaksi.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late RepositoryTransaksiMock repo;

  setUp(() {
    repo = RepositoryTransaksiMock(jeda: Duration.zero);
  });

  group('RepositoryTransaksiMock - buat', () {
    test('membuat transaksi dengan id berurutan', () async {
      final a = await repo.buat(
        idKategori: 1,
        jumlah: 10000,
        jenis: JenisTransaksi.pengeluaran,
        tanggal: DateTime(2026, 11, 20),
      );
      final b = await repo.buat(
        idKategori: 2,
        jumlah: 50000,
        jenis: JenisTransaksi.pemasukan,
        tanggal: DateTime(2026, 11, 20),
      );
      expect(a.id, 1);
      expect(b.id, 2);
    });

    test('transaksi terbaru di posisi pertama', () async {
      await repo.buat(
        idKategori: 1,
        jumlah: 1000,
        jenis: JenisTransaksi.pengeluaran,
        tanggal: DateTime(2026, 11, 20),
      );
      await repo.buat(
        idKategori: 2,
        jumlah: 2000,
        jenis: JenisTransaksi.pengeluaran,
        tanggal: DateTime(2026, 11, 20),
      );
      final semua = await repo.ambilSemua();
      expect(semua.first.jumlah, 2000);
    });

    test('menyimpan catatan dan lokasi', () async {
      final t = await repo.buat(
        idKategori: 1,
        jumlah: 1000,
        jenis: JenisTransaksi.pengeluaran,
        tanggal: DateTime(2026, 11, 20),
        catatan: 'makan siang',
        lokasi: '-6.2, 106.8',
      );
      expect(t.catatan, 'makan siang');
      expect(t.lokasi, '-6.2, 106.8');
    });
  });

  group('RepositoryTransaksiMock - ambilBerdasarkanId', () {
    test('mengembalikan transaksi yang cocok', () async {
      final dibuat = await repo.buat(
        idKategori: 1,
        jumlah: 1000,
        jenis: JenisTransaksi.pengeluaran,
        tanggal: DateTime(2026, 11, 20),
      );
      final hasil = await repo.ambilBerdasarkanId(dibuat.id);
      expect(hasil, isNotNull);
      expect(hasil!.id, dibuat.id);
    });

    test('mengembalikan null untuk id tidak ada', () async {
      final hasil = await repo.ambilBerdasarkanId(99);
      expect(hasil, isNull);
    });
  });

  group('RepositoryTransaksiMock - hapus', () {
    test('menghapus transaksi', () async {
      final t = await repo.buat(
        idKategori: 1,
        jumlah: 1000,
        jenis: JenisTransaksi.pengeluaran,
        tanggal: DateTime(2026, 11, 20),
      );
      await repo.hapus(t.id);
      expect(await repo.ambilSemua(), isEmpty);
    });

    test('hapus id tidak ada tidak error', () async {
      await repo.hapus(42);
      expect(await repo.ambilSemua(), isEmpty);
    });
  });

  group('RepositoryTransaksiMock - hapusSemua', () {
    test('menghapus seluruh transaksi', () async {
      await repo.buat(
        idKategori: 1,
        jumlah: 1000,
        jenis: JenisTransaksi.pengeluaran,
        tanggal: DateTime(2026, 11, 20),
      );
      await repo.buat(
        idKategori: 2,
        jumlah: 2000,
        jenis: JenisTransaksi.pengeluaran,
        tanggal: DateTime(2026, 11, 20),
      );
      await repo.hapusSemua();
      expect(await repo.ambilSemua(), isEmpty);
    });

    test('hapusSemua saat kosong aman', () async {
      await repo.hapusSemua();
      expect(await repo.ambilSemua(), isEmpty);
    });
  });

  group('RepositoryTransaksiMock - perbarui', () {
    test('memperbarui jumlah transaksi', () async {
      final t = await repo.buat(
        idKategori: 1,
        jumlah: 1000,
        jenis: JenisTransaksi.pengeluaran,
        tanggal: DateTime(2026, 11, 20),
      );
      await repo.perbarui(t.id, jumlah: 5000);
      final hasil = await repo.ambilBerdasarkanId(t.id);
      expect(hasil!.jumlah, 5000);
    });

    test('memperbarui kategori', () async {
      final t = await repo.buat(
        idKategori: 1,
        jumlah: 1000,
        jenis: JenisTransaksi.pengeluaran,
        tanggal: DateTime(2026, 11, 20),
      );
      await repo.perbarui(t.id, idKategori: 3);
      final hasil = await repo.ambilBerdasarkanId(t.id);
      expect(hasil!.idKategori, 3);
    });

    test('perbarui tanpa argumen tidak mengubah', () async {
      final t = await repo.buat(
        idKategori: 1,
        jumlah: 1000,
        jenis: JenisTransaksi.pengeluaran,
        tanggal: DateTime(2026, 11, 20),
      );
      await repo.perbarui(t.id);
      final hasil = await repo.ambilBerdasarkanId(t.id);
      expect(hasil!.jumlah, 1000);
      expect(hasil.idKategori, 1);
    });
  });
}
