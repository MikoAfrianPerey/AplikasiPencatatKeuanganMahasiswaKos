import '../../data/model/Transaksi.dart';

class FilterTransaksi {
  const FilterTransaksi._();

  static List<Transaksi> rentang(
    List<Transaksi> daftar, {
    DateTime? mulai,
    DateTime? akhir,
  }) {
    if (mulai == null && akhir == null) return List.unmodifiable(daftar);
    final bawah =
        mulai == null ? null : DateTime(mulai.year, mulai.month, mulai.day);
    final atas =
        akhir == null ? null : DateTime(akhir.year, akhir.month, akhir.day);
    return daftar.where((t) {
      final tanggal = DateTime(
        t.tanggalTransaksi.year,
        t.tanggalTransaksi.month,
        t.tanggalTransaksi.day,
      );
      if (bawah != null && tanggal.isBefore(bawah)) return false;
      if (atas != null && tanggal.isAfter(atas)) return false;
      return true;
    }).toList();
  }

  static List<Transaksi> cari(List<Transaksi> daftar, String kataKunci) {
    final kunci = kataKunci.trim().toLowerCase();
    if (kunci.isEmpty) return List.unmodifiable(daftar);
    return daftar
        .where((t) => t.catatan.toLowerCase().contains(kunci))
        .toList();
  }
}
