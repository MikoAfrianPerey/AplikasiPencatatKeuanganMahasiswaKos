import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../../../data/model/Kategori.dart';
import '../../../data/model/Transaksi.dart';
import '../../../layanan/LayananLokasi.dart';
import '../../../inti/utils/PemetaIkon.dart';
import '../../../inti/utils/PemformatMataUang.dart';
import '../../../inti/utils/PemformatTanggal.dart';
import '../../../inti/utils/TataLetak.dart';
import '../../../inti/utils/UmpanBalik.dart';
import '../../../provider/ProviderTransaksi.dart';
import '../../widget/DialogPenjelasanIzin.dart';
import '../../widget/KartuPeringatan.dart';
import '../../widget/KeypadAngka.dart';
import '../../widget/StateKosong.dart';
import '../../widget/TampilanStatus.dart';
import '../../widget/TombolUtama.dart';

class LayarTambahTransaksi extends StatefulWidget {
  final Transaksi? transaksiDiedit;

  const LayarTambahTransaksi({super.key, this.transaksiDiedit});

  @override
  State<LayarTambahTransaksi> createState() => _KeadaanLayarTambahTransaksi();
}

class _KeadaanLayarTambahTransaksi extends State<LayarTambahTransaksi> {
  bool _sudahMuat = false;
  bool _sedangMengambilLokasi = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_sudahMuat) {
      _sudahMuat = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final provider = context.read<ProviderTransaksi>();
        final diedit = widget.transaksiDiedit;
        if (diedit == null) {
          provider.reset();
          provider.muatKategori();
        } else {
          provider.muatUntukEdit(diedit);
        }
      });
    }
  }

  Future<void> _pilihTanggal(ProviderTransaksi provider) async {
    final dipilih = await showDatePicker(
      context: context,
      initialDate: provider.tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText: 'Pilih tanggal transaksi',
    );
    if (dipilih != null) provider.setTanggal(dipilih);
  }

  Future<void> _ambilLokasi(ProviderTransaksi provider) async {
    final setuju = await DialogPenjelasanIzin.tampilkan(
      context,
      judul: 'Lampirkan Lokasi?',
      pesan: 'Lokasi hanya dipakai untuk menandai tempat transaksi dan '
          'disimpan di perangkat ini. Lokasi dibulatkan ke ±110 meter '
          'agar tidak terlalu presisi. Kamu boleh menolak.',
    );
    if (!setuju || !mounted) return;
    setState(() => _sedangMengambilLokasi = true);
    UmpanBalik.info(context, 'Mengambil lokasi perangkat...');
    final hasil = await LayananLokasi().ambilLokasi();
    if (!mounted) return;
    setState(() => _sedangMengambilLokasi = false);
    if (hasil.ada) {
      provider.setLokasi(hasil.label, info: 'Lokasi: ${hasil.label}');
      UmpanBalik.sukses(context, 'Lokasi berhasil dilampirkan');
    } else {
      provider.setLokasi(null);
      _tampilkanPesanLokasi(hasil.pesan ?? 'Lokasi tidak tersedia');
    }
  }

  void _tampilkanPesanLokasi(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'Pengaturan',
          onPressed: () => Geolocator.openAppSettings(),
        ),
      ),
    );
  }

  Future<void> _simpan(ProviderTransaksi provider) async {
    await provider.simpanTransaksi();
    if (!mounted) return;
    final status = provider.statusSimpan;
    if (status.adalahSukses) {
      final pesan = widget.transaksiDiedit == null
          ? 'Transaksi berhasil disimpan'
          : 'Transaksi berhasil diperbarui';
      Navigator.pop(context, pesan);
    } else if (status.adalahError) {
      UmpanBalik.galat(context, status.pesan ?? 'Gagal menyimpan transaksi');
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProviderTransaksi>();
    final status = provider.statusKategori;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.transaksiDiedit == null
              ? 'Tambah Transaksi'
              : 'Edit Transaksi',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => provider.reset(),
          ),
        ],
      ),
      body: SafeArea(
        child: status.sedangLoading
            ? _bangunLoading(context)
            : status.adalahKosong
                ? _bangunKosong(provider)
                : status.adalahError
                    ? _bangunError(provider)
                    : _bangunKonten(context, provider),
      ),
    );
  }

  Widget _bangunLoading(BuildContext context) {
    return const IndikatorMemuat(pesan: 'Memuat kategori...');
  }

  Widget _bangunKosong(ProviderTransaksi provider) {
    return const Center(
      child: StateKosong(
        ikon: Icons.category_outlined,
        judul: 'Belum Ada Kategori',
        pesan: 'Tambahkan kategori terlebih dahulu pada layar Onboarding '
            'sebelum mencatat transaksi.',
      ),
    );
  }

  Widget _bangunError(ProviderTransaksi provider) {
    final tema = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off,
              size: 80,
              color: tema.colorScheme.error.withOpacity(0.6),
            ),
            const SizedBox(height: 16),
            Text(
              'Gagal Memuat Kategori',
              style: tema.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Terjadi kesalahan saat memuat data. Coba lagi beberapa saat.',
              style: tema.textTheme.bodyMedium?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            TombolUtama(
              label: 'Coba Lagi',
              ikon: Icons.refresh,
              saatDitekan: () => provider.muatKategori(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bangunKonten(BuildContext context, ProviderTransaksi provider) {
    final tema = Theme.of(context);
    final daftar = provider.kategori ?? <Kategori>[];
    final sedangMenyimpan = provider.statusSimpan.sedangLoading;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: TataLetak.pusatkan(
              context,
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: false, label: Text('Pengeluaran')),
                        ButtonSegment(value: true, label: Text('Pemasukan')),
                      ],
                      selected: {provider.adalahPemasukan},
                      onSelectionChanged: (pilihan) =>
                          provider.setJenis(pilihan.first),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      PemformatMataUang.format(
                          int.tryParse(provider.jumlah) ?? 0),
                      style: tema.textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: provider.adalahPemasukan
                            ? Colors.green
                            : Colors.red,
                      ),
                    ),
                  ),
                  if (provider.errorForm != null) ...[
                    const SizedBox(height: 8),
                    KartuPeringatan(pesan: provider.errorForm!),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 120,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: daftar.length,
                      itemBuilder: (context, index) {
                        final item = daftar[index];
                        final terpilih =
                            provider.kategoriTerpilih?.id == item.id;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(item.nama),
                            avatar: Icon(
                              PemetaIkon.dariNama(item.namaIkon),
                              color: Color(item.nilaiWarna),
                            ),
                            selected: terpilih,
                            onSelected: (_) => provider.setKategori(item),
                          ),
                        );
                      },
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: const Text('Tanggal Transaksi'),
                    subtitle:
                        Text(PemformatTanggal.formatPanjang(provider.tanggal)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _pilihTanggal(provider),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      controller: provider.controllerCatatan,
                      decoration: const InputDecoration(
                        labelText: 'Catatan (opsional)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.note),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    leading: const Icon(Icons.place_outlined),
                    title: const Text('Lokasi Transaksi'),
                    subtitle: Text(
                      provider.infoLokasi ??
                          'Opsional - lampirkan koordinat saat mencatat',
                    ),
                    trailing: provider.lokasi != null
                        ? IconButton(
                            tooltip: 'Hapus lokasi',
                            icon: const Icon(Icons.close),
                            onPressed: () => provider.setLokasi(null),
                          )
                        : const Icon(Icons.my_location),
                    onTap: _sedangMengambilLokasi
                        ? null
                        : () => _ambilLokasi(provider),
                  ),
                  if (_sedangMengambilLokasi)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: LinearProgressIndicator(),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: TombolUtama(
                      label: provider.modeEdit
                          ? 'Simpan Perubahan'
                          : 'Simpan Transaksi',
                      ikon: Icons.save,
                      sedangMemuat: sedangMenyimpan,
                      saatDitekan:
                          sedangMenyimpan ? null : () => _simpan(provider),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        KeypadAngka(
          nonaktif: sedangMenyimpan,
          saatKetik: provider.ketik,
          saatHapus: provider.hapus,
        ),
      ],
    );
  }
}
