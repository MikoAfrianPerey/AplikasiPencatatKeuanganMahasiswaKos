import 'dart:async';
import 'dart:io';

class PesanGalat {
  const PesanGalat._();

  static const umum = 'Terjadi kesalahan. Silakan coba lagi.';

  static String ramah(Object error) {
    if (error is SocketException || error is HttpException) {
      return 'Gagal menghubungi server. Periksa koneksi internet.';
    }
    if (error is TimeoutException) {
      return 'Server terlalu lama merespons. Coba lagi.';
    }
    if (error is FormatException) {
      return 'Data dari server tidak dapat dibaca.';
    }
    return pesanException(error);
  }
}

String pesanException(Object error) =>
    error.toString().replaceFirst('Exception: ', '');
