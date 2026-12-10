import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dompet_kos/inti/keamanan/SandiHash.dart';
import 'package:flutter_test/flutter_test.dart';

String _hex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

void main() {
  test('turunanKunci cocok dengan vektor PBKDF2-HMAC-SHA256', () {
    final hasil = SandiHash.turunanKunci(
      'password',
      utf8.encode('salt'),
      iterasi: 1,
      panjang: 32,
    );
    expect(
      _hex(hasil),
      '120fb6cffcf8b32c43e7225256c4f837'
      'a86548c92ccc35480805987cb70be17b',
    );
  });

  test('buat memakai format pbkdf2 dan salt acak', () {
    final a = SandiHash.buat('rahasia123', iterasi: 10);
    final b = SandiHash.buat('rahasia123', iterasi: 10);
    expect(a, startsWith('pbkdf2\$10\$'));
    expect(a, isNot(b));
  });

  test('cocok menerima sandi benar dan menolak sandi salah', () {
    final tersimpan = SandiHash.buat('rahasia123', iterasi: 10);
    expect(SandiHash.cocok(tersimpan, 'rahasia123'), isTrue);
    expect(SandiHash.cocok(tersimpan, 'salah'), isFalse);
  });

  test('perluMigrasi true untuk hash SHA-256 lama', () {
    final lama = base64Encode(sha256.convert(utf8.encode('rahasia123')).bytes);
    expect(SandiHash.perluMigrasi(lama), isTrue);
    expect(SandiHash.perluMigrasi(SandiHash.buat('x', iterasi: 10)), isFalse);
  });

  test('cocok tetap menerima hash SHA-256 lama', () {
    final lama = base64Encode(sha256.convert(utf8.encode('rahasia123')).bytes);
    expect(SandiHash.cocok(lama, 'rahasia123'), isTrue);
    expect(SandiHash.cocok(lama, 'salah'), isFalse);
  });

  test('hash rusak ditolak tanpa melempar', () {
    expect(SandiHash.cocok('pbkdf2\$abc\$x\$y', 'x'), isFalse);
    expect(SandiHash.cocok('', 'x'), isFalse);
  });
}
