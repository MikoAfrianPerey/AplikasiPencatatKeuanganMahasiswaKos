import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/model/PeriodeBudget.dart';
import '../../../data/model/Transaksi.dart';
import '../../../data/repository/RepositoryKategori.dart';
import '../../../data/repository/RepositoryPeriodeBudget.dart';
import '../../../data/repository/RepositoryTransaksi.dart';
import '../../../inti/routing/RuteAplikasi.dart';
import '../../../inti/utils/DataBeranda.dart';
import '../../../inti/utils/LogAplikasi.dart';
import '../../../inti/utils/PemetaIkon.dart';
import '../../../inti/utils/PemformatMataUang.dart';
import '../../../inti/utils/PemformatTanggal.dart';
import '../../../inti/utils/SisaHari.dart';
import '../../../inti/utils/PesanGalat.dart';
import '../../../inti/utils/TataLetak.dart';
import '../../../inti/utils/UmpanBalik.dart';
import '../shell/LayarShell.dart';
import '../../widget/KartuSaldo.dart';
import '../../widget/StateKosong.dart';
import '../../widget/TampilanStatus.dart';

class LayarDashboard extends StatefulWidget {
  const LayarDashboard({super.key});

  @override
  State<LayarDashboard> createState() => _KeadaanLayarDashboard();
}

class _KeadaanLayarDashboard extends State<LayarDashboard> {
  DataBeranda _data = const DataBeranda(transaksi: [], kategori: []);
  PeriodeBudget? _periode;
  bool _sedangMemuat = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  Future<void> _muatData() async {
    if (!mounted) return;
    final repoTransaksi = context.read<RepositoryTransaksi>();
    final repoKategori = context.read<RepositoryKategori>();
    final repoPeriode = context.read<RepositoryPeriodeBudget>();
    try {
      final periode = await repoPeriode.ambilPeriodeAktif();
      final dasar = await DataBeranda.muat(
        transaksi: repoTransaksi,
        kategori: repoKategori,
      );
      final data = periode == null
          ? dasar.kosong()
          : dasar
              .denganRentang(periode.tanggalMulai, periode.tanggalAkhir)
              .denganAnggaran(periode.totalPemasukan);
      if (mounted) {
        setState(() {
          _data = data;
          _periode = periode;
          _sedangMemuat = false;
          _error = null;
        });
      }
    } catch (error) {
      LogAplikasi.error('Gagal memuat data beranda', error: error);
      if (mounted) {
        setState(() {
          _sedangMemuat = false;
          _error = PesanGalat.ramah(error);
        });
      }
    }
  }

  void _bukaPengaturan(BuildContext context) {
    Navigator.pushNamed(context, RuteAplikasi.pengaturan).then((_) {
      if (mounted) _muatData();
    });
  }

  Future<void> _tambahTransaksi() async {
    final navigator = Navigator.of(context);
    final pesan = await navigator.pushNamed(RuteAplikasi.tambahTransaksi);
    await _muatData();
    if (pesan is String && mounted) UmpanBalik.sukses(context, pesan);
  }

  Future<void> _buatPeriodeBaru() async {
    final navigator = Navigator.of(context);
    final tersimpan = await navigator.pushNamed(RuteAplikasi.onboarding);
    if (!mounted) return;
    await _muatData();
    if (!mounted) return;
    if (tersimpan == true) {
      UmpanBalik.sukses(context, 'Periode anggaran dibuat');
    }
  }

  Widget _itemTransaksi(Transaksi t, ThemeData tema) {
    final kat = _data.cariKategori(t.idKategori);
    final adalahPemasukan = t.jenisTransaksi == JenisTransaksi.pemasukan;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: kat != null
            ? Color(kat.nilaiWarna).withOpacity(0.15)
            : Colors.grey.withOpacity(0.15),
        child: Icon(
          kat != null ? PemetaIkon.dariNama(kat.namaIkon) : Icons.category,
          color: kat != null ? Color(kat.nilaiWarna) : Colors.grey,
        ),
      ),
      title: Text(_data.namaKategori(t.idKategori)),
      subtitle: Text(
        t.catatan.isNotEmpty
            ? '${PemformatTanggal.formatPendek(t.tanggalTransaksi)} - ${t.catatan}'
            : PemformatTanggal.formatPendek(t.tanggalTransaksi),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        '${adalahPemasukan ? '+' : '-'} ${PemformatMataUang.format(t.jumlah)}',
        style: tema.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: adalahPemasukan ? Colors.green : Colors.red,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final totalPemasukan = _data.totalPemasukan();
    final totalPengeluaran = _data.totalPengeluaran();
    final sisaSaldo = totalPemasukan - totalPengeluaran;

    final sekarang = DateTime.now();
    final sisaHari = SisaHari.hitung(sekarang);

    final terbaru = _data.terbaru(5);

    return ScaffoldNavigasi(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('DompetKos'),
          centerTitle: false,
          actions: [
            IconButton(
              icon: const Icon(Icons.settings),
              tooltip: 'Pengaturan',
              onPressed: () => _bukaPengaturan(context),
            ),
          ],
        ),
        body: _sedangMemuat
            ? const IndikatorMemuat(pesan: 'Memuat data transaksi...')
            : _error != null
                ? TampilanStatus(
                    sedangMemuat: false,
                    pesanMemuat: '',
                    error: _error,
                    judulError: 'Gagal memuat data',
                    ikonError: Icons.wifi_off,
                    saatCobaLagi: _muatData,
                    child: const SizedBox.shrink(),
                  )
                : RefreshIndicator(
                    onRefresh: _muatData,
                    child: TataLetak.pusatkan(
                      context,
                      ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          KartuSaldo(
                            sisaSaldo: sisaSaldo,
                            totalPemasukan: totalPemasukan,
                            totalPengeluaran: totalPengeluaran,
                            sisaHari: sisaHari,
                            labelPeriode: _periode == null
                                ? null
                                : PemformatTanggal.namaBulan(
                                    _periode!.bulanPeriode,
                                    _periode!.tahunPeriode,
                                  ),
                            tanggalAkhirPeriode: _periode == null
                                ? null
                                : PemformatTanggal.formatPendek(
                                    _periode!.tanggalAkhir,
                                  ),
                            saatBuatPeriode:
                                _periode == null ? _buatPeriodeBaru : null,
                          ),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Transaksi Terbaru',
                                style: tema.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          if (terbaru.isEmpty)
                            const Card(
                              child: Padding(
                                padding: EdgeInsets.all(32),
                                child: StateKosong(
                                  ikon: Icons.receipt_long,
                                  judul: 'Belum Ada Transaksi',
                                  pesan:
                                      'Tekan tombol + untuk menambah transaksi pertamamu.',
                                ),
                              ),
                            )
                          else if (TataLetak.lebar(context))
                            Wrap(
                              spacing: 16,
                              runSpacing: 16,
                              children: terbaru
                                  .map((t) => SizedBox(
                                        width: (TataLetak.lebarKonten(context) -
                                                48) /
                                            2,
                                        child: Card(
                                          child: _itemTransaksi(t, tema),
                                        ),
                                      ))
                                  .toList(),
                            )
                          else
                            Card(
                              child: Column(
                                children: terbaru
                                    .map((t) => _itemTransaksi(t, tema))
                                    .toList(),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
        floatingActionButton: FloatingActionButton.extended(
          icon: const Icon(Icons.add),
          label: const Text('Tambah Transaksi'),
          tooltip: 'Tambah transaksi baru',
          onPressed: _tambahTransaksi,
        ),
      ),
    );
  }
}
