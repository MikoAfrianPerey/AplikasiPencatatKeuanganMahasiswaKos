import 'package:dompet_kos/data/model/Transaksi.dart';
import 'package:dompet_kos/inti/utils/EksporCsv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

Transaksi _t({
  int id = 1,
  String catatan = '',
  String? lokasi,
  int jumlah = 25000,
}) =>
    Transaksi(
      id: id,
      idPeriodeBudget: 1,
      idKategori: 2,
      jenisTransaksi: JenisTransaksi.pengeluaran,
      jumlah: jumlah,
      catatan: catatan,
      tanggalTransaksi: DateTime(2026, 10, 5),
      dibuatPada: DateTime(2026, 10, 5),
      lokasi: lokasi,
    );

String _nama(int id) => id == 2 ? 'Makan' : 'Lain-lain';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  test('header selalu ada walau data kosong', () {
    final csv = EksporCsv.bangun(const [], namaKategori: _nama);
    expect(
        csv.split('\n').first, 'Tanggal,Jenis,Kategori,Jumlah,Catatan,Lokasi');
    expect(csv.trim().split('\n'), hasLength(1));
  });

  test('baris data berisi nilai benar', () {
    final csv = EksporCsv.bangun([_t()], namaKategori: _nama);
    final baris = csv.trim().split('\n')[1].split(',');
    expect(baris[1], 'PENGELUARAN');
    expect(baris[2], 'Makan');
    expect(baris[3], '25000');
  });

  test('catatan berisi koma dan kutip di-escape', () {
    final csv = EksporCsv.bangun(
      [_t(catatan: 'Makan "enak", murah')],
      namaKategori: _nama,
    );
    expect(csv, contains('"Makan ""enak"", murah"'));
  });

  test('catatan berisi baris baru di-escape', () {
    final csv = EksporCsv.bangun(
      [_t(catatan: 'baris satu\nbaris dua')],
      namaKategori: _nama,
    );
    expect(csv, contains('"baris satu\nbaris dua"'));
  });

  test('lokasi null menjadi sel kosong', () {
    final csv = EksporCsv.bangun([_t()], namaKategori: _nama);
    expect(csv.trim().split('\n')[1].endsWith(','), isTrue);
  });
}
