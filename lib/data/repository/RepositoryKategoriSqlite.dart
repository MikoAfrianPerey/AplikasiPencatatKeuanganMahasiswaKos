import '../database/BantuanDatabase.dart';
import '../model/Kategori.dart';
import 'RepositoryKategori.dart';

class RepositoryKategoriSqlite implements RepositoryKategori {
  final BantuanDatabase _db;
  bool _modeError = false;

  RepositoryKategoriSqlite([BantuanDatabase? db])
      : _db = db ?? BantuanDatabase.instance;

  @override
  Future<List<Kategori>> ambilSemua() async {
    if (_modeError) {
      throw Exception(
          'Gagal memuat kategori. Periksa penyimpanan dan coba lagi.');
    }
    final hasil = await _db.kueri('kategori', orderBy: 'id ASC');
    return hasil.map((m) => Kategori.dariMap(m)).toList();
  }

  @override
  Future<void> buatDefault() async {
    final ada = await _db.kueri('kategori');
    if (ada.isNotEmpty) return;

    final sekarang = DateTime.now();
    final defaultKategori = [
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
    ];

    for (final item in defaultKategori) {
      await _db.sisipkan('kategori', item.keMap());
    }
  }

  @override
  Future<Kategori> buat({
    required String nama,
    required String namaIkon,
    required int nilaiWarna,
  }) async {
    final id = await _db.sisipkan('kategori', {
      'nama': nama,
      'nama_ikon': namaIkon,
      'warna': nilaiWarna,
      'adalah_default': 0,
      'dibuat_pada': DateTime.now().toIso8601String(),
    });
    return Kategori(
      id: id,
      nama: nama,
      namaIkon: namaIkon,
      nilaiWarna: nilaiWarna,
      adalahDefault: false,
      dibuatPada: DateTime.now(),
    );
  }

  @override
  Future<void> perbarui(Kategori kategori) async {
    await _db.perbarui(
      'kategori',
      {
        'nama': kategori.nama,
        'nama_ikon': kategori.namaIkon,
        'warna': kategori.nilaiWarna,
      },
      where: 'id = ?',
      whereArgs: [kategori.id],
    );
  }

  @override
  Future<void> hapus(int id) async {
    await _db.hapus('kategori', where: 'id = ?', whereArgs: [id]);
  }

  @override
  void aktifkanModeError() => _modeError = true;

  @override
  void nonaktifkanModeError() => _modeError = false;

  @override
  bool get modeErrorAktif => _modeError;

  @override
  Future<void> reset() async {
    await _db.hapus('kategori', where: '1 = 1', whereArgs: []);
    _modeError = false;
  }
}
