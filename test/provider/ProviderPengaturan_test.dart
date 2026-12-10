import 'package:dompet_kos/data/repository/RepositoryKategori.dart';
import 'package:dompet_kos/data/repository/RepositoryTransaksi.dart';
import 'package:dompet_kos/layanan/LayananNotifikasi.dart';
import 'package:dompet_kos/provider/ProviderPengaturan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NotifikasiIzinDitolak extends LayananNotifikasi {
  @override
  Future<bool> mintaIzin() async => false;

  @override
  Future<void> jadwalkanPengingatHarian({
    required bool aktif,
    int jam = 21,
    int menit = 0,
  }) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ProviderPengaturan buat() => ProviderPengaturan(
        RepositoryKategoriMock(jeda: Duration.zero),
        RepositoryTransaksiMock(jeda: Duration.zero),
        _NotifikasiIzinDitolak(),
      );

  test('jam pengingat bertahan setelah provider dibuat ulang', () async {
    SharedPreferences.setMockInitialValues({});

    final pertama = buat();
    await pertama.setJamPengingat(19, 30);

    final kedua = buat();
    await kedua.muatJamPengingat();
    expect(kedua.labelPengingat, '19:30');
  });

  test('jam pengingat tetap tersimpan walau izin notifikasi ditolak',
      () async {
    SharedPreferences.setMockInitialValues({});

    final provider = buat();
    final diizinkan = await provider.setJamPengingat(7, 5);

    expect(diizinkan, isFalse);
    expect(provider.labelPengingat, '07:05');
  });

  test('jam pengingat baku tetap 21:00 bila belum pernah disimpan', () async {
    SharedPreferences.setMockInitialValues({});
    final provider = buat();
    await provider.muatJamPengingat();
    expect(provider.labelPengingat, '21:00');
  });
}
