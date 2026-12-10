import 'package:dompet_kos/data/database/BantuanDatabase.dart';
import 'package:dompet_kos/data/model/Transaksi.dart';
import 'package:dompet_kos/data/repository/RepositoryKategoriSqlite.dart';
import 'package:dompet_kos/data/repository/RepositoryPeriodeBudgetSqlite.dart';
import 'package:dompet_kos/data/repository/RepositoryTransaksiSqlite.dart';
import 'package:dompet_kos/inti/utils/DataBeranda.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late BantuanDatabase db;

  setUp(() async {
    db = BantuanDatabase.instance;
    db.aturJalurKustom('uji_periode_aktif.db');
    await db.hapusDatabase();
  });

  tearDown(() async {
    await db.hapusDatabase();
    db.aturJalurKustom(null);
  });

  Future<void> isiKategori() async {
    final kategori = await db.kueri('kategori', orderBy: 'id ASC');
    if (kategori.isNotEmpty) return;
    for (var id = 1; id <= 4; id++) {
      await db.sisipkan('kategori', {
        'nama': 'K$id',
        'nama_ikon': 'category',
        'warna': 0xFF000000,
        'adalah_default': 1,
        'dibuat_pada': DateTime(2026, 1, 1).toIso8601String(),
      });
    }
  }

  test('periode yang baru dibuat terbaca sebagai periode aktif', () async {
    final repo = RepositoryPeriodeBudgetSqlite(db);
    final dibuat = await repo.buatPeriode(
      totalPemasukan: 2500000,
      batasKategori: const {},
    );

    final aktif = await repo.ambilPeriodeAktif();

    expect(aktif, isNotNull);
    expect(aktif!.id, dibuat.id);
    expect(aktif.totalPemasukan, 2500000);
  });

  test('setelah beberapa periode, hanya yang terbaru yang aktif', () async {
    final repo = RepositoryPeriodeBudgetSqlite(db);
    await repo.buatPeriode(totalPemasukan: 1000000, batasKategori: const {});
    final kedua = await repo.buatPeriode(
      totalPemasukan: 2500000,
      batasKategori: const {},
    );

    final aktif = await repo.ambilPeriodeAktif();

    expect(aktif!.id, kedua.id);
    expect(await db.kueri('periode_budget'), hasLength(2));
  });

  test('dibuat() di transaksi tidak membuat periode kosong yang menimpa',
      () async {
    await isiKategori();
    final repoPeriode = RepositoryPeriodeBudgetSqlite(db);
    final repoTransaksi = RepositoryTransaksiSqlite(db);
    final periode = await repoPeriode.buatPeriode(
      totalPemasukan: 2500000,
      batasKategori: const {},
    );

    await repoTransaksi.buat(
      idKategori: 1,
      jumlah: 300000,
      jenis: JenisTransaksi.pengeluaran,
      tanggal: DateTime.now(),
    );

    final semua = await db.kueri('periode_budget');
    final aktif = await repoPeriode.ambilPeriodeAktif();

    expect(semua, hasLength(1));
    expect(aktif!.id, periode.id);
    expect(aktif.totalPemasukan, 2500000);
  });

  test('dashboard memakai nominal periode terbaru, bukan Rp 0', () async {
    await isiKategori();
    final repoPeriode = RepositoryPeriodeBudgetSqlite(db);
    final repoTransaksi = RepositoryTransaksiSqlite(db);
    await repoPeriode.buatPeriode(
      totalPemasukan: 2500000,
      batasKategori: const {},
    );

    final periode = await repoPeriode.ambilPeriodeAktif();
    final dasar = await DataBeranda.muat(
      transaksi: repoTransaksi,
      kategori: RepositoryKategoriSqlite(db),
    );
    final data = dasar
        .denganRentang(periode!.tanggalMulai, periode.tanggalAkhir)
        .denganAnggaran(periode.totalPemasukan);

    expect(data.totalPemasukan(), 2500000);
    expect(data.totalPemasukan() - data.totalPengeluaran(), 2500000);
  });

  test('tanggal periode tersimpan ISO dan bisa di-parse ulang', () async {
    final repo = RepositoryPeriodeBudgetSqlite(db);
    await repo.buatPeriode(totalPemasukan: 2500000, batasKategori: const {});

    final baris = (await db.kueri('periode_budget')).single;

    expect(baris['tanggal_mulai'], contains('T'));
    expect(DateTime.parse(baris['tanggal_mulai'] as String).day, 1);
    expect(
        DateTime.parse(baris['tanggal_akhir'] as String).day, greaterThan(27));
  });
}
