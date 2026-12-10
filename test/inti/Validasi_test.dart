import 'package:dompet_kos/inti/validasi/ProfilValidasi.dart';
import 'package:dompet_kos/inti/validasi/ValidasiAngka.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProfilValidasi - nama', () {
    test('mode daftar: menolak nama pendek', () {
      expect(ProfilValidasi.nama('ab', modeDaftar: true), isNotNull);
    });

    test('mode daftar: menerima nama valid', () {
      expect(ProfilValidasi.nama('Miko', modeDaftar: true), isNull);
    });

    test('mode masuk: nama selalu valid', () {
      expect(ProfilValidasi.nama('', modeDaftar: false), isNull);
    });

    test('nama kosong ditolak', () {
      expect(ProfilValidasi.nama('', modeDaftar: true), isNotNull);
    });

    test('nama null ditolak', () {
      expect(ProfilValidasi.nama(null, modeDaftar: true), isNotNull);
    });
  });

  group('ProfilValidasi - email', () {
    test('menolak email kosong', () {
      expect(ProfilValidasi.email(''), isNotNull);
    });

    test('menolak email tanpa @', () {
      expect(ProfilValidasi.email('bukan-email'), isNotNull);
    });

    test('menolak email tanpa domain', () {
      expect(ProfilValidasi.email('miko@'), isNotNull);
    });

    test('menerima email valid', () {
      expect(ProfilValidasi.email('miko@kampus.ac.id'), isNull);
    });

    test('menerima email dengan trim', () {
      expect(ProfilValidasi.email('  miko@kampus.ac.id  '), isNull);
    });

    test('menolak null', () {
      expect(ProfilValidasi.email(null), isNotNull);
    });
  });

  group('ProfilValidasi - sandi', () {
    test('menolak sandi pendek', () {
      expect(ProfilValidasi.sandi('123'), isNotNull);
    });

    test('menolak sandi null', () {
      expect(ProfilValidasi.sandi(null), isNotNull);
    });

    test('menerima sandi 6 karakter', () {
      expect(ProfilValidasi.sandi('rahasia123'), isNull);
    });

    test('menerima sandi tepat 6 karakter', () {
      expect(ProfilValidasi.sandi('abc123'), isNull);
    });
  });

  group('ProfilValidasi - sandiBaru', () {
    test('menolak sandi lama kosong', () {
      expect(
        ProfilValidasi.sandiBaru(
          sandiLama: '',
          sandiBaru: 'baru123',
          konfirmasi: 'baru123',
        ),
        isNotNull,
      );
    });

    test('menolak sandi baru pendek', () {
      expect(
        ProfilValidasi.sandiBaru(
          sandiLama: 'lama123',
          sandiBaru: '123',
          konfirmasi: '123',
        ),
        isNotNull,
      );
    });

    test('menolak sandi baru sama dengan lama', () {
      expect(
        ProfilValidasi.sandiBaru(
          sandiLama: 'sama123',
          sandiBaru: 'sama123',
          konfirmasi: 'sama123',
        ),
        isNotNull,
      );
    });

    test('menolak konfirmasi beda', () {
      expect(
        ProfilValidasi.sandiBaru(
          sandiLama: 'lama123',
          sandiBaru: 'baru123',
          konfirmasi: 'beda123',
        ),
        isNotNull,
      );
    });

    test('menerima sandi baru valid', () {
      expect(
        ProfilValidasi.sandiBaru(
          sandiLama: 'lama123',
          sandiBaru: 'baru123',
          konfirmasi: 'baru123',
        ),
        isNull,
      );
    });
  });

  group('ValidasiAngka - jumlahPositif', () {
    test('menolak null', () {
      expect(ValidasiAngka.jumlahPositif(null, 'pesan'), 'pesan');
    });

    test('menolak 0', () {
      expect(ValidasiAngka.jumlahPositif('0', 'pesan'), 'pesan');
    });

    test('menolak negatif', () {
      expect(ValidasiAngka.jumlahPositif('-5', 'pesan'), 'pesan');
    });

    test('menolak bukan angka', () {
      expect(ValidasiAngka.jumlahPositif('abc', 'pesan'), 'pesan');
    });

    test('menerima positif', () {
      expect(ValidasiAngka.jumlahPositif('5000', 'pesan'), isNull);
    });
  });

  group('ValidasiAngka - batasTidakNegatif', () {
    test('menolak bukan angka', () {
      expect(ValidasiAngka.batasTidakNegatif('x'), isNotNull);
    });

    test('menolak negatif', () {
      expect(ValidasiAngka.batasTidakNegatif('-1'), isNotNull);
    });

    test('menerima 0', () {
      expect(ValidasiAngka.batasTidakNegatif('0'), isNull);
    });

    test('menerima positif', () {
      expect(ValidasiAngka.batasTidakNegatif('100'), isNull);
    });

    test('menerima kosong sebagai 0?', () {
      expect(ValidasiAngka.batasTidakNegatif(''), isNotNull);
    });
  });
}
