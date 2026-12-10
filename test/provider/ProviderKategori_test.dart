import 'package:dompet_kos/data/model/Kategori.dart';
import 'package:dompet_kos/data/repository/RepositoryKategori.dart';
import 'package:dompet_kos/provider/ProviderKategori.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo implements RepositoryKategori {
  final List<Kategori> kategori = [];
  bool error = false;
  int hitungMuat = 0;

  @override
  Future<List<Kategori>> ambilSemua() async {
    hitungMuat++;
    if (error) throw Exception('gagal');
    return List.unmodifiable(kategori);
  }

  @override
  Future<void> buatDefault() async {}

  @override
  Future<Kategori> buat({
    required String nama,
    required String namaIkon,
    required int nilaiWarna,
  }) async {
    final k = Kategori(
      id: kategori.length + 1,
      nama: nama,
      namaIkon: namaIkon,
      nilaiWarna: nilaiWarna,
      dibuatPada: DateTime.now(),
    );
    kategori.add(k);
    return k;
  }

  @override
  Future<void> perbarui(Kategori kategori) async {}

  @override
  Future<void> hapus(int id) async {
    kategori.removeWhere((k) => k.id == id);
  }

  @override
  void aktifkanModeError() => error = true;

  @override
  void nonaktifkanModeError() => error = false;

  @override
  bool get modeErrorAktif => error;

  @override
  Future<void> reset() async => kategori.clear();
}

void main() {
  test('muat: mulai loading lalu sukses', () async {
    final repo = _Repo();
    final provider = ProviderKategori(repo);
    await provider.muat();
    expect(provider.status.adalahSukses, isTrue);
    expect(repo.hitungMuat, 1);
  });

  test('muat: error saat repository melempar', () async {
    final repo = _Repo()..error = true;
    final provider = ProviderKategori(repo);
    await provider.muat();
    expect(provider.status.adalahError, isTrue);
    expect(provider.status.pesan, 'gagal');
  });

  test('tambah: menambah lalu muat ulang', () async {
    final repo = _Repo();
    final provider = ProviderKategori(repo);
    await provider.tambah(
      nama: 'Internet',
      namaIkon: 'wifi',
      nilaiWarna: 0xFF00BCD4,
    );
    expect(provider.status.data?.length, 1);
    expect(provider.status.data?.first.nama, 'Internet');
  });

  test('hapus: menghapus kategori', () async {
    final repo = _Repo();
    final provider = ProviderKategori(repo);
    await provider.tambah(
      nama: 'A',
      namaIkon: 'wifi',
      nilaiWarna: 1,
    );
    final id = provider.status.data!.first.id;
    await provider.hapus(id);
    expect(provider.status.data, isEmpty);
  });

  test('muat berkali-kali tidak menumpuk error', () async {
    final repo = _Repo();
    final provider = ProviderKategori(repo);
    await provider.muat();
    await provider.muat();
    expect(repo.hitungMuat, 2);
    expect(provider.status.adalahSukses, isTrue);
  });
}
