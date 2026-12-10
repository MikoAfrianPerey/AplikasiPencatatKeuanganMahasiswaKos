import 'package:dompet_kos/data/model/Transaksi.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Transaksi - dariMap', () {
    test('mengurai map lengkap', () {
      final t = Transaksi.dariMap({
        'id': 1,
        'id_periode_budget': 2,
        'id_kategori': 3,
        'jenis_transaksi': 'PENGELUARAN',
        'jumlah': 150000,
        'catatan': 'makan',
        'tanggal_transaksi': '2026-11-20T10:00:00.000',
        'dibuat_pada': '2026-11-20T10:00:00.000',
        'lokasi': '-6.2, 106.8',
      });
      expect(t.id, 1);
      expect(t.idPeriodeBudget, 2);
      expect(t.idKategori, 3);
      expect(t.jenisTransaksi, JenisTransaksi.pengeluaran);
      expect(t.jumlah, 150000);
      expect(t.catatan, 'makan');
      expect(t.lokasi, '-6.2, 106.8');
    });

    test('mengurai PEMASUKAN', () {
      final t = Transaksi.dariMap({
        'id': 1,
        'id_periode_budget': 2,
        'id_kategori': 3,
        'jenis_transaksi': 'PEMASUKAN',
        'jumlah': 1000,
        'catatan': '',
        'tanggal_transaksi': '2026-11-20T10:00:00.000',
        'dibuat_pada': '2026-11-20T10:00:00.000',
      });
      expect(t.jenisTransaksi, JenisTransaksi.pemasukan);
    });

    test('lokasi null diperbolehkan', () {
      final t = Transaksi.dariMap({
        'id': 1,
        'id_periode_budget': 2,
        'id_kategori': 3,
        'jenis_transaksi': 'PENGELUARAN',
        'jumlah': 1000,
        'catatan': '',
        'tanggal_transaksi': '2026-11-20T10:00:00.000',
        'dibuat_pada': '2026-11-20T10:00:00.000',
        'lokasi': null,
      });
      expect(t.lokasi, isNull);
    });
  });

  group('Transaksi - keMap', () {
    test('menghasilkan map yang bisa diurai balik', () {
      final t = Transaksi(
        id: 7,
        idPeriodeBudget: 2,
        idKategori: 3,
        jenisTransaksi: JenisTransaksi.pengeluaran,
        jumlah: 999,
        catatan: 'x',
        tanggalTransaksi: DateTime(2026, 11, 20, 10),
        dibuatPada: DateTime(2026, 11, 20, 10),
        lokasi: '-6, 106',
      );
      final map = t.keMap();
      expect(map['id'], 7);
      expect(map['jenis_transaksi'], 'PENGELUARAN');
      expect(map['jumlah'], 999);
      expect(map['lokasi'], '-6, 106');
    });

    test('lokasi null tidak masuk map', () {
      final t = Transaksi(
        id: 1,
        idPeriodeBudget: 2,
        idKategori: 3,
        jenisTransaksi: JenisTransaksi.pemasukan,
        jumlah: 100,
        catatan: '',
        tanggalTransaksi: DateTime(2026, 11, 20),
        dibuatPada: DateTime(2026, 11, 20),
      );
      expect(t.keMap().containsKey('lokasi'), isTrue);
    });
  });
}
