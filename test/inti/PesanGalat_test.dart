import 'dart:io';

import 'package:dompet_kos/inti/utils/PesanGalat.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('SocketException tidak membocorkan host', () {
    final pesan = PesanGalat.ramah(
      const SocketException('Failed host lookup: 10.0.2.2'),
    );
    expect(pesan, 'Gagal menghubungi server. Periksa koneksi internet.');
    expect(pesan, isNot(contains('10.0.2.2')));
  });

  test('HttpException tidak membocorkan uri', () {
    final pesan = PesanGalat.ramah(
      HttpException('gagal',
          uri: Uri.parse('http://10.0.2.2:8080/transaksi?id=3')),
    );
    expect(pesan, isNot(contains('10.0.2.2')));
  });

  test('FormatException memakai pesan generik', () {
    expect(
      PesanGalat.ramah(const FormatException('Respons transaksi rusak')),
      'Data dari server tidak dapat dibaca.',
    );
  });

  test('pesan domain sendiri tetap tampil', () {
    expect(
      PesanGalat.ramah(Exception('Email atau sandi salah.')),
      'Email atau sandi salah.',
    );
  });
}
