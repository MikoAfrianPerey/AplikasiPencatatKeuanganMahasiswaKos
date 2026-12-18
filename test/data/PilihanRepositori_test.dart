import 'package:dompet_kos/app.dart';
import 'package:dompet_kos/data/database/BantuanDatabase.dart';
import 'package:dompet_kos/data/repository/RepositoryTransaksiApi.dart';
import 'package:dompet_kos/data/repository/RepositoryTransaksiSqlite.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final db = BantuanDatabase.instance;

  test('default memakai SQLite agar HP fisik jalan tanpa backend', () {
    expect(pilihRepositoriTransaksi(db, pakaiApi: false), isA<RepositoryTransaksiSqlite>());
  });

  test('pakaiApi true memakai API', () {
    final repo = pilihRepositoriTransaksi(db, pakaiApi: true);
    expect(repo, isA<RepositoryTransaksiApi>());
    (repo as RepositoryTransaksiApi).tutup();
  });
}
