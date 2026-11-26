import 'package:dompet_kos/data/model/Kategori.dart';
import 'package:dompet_kos/data/repository/RepositoryKategori.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late RepositoryKategoriMock repo;

  setUp(() {
    repo = RepositoryKategoriMock(jeda: Duration.zero);
  });

  group('RepositoryKategoriMock - buat', () {
    test('menambah kategori baru dengan id lanjutan', () async {
      await repo.buatDefault();
      final baru = await repo.buat(
        nama: 'Internet',
        namaIkon: 'wifi',
        nilaiWarna: 0xFF00BCD4,
      );
      expect(baru.id, 5);
      expect(baru.nama, 'Internet');
      expect(baru.adalahDefault, isFalse);
    });

    test('menambah kategori pertama saat kosong memberi id 1', () async {
      final baru = await repo.buat(
        nama: 'Listrik',
        namaIkon: 'wifi',
        nilaiWarna: 0xFFFF0000,
      );
      expect(baru.id, 1);
    });

    test('kategori baru muncul di ambilSemua', () async {
      await repo.buat(
        nama: 'Air',
        namaIkon: 'wifi',
        nilaiWarna: 0xFF0000FF,
      );
      final semua = await repo.ambilSemua();
      expect(semua.length, 1);
      expect(semua.first.nama, 'Air');
    });
  });

  group('RepositoryKategoriMock - perbarui', () {
    test('mengubah nama kategori', () async {
      await repo.buatDefault();
      final target = (await repo.ambilSemua()).first;
      await repo.perbarui(Kategori(
        id: target.id,
        nama: 'Makan & Minum',
        namaIkon: target.namaIkon,
        nilaiWarna: target.nilaiWarna,
        adalahDefault: target.adalahDefault,
        dibuatPada: target.dibuatPada,
      ));
      final hasil = await repo.ambilSemua();
      expect(hasil.first.nama, 'Makan & Minum');
    });

    test('perbarui id tidak ada tidak mengubah apapun', () async {
      await repo.buatDefault();
      await repo.perbarui(Kategori(
        id: 999,
        nama: 'Hantu',
        namaIkon: 'wifi',
        nilaiWarna: 0,
        dibuatPada: DateTime.now(),
      ));
      final hasil = await repo.ambilSemua();
      expect(hasil.length, 4);
    });
  });

  group('RepositoryKategoriMock - hapus', () {
    test('menghapus kategori yang ada', () async {
      await repo.buatDefault();
      await repo.hapus(1);
      final hasil = await repo.ambilSemua();
      expect(hasil.length, 3);
      expect(hasil.any((k) => k.id == 1), isFalse);
    });

    test('menghapus id tidak ada tidak error', () async {
      await repo.buatDefault();
      await repo.hapus(100);
      final hasil = await repo.ambilSemua();
      expect(hasil.length, 4);
    });
  });

  group('RepositoryKategoriMock - default', () {
    test('buatDefault mengisi 4 kategori', () async {
      await repo.buatDefault();
      final hasil = await repo.ambilSemua();
      expect(hasil.length, 4);
    });

    test('buatDefault idempoten', () async {
      await repo.buatDefault();
      await repo.buatDefault();
      final hasil = await repo.ambilSemua();
      expect(hasil.length, 4);
    });

    test('nama default sesuai spesifikasi', () async {
      await repo.buatDefault();
      final nama = (await repo.ambilSemua()).map((k) => k.nama).toList();
      expect(nama, containsAll(['Makan', 'Kos', 'Transport', 'Lain-lain']));
    });
  });

  group('RepositoryKategoriMock - mode error', () {
    test('aktifkanModeError membuat ambilSemua melempar', () async {
      repo.aktifkanModeError();
      expect(repo.modeErrorAktif, isTrue);
      expect(() => repo.ambilSemua(), throwsException);
    });

    test('nonaktifkanModeError memulihkan', () async {
      repo.aktifkanModeError();
      repo.nonaktifkanModeError();
      expect(repo.modeErrorAktif, isFalse);
      await repo.buatDefault();
      expect(await repo.ambilSemua(), isNotEmpty);
    });
  });

  group('RepositoryKategoriMock - reset', () {
    test('reset mengosongkan kategori', () async {
      await repo.buatDefault();
      await repo.reset();
      expect(await repo.ambilSemua(), isEmpty);
    });

    test('reset mematikan mode error', () async {
      repo.aktifkanModeError();
      await repo.reset();
      expect(repo.modeErrorAktif, isFalse);
    });
  });
}
