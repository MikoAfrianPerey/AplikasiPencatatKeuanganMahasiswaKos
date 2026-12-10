import 'package:dompet_kos/data/model/Kategori.dart';
import 'package:dompet_kos/data/model/Transaksi.dart';
import 'package:dompet_kos/data/repository/RepositoryKategori.dart';
import 'package:dompet_kos/data/repository/RepositoryTransaksi.dart';
import 'package:dompet_kos/provider/ProviderTransaksi.dart';
import 'package:flutter_test/flutter_test.dart';

class _RepoKategori implements RepositoryKategori {
  final List<Kategori> kategori = [
    Kategori(
      id: 1,
      nama: 'Makan',
      namaIkon: 'restaurant',
      nilaiWarna: 0xFFFF9800,
      dibuatPada: DateTime(2026, 10, 1),
    ),
  ];

  @override
  Future<List<Kategori>> ambilSemua() async => kategori;

  @override
  Future<void> buatDefault() async {}

  @override
  Future<Kategori> buat({
    required String nama,
    required String namaIkon,
    required int nilaiWarna,
  }) async =>
      throw UnimplementedError();

  @override
  Future<void> perbarui(Kategori kategori) async {}

  @override
  Future<void> hapus(int id) async {}

  @override
  void aktifkanModeError() {}

  @override
  void nonaktifkanModeError() {}

  @override
  bool get modeErrorAktif => false;

  @override
  Future<void> reset() async {}
}

class _RepoTransaksi implements RepositoryTransaksi {
  final List<Transaksi> transaksi = [];

  @override
  Future<List<Transaksi>> ambilSemua() async => List.unmodifiable(transaksi);

  @override
  Future<Transaksi?> ambilBerdasarkanId(int id) async {
    for (final t in transaksi) {
      if (t.id == id) return t;
    }
    return null;
  }

  @override
  Future<Transaksi> buat({
    required int idKategori,
    required int jumlah,
    required JenisTransaksi jenis,
    required DateTime tanggal,
    String catatan = '',
    String? lokasi,
  }) async {
    final t = Transaksi(
      id: transaksi.length + 1,
      idPeriodeBudget: 1,
      idKategori: idKategori,
      jenisTransaksi: jenis,
      jumlah: jumlah,
      catatan: catatan,
      tanggalTransaksi: tanggal,
      dibuatPada: DateTime.now(),
      lokasi: lokasi,
    );
    transaksi.add(t);
    return t;
  }

  @override
  Future<void> hapus(int id) async {
    transaksi.removeWhere((t) => t.id == id);
  }

  @override
  Future<void> hapusSemua() async {
    transaksi.clear();
  }

  @override
  Future<void> perbarui(
    int id, {
    int? idKategori,
    int? jumlah,
    JenisTransaksi? jenis,
    DateTime? tanggal,
    String? catatan,
    String? lokasi,
  }) async {}
}

void main() {
  test('keypad: mengetik 000 saat kosong tetap 0', () {
    final p = ProviderTransaksi(_RepoKategori(), _RepoTransaksi());
    p.ketik('000');
    expect(p.jumlah, '0');
  });

  test('keypad: mengetik 1 lalu 000 menghasilkan 1000', () {
    final p = ProviderTransaksi(_RepoKategori(), _RepoTransaksi());
    p.ketik('1');
    p.ketik('000');
    expect(p.jumlah, '1000');
  });

  test('keypad: membatasi panjang maksimal 12 digit', () {
    final p = ProviderTransaksi(_RepoKategori(), _RepoTransaksi());
    for (var i = 0; i < 12; i++) {
      p.ketik('9');
    }
    p.ketik('9');
    expect(p.jumlah.length, 12);
  });

  test('keypad: mengetik 000 setelah 0 tidak mengubah', () {
    final p = ProviderTransaksi(_RepoKategori(), _RepoTransaksi());
    p.ketik('0');
    p.ketik('000');
    expect(p.jumlah, '0');
  });

  test('hapus: mengurangi satu digit', () {
    final p = ProviderTransaksi(_RepoKategori(), _RepoTransaksi());
    p.ketik('5');
    p.ketik('5');
    p.hapus();
    expect(p.jumlah, '5');
  });

  test('hapus: digit terakhir menjadi 0', () {
    final p = ProviderTransaksi(_RepoKategori(), _RepoTransaksi());
    p.ketik('7');
    p.hapus();
    expect(p.jumlah, '0');
  });

  test('validasi jumlah menolak 0', () {
    final p = ProviderTransaksi(_RepoKategori(), _RepoTransaksi());
    expect(p.validasiJumlah(), isNotNull);
  });

  test('validasi jumlah menerima angka positif', () {
    final p = ProviderTransaksi(_RepoKategori(), _RepoTransaksi());
    p.ketik('5');
    p.ketik('0');
    expect(p.validasiJumlah(), isNull);
  });

  group('hitungAmbang', () {
    test('80% dari 1000 adalah 800', () {
      expect(ProviderTransaksi.hitungAmbang(1000, 80), 800);
    });

    test('60% dari 1000 adalah 600', () {
      expect(ProviderTransaksi.hitungAmbang(1000, 60), 600);
    });

    test('100% dari 1000 adalah 1000', () {
      expect(ProviderTransaksi.hitungAmbang(1000, 100), 1000);
    });

    test('dibulatkan ke bawah', () {
      expect(ProviderTransaksi.hitungAmbang(100, 33), 33);
    });

    test('batas nol menghasilkan nol', () {
      expect(ProviderTransaksi.hitungAmbang(0, 80), 0);
    });
  });
}
