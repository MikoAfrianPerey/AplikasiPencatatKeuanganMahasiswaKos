import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

class SandiHash {
  const SandiHash._();

  static const iterasiBaku = 100000;
  static const panjangKunci = 32;
  static const panjangSalt = 16;
  static const _penanda = 'pbkdf2';

  static List<int> turunanKunci(
    String sandi,
    List<int> salt, {
    required int iterasi,
    int panjang = panjangKunci,
  }) {
    final hmac = Hmac(sha256, utf8.encode(sandi));
    final blok = (panjang / 32).ceil();
    final hasil = Uint8List(blok * 32);
    for (var i = 1; i <= blok; i++) {
      var u = hmac.convert([...salt, ..._indeks(i)]).bytes;
      final t = Uint8List.fromList(u);
      for (var n = 1; n < iterasi; n++) {
        u = hmac.convert(u).bytes;
        for (var k = 0; k < t.length; k++) {
          t[k] ^= u[k];
        }
      }
      hasil.setRange((i - 1) * 32, i * 32, t);
    }
    return hasil.sublist(0, panjang);
  }

  static List<int> _indeks(int i) =>
      [(i >> 24) & 0xff, (i >> 16) & 0xff, (i >> 8) & 0xff, i & 0xff];

  static String buat(String sandi, {int iterasi = iterasiBaku}) {
    final acak = Random.secure();
    final salt = List<int>.generate(panjangSalt, (_) => acak.nextInt(256));
    final kunci = turunanKunci(sandi, salt, iterasi: iterasi);
    return '$_penanda\$$iterasi\$${base64Encode(salt)}\$${base64Encode(kunci)}';
  }

  static bool perluMigrasi(String tersimpan) =>
      !tersimpan.startsWith('$_penanda\$');

  static bool cocok(String tersimpan, String sandi) {
    if (tersimpan.isEmpty) return false;
    if (perluMigrasi(tersimpan)) {
      final lama = base64Encode(sha256.convert(utf8.encode(sandi)).bytes);
      return lama == tersimpan;
    }
    final bagian = tersimpan.split(r'$');
    if (bagian.length != 4) return false;
    final iterasi = int.tryParse(bagian[1]);
    if (iterasi == null || iterasi < 1) return false;
    try {
      final salt = base64Decode(bagian[2]);
      final diharapkan = base64Decode(bagian[3]);
      final kunci = turunanKunci(
        sandi,
        salt,
        iterasi: iterasi,
        panjang: diharapkan.length,
      );
      return _sama(kunci, diharapkan);
    } on FormatException {
      return false;
    }
  }

  static bool _sama(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var beda = 0;
    for (var i = 0; i < a.length; i++) {
      beda |= a[i] ^ b[i];
    }
    return beda == 0;
  }
}
