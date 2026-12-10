import '../model/Kategori.dart';

abstract class RepositoryKategori {
  Future<List<Kategori>> ambilSemua();

  Future<void> buatDefault();

  Future<Kategori> buat({
    required String nama,
    required String namaIkon,
    required int nilaiWarna,
  });

  Future<void> perbarui(Kategori kategori);

  Future<void> hapus(int id);

  void aktifkanModeError();

  void nonaktifkanModeError();

  bool get modeErrorAktif;

  Future<void> reset();
}

class RepositoryKategoriMock implements RepositoryKategori {
  final List<Kategori> _kategori = [];
  final Duration jeda;
  bool _modeError = false;

  RepositoryKategoriMock({this.jeda = const Duration(milliseconds: 700)});

  @override
  Future<List<Kategori>> ambilSemua() async {
    await Future.delayed(jeda);
    if (_modeError) {
      throw Exception(
          'Gagal memuat kategori. Periksa penyimpanan dan coba lagi.');
    }
    return List.unmodifiable(_kategori);
  }

  @override
  Future<void> buatDefault() async {
    await Future.delayed(jeda);
    isiKategoriDefault();
  }

  @override
  Future<Kategori> buat({
    required String nama,
    required String namaIkon,
    required int nilaiWarna,
  }) async {
    await Future.delayed(jeda);
    final id = _kategori.fold<int>(0, (m, k) => k.id > m ? k.id : m) + 1;
    final kategori = Kategori(
      id: id,
      nama: nama,
      namaIkon: namaIkon,
      nilaiWarna: nilaiWarna,
      adalahDefault: false,
      dibuatPada: DateTime.now(),
    );
    _kategori.add(kategori);
    return kategori;
  }

  @override
  Future<void> perbarui(Kategori kategori) async {
    await Future.delayed(jeda);
    final index = _kategori.indexWhere((k) => k.id == kategori.id);
    if (index >= 0) _kategori[index] = kategori;
  }

  @override
  Future<void> hapus(int id) async {
    await Future.delayed(jeda);
    _kategori.removeWhere((k) => k.id == id);
  }

  void isiKategoriDefault() {
    if (_kategori.isNotEmpty) return;
    final sekarang = DateTime.now();
    _kategori.addAll([
      Kategori(
        id: 1,
        nama: 'Makan',
        namaIkon: 'restaurant',
        nilaiWarna: 0xFFFF9800,
        adalahDefault: true,
        dibuatPada: sekarang,
      ),
      Kategori(
        id: 2,
        nama: 'Kos',
        namaIkon: 'home',
        nilaiWarna: 0xFF4CAF50,
        adalahDefault: true,
        dibuatPada: sekarang,
      ),
      Kategori(
        id: 3,
        nama: 'Transport',
        namaIkon: 'directions_bus',
        nilaiWarna: 0xFF2196F3,
        adalahDefault: true,
        dibuatPada: sekarang,
      ),
      Kategori(
        id: 4,
        nama: 'Lain-lain',
        namaIkon: 'category',
        nilaiWarna: 0xFF9C27B0,
        adalahDefault: true,
        dibuatPada: sekarang,
      ),
    ]);
  }

  @override
  void aktifkanModeError() => _modeError = true;

  @override
  void nonaktifkanModeError() => _modeError = false;

  @override
  bool get modeErrorAktif => _modeError;

  @override
  Future<void> reset() async {
    _kategori.clear();
    _modeError = false;
  }
}
