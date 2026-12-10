import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final manifest =
      File('android/app/src/main/AndroidManifest.xml').readAsStringSync();

  test('backup dimatikan di manifest utama', () {
    expect(manifest, contains('android:allowBackup="false"'));
  });

  test('cleartext tidak diizinkan global', () {
    expect(manifest, isNot(contains('android:usesCleartextTraffic="true"')));
    expect(
      manifest,
      contains('android:networkSecurityConfig="@xml/network_security_config"'),
    );
  });

  test('konfigurasi jaringan rilis hanya mengizinkan host lokal', () {
    final xml = File(
      'android/app/src/main/res/xml/network_security_config.xml',
    ).readAsStringSync();
    expect(xml, contains('10.0.2.2'));
    expect(xml, contains('cleartextTrafficPermitted="false"'));
  });

  test('debug tetap boleh cleartext untuk perangkat fisik', () {
    final xml = File(
      'android/app/src/debug/res/xml/network_security_config.xml',
    ).readAsStringSync();
    expect(xml, contains('cleartextTrafficPermitted="true"'));
  });
}
