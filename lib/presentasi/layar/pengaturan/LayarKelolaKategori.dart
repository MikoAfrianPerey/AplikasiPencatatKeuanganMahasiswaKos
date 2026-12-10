import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/model/Kategori.dart';
import '../../../inti/utils/PemetaIkon.dart';
import '../../../inti/utils/UmpanBalik.dart';
import '../../../provider/ProviderKategori.dart';
import '../../widget/StateKosong.dart';
import '../../widget/TampilanStatus.dart';

class LayarKelolaKategori extends StatefulWidget {
  const LayarKelolaKategori({super.key});

  @override
  State<LayarKelolaKategori> createState() => _KeadaanLayarKelolaKategori();
}

class _KeadaanLayarKelolaKategori extends State<LayarKelolaKategori> {
  static const _ikonPilihan = [
    'restaurant',
    'home',
    'directions_bus',
    'category',
    'shopping_bag',
    'sports_esports',
    'school',
    'wifi',
    'local_hospital',
    'savings',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProviderKategori>().muat();
    });
  }

  Future<void> _tambah(ProviderKategori provider) async {
    final nama = await _dialogNama();
    if (nama == null || nama.isEmpty || !mounted) return;
    await provider.tambah(
      nama: nama,
      namaIkon: _ikonPilihan[0],
      nilaiWarna: Colors.blue.value,
    );
    if (!mounted) return;
    UmpanBalik.sukses(context, 'Kategori "$nama" ditambahkan');
  }

  Future<void> _hapus(ProviderKategori provider, Kategori kategori) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Kategori?'),
        content: Text('Kategori "${kategori.nama}" akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (konfirmasi != true || !mounted) return;
    await provider.hapus(kategori.id);
    if (!mounted) return;
    UmpanBalik.sukses(context, 'Kategori dihapus');
  }

  Future<String?> _dialogNama() {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Kategori'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nama Kategori'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProviderKategori>();

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Kategori')),
      body: TampilanStatus(
        sedangMemuat: provider.status.sedangLoading,
        pesanMemuat: 'Memuat kategori...',
        error: provider.status.pesan,
        judulError: 'Gagal memuat kategori',
        ikonError: Icons.error_outline,
        saatCobaLagi: provider.muat,
        child: _daftar(provider),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _tambah(provider),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _daftar(ProviderKategori provider) {
    final daftar = provider.status.data ?? const <Kategori>[];
    if (daftar.isEmpty) {
      return const StateKosong(
        ikon: Icons.category_outlined,
        judul: 'Belum Ada Kategori',
        pesan: 'Tambahkan kategori untuk mulai mencatat transaksi.',
      );
    }
    return ListView.builder(
      itemCount: daftar.length,
      itemBuilder: (context, index) {
        final kategori = daftar[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: Color(kategori.nilaiWarna).withOpacity(0.15),
            child: Icon(
              PemetaIkon.dariNama(kategori.namaIkon),
              color: Color(kategori.nilaiWarna),
            ),
          ),
          title: Text(kategori.nama),
          subtitle: Text(
            kategori.adalahDefault ? 'Kategori bawaan' : 'Kategori kustom',
          ),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _hapus(provider, kategori),
          ),
        );
      },
    );
  }
}
