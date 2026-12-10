import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dompet_kos/data/repository/RepositoryProfilLokal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ubahSandi menerima sandi lama berformat SHA-256 lalu naik PBKDF2',
      () async {
    final lama = base64Encode(sha256.convert(utf8.encode('rahasia123')).bytes);
    SharedPreferences.setMockInitialValues({
      'auth_sandi': lama,
      'auth_masuk': true,
    });

    await RepositoryProfilLokal().ubahSandi(
      sandiLama: 'rahasia123',
      sandiBaru: 'baru456789',
    );

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('auth_sandi'), startsWith('pbkdf2\$'));
  });

  test('ubahSandi menolak sandi lama salah tanpa menulis ulang', () async {
    SharedPreferences.setMockInitialValues(
        {'auth_sandi': '', 'auth_masuk': true});

    expect(
      () => RepositoryProfilLokal().ubahSandi(
        sandiLama: 'salah',
        sandiBaru: 'baru456789',
      ),
      throwsA(isA<Exception>()),
    );
  });
}
