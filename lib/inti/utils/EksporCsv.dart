import '../../data/model/Transaksi.dart';
import 'PemformatTanggal.dart';

class EksporCsv {
  const EksporCsv._();

  static const header = 'Tanggal,Jenis,Kategori,Jumlah,Catatan,Lokasi';

  static String bangun(
    List<Transaksi> daftar, {
    required String Function(int) namaKategori,
  }) {
    final baris = <String>[header];
    for (final t in daftar) {
      baris.add([
        PemformatTanggal.formatPendek(t.tanggalTransaksi),
        t.jenisTransaksi == JenisTransaksi.pemasukan
            ? 'PEMASUKAN'
            : 'PENGELUARAN',
        _sel(namaKategori(t.idKategori)),
        '${t.jumlah}',
        _sel(t.catatan),
        _sel(t.lokasi ?? ''),
      ].join(','));
    }
    return '${baris.join('\n')}\n';
  }

  static String _sel(String nilai) {
    if (nilai.contains(',') || nilai.contains('"') || nilai.contains('\n')) {
      return '"${nilai.replaceAll('"', '""')}"';
    }
    return nilai;
  }
}
