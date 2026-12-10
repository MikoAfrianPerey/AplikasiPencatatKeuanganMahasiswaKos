import 'package:dompet_kos/layanan/LayananAuth.dart';
import 'package:dompet_kos/provider/ProviderAuth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('ProviderAuth - validasi', () {
    test('validasiEmail menolak format salah', () {
      final auth = ProviderAuth(LayananAuth());
      expect(auth.validasiEmail('salah'), isNotNull);
    });

    test('validasiEmail menerima format benar', () {
      final auth = ProviderAuth(LayananAuth());
      expect(auth.validasiEmail('miko@kampus.ac.id'), isNull);
    });

    test('validasiSandi menolak pendek', () {
      final auth = ProviderAuth(LayananAuth());
      expect(auth.validasiSandi('123'), isNotNull);
    });

    test('validasiSandi menerima panjang', () {
      final auth = ProviderAuth(LayananAuth());
      expect(auth.validasiSandi('rahasia123'), isNull);
    });

    test('validasiNama mode daftar menolak pendek', () {
      final auth = ProviderAuth(LayananAuth());
      auth.modeDaftar = true;
      expect(auth.validasiNama('ab'), isNotNull);
    });
  });

  group('ProviderAuth - status', () {
    test('awal status initial', () {
      final auth = ProviderAuth(LayananAuth());
      expect(auth.status.status.toString(), 'Status.initial');
      expect(auth.sedangMasuk, isFalse);
    });

    test('modeDaftar default false', () {
      final auth = ProviderAuth(LayananAuth());
      expect(auth.modeDaftar, isFalse);
    });

    test('modeDaftar dapat diubah', () {
      final auth = ProviderAuth(LayananAuth());
      auth.modeDaftar = true;
      expect(auth.modeDaftar, isTrue);
    });
  });

  group('ProviderAuth - periksaSesi', () {
    test('tanpa sesi, status initial', () async {
      final auth = ProviderAuth(LayananAuth());
      await auth.periksaSesi();
      expect(auth.sedangMasuk, isFalse);
      expect(auth.sudahDaftar, isFalse);
    });
  });

  group('ProviderAuth - kirim', () {
    test('kirim dengan email tidak valid gagal', () async {
      final auth = ProviderAuth(LayananAuth());
      await auth.kirim(
        nama: 'Miko',
        email: 'salah',
        sandi: 'rahasia123',
      );
      expect(auth.status.adalahError, isTrue);
    });

    test('kirim mode daftar dengan data valid berhasil', () async {
      final auth = ProviderAuth(LayananAuth());
      auth.modeDaftar = true;
      await auth.kirim(
        nama: 'Miko',
        email: 'miko@kampus.ac.id',
        sandi: 'rahasia123',
      );
      expect(auth.status.adalahSukses, isTrue);
      expect(auth.sedangMasuk, isTrue);
    });

    test('kirim mode masuk tanpa akun gagal', () async {
      final auth = ProviderAuth(LayananAuth());
      await auth.kirim(
        nama: '',
        email: 'miko@kampus.ac.id',
        sandi: 'rahasia123',
      );
      expect(auth.status.adalahError, isTrue);
    });
  });

  group('ProviderAuth - keluar', () {
    test('keluar mengembalikan ke initial', () async {
      final auth = ProviderAuth(LayananAuth());
      auth.modeDaftar = true;
      await auth.kirim(
        nama: 'Miko',
        email: 'miko@kampus.ac.id',
        sandi: 'rahasia123',
      );
      await auth.keluar();
      expect(auth.sedangMasuk, isFalse);
    });
  });
}
