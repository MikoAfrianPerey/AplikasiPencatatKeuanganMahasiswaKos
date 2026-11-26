import 'package:dompet_kos/data/model/BudgetKategori.dart';
import 'package:dompet_kos/data/model/PeriodeBudget.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PeriodeBudget - dariMap', () {
    test('mengurai map lengkap', () {
      final p = PeriodeBudget.dariMap({
        'id': 1,
        'bulan_periode': 11,
        'tahun_periode': 2026,
        'total_pemasukan': 3000000,
        'tanggal_mulai': '2026-11-01T00:00:00.000',
        'tanggal_akhir': '2026-11-30T00:00:00.000',
        'aktif_sekarang': 1,
        'dibuat_pada': '2026-11-01T00:00:00.000',
      });
      expect(p.id, 1);
      expect(p.bulanPeriode, 11);
      expect(p.tahunPeriode, 2026);
      expect(p.totalPemasukan, 3000000);
      expect(p.aktifSekarang, isTrue);
    });

    test('aktif_sekarang 0 menjadi false', () {
      final p = PeriodeBudget.dariMap({
        'id': 1,
        'bulan_periode': 11,
        'tahun_periode': 2026,
        'total_pemasukan': 1000,
        'tanggal_mulai': '2026-11-01T00:00:00.000',
        'tanggal_akhir': '2026-11-30T00:00:00.000',
        'aktif_sekarang': 0,
        'dibuat_pada': '2026-11-01T00:00:00.000',
      });
      expect(p.aktifSekarang, isFalse);
    });
  });

  group('PeriodeBudget - keMap', () {
    test('menghasilkan map bulat', () {
      final p = PeriodeBudget(
        id: 5,
        bulanPeriode: 12,
        tahunPeriode: 2026,
        totalPemasukan: 2000000,
        tanggalMulai: DateTime(2026, 12, 1),
        tanggalAkhir: DateTime(2026, 12, 31),
        dibuatPada: DateTime(2026, 12, 1),
      );
      final m = p.keMap();
      expect(m['id'], 5);
      expect(m['bulan_periode'], 12);
      expect(m['aktif_sekarang'], 1);
      expect(m['total_pemasukan'], 2000000);
    });

    test('aktif_sekarang false menjadi 0', () {
      final p = PeriodeBudget(
        id: 1,
        bulanPeriode: 1,
        tahunPeriode: 2026,
        totalPemasukan: 1000,
        tanggalMulai: DateTime(2026, 1, 1),
        tanggalAkhir: DateTime(2026, 1, 31),
        aktifSekarang: false,
        dibuatPada: DateTime(2026, 1, 1),
      );
      expect(p.keMap()['aktif_sekarang'], 0);
    });
  });

  group('BudgetKategori - dariMap', () {
    test('mengurai map lengkap', () {
      final b = BudgetKategori.dariMap({
        'id': 1,
        'id_periode_budget': 2,
        'id_kategori': 3,
        'jumlah_batas': 800000,
        'persen_batas_peringatan': 80.0,
        'peringatan_sudah_dikirim': 0,
        'dibuat_pada': '2026-11-01T00:00:00.000',
      });
      expect(b.id, 1);
      expect(b.idPeriodeBudget, 2);
      expect(b.idKategori, 3);
      expect(b.jumlahBatas, 800000);
      expect(b.persenBatasPeringatan, 80.0);
      expect(b.peringatanSudahDikirim, isFalse);
    });

    test('peringatan_sudah_dikirim 1 menjadi true', () {
      final b = BudgetKategori.dariMap({
        'id': 1,
        'id_periode_budget': 2,
        'id_kategori': 3,
        'jumlah_batas': 100,
        'persen_batas_peringatan': 80.0,
        'peringatan_sudah_dikirim': 1,
        'dibuat_pada': '2026-11-01T00:00:00.000',
      });
      expect(b.peringatanSudahDikirim, isTrue);
    });
  });

  group('BudgetKategori - keMap', () {
    test('menghasilkan map bulat', () {
      final b = BudgetKategori(
        id: 1,
        idPeriodeBudget: 2,
        idKategori: 3,
        jumlahBatas: 500000,
        dibuatPada: DateTime(2026, 11, 1),
      );
      final m = b.keMap();
      expect(m['jumlah_batas'], 500000);
      expect(m['persen_batas_peringatan'], 80);
      expect(m['peringatan_sudah_dikirim'], 0);
    });

    test('peringatan true menjadi 1', () {
      final b = BudgetKategori(
        id: 1,
        idPeriodeBudget: 2,
        idKategori: 3,
        jumlahBatas: 100,
        peringatanSudahDikirim: true,
        dibuatPada: DateTime(2026, 11, 1),
      );
      expect(b.keMap()['peringatan_sudah_dikirim'], 1);
    });
  });
}
