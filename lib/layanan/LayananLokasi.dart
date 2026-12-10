import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../inti/utils/LogAplikasi.dart';

class HasilLokasi {
  final String? label;
  final String? pesan;

  const HasilLokasi.berhasil(this.label) : pesan = null;

  const HasilLokasi.batal(this.pesan) : label = null;

  bool get ada => label != null;
}

class LayananLokasi {
  static String formatKoordinat(double lat, double lon) =>
      '${lat.toStringAsFixed(3)}, ${lon.toStringAsFixed(3)}';

  Future<HasilLokasi> ambilLokasi() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const HasilLokasi.batal(
          'Layanan lokasi mati. Nyalakan GPS lalu coba lagi.',
        );
      }

      var izin = await Geolocator.checkPermission();
      if (izin == LocationPermission.denied) {
        izin = await Geolocator.requestPermission();
      }
      if (izin == LocationPermission.denied) {
        return const HasilLokasi.batal(
          'Izin lokasi ditolak. Transaksi tetap bisa disimpan tanpa lokasi.',
        );
      }
      if (izin == LocationPermission.deniedForever) {
        return const HasilLokasi.batal(
          'Izin lokasi diblokir permanen. Aktifkan lewat Pengaturan Android.',
        );
      }

      final posisi = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 25),
      );
      return HasilLokasi.berhasil(
        formatKoordinat(posisi.latitude, posisi.longitude),
      );
    } on TimeoutException {
      final terakhir = await Geolocator.getLastKnownPosition();
      if (terakhir != null) {
        return HasilLokasi.berhasil(
          formatKoordinat(terakhir.latitude, terakhir.longitude),
        );
      }
      return const HasilLokasi.batal(
        'Lokasi belum tersedia. Coba lagi di area terbuka.',
      );
    } on Exception catch (error) {
      LogAplikasi.error('Gagal mengambil lokasi', error: error);
      return const HasilLokasi.batal('Gagal mengambil lokasi. Coba lagi.');
    }
  }
}
