import 'package:flutter/material.dart';

import '../../../inti/routing/RuteAplikasi.dart';

class LayarShell extends StatefulWidget {
  const LayarShell({super.key});

  @override
  State<LayarShell> createState() => _KeadaanLayarShell();
}

class _KeadaanLayarShell extends State<LayarShell> {
  static const _rute = [
    RuteAplikasi.dashboard,
    RuteAplikasi.riwayatTransaksi,
    RuteAplikasi.laporan,
    RuteAplikasi.pengaturan,
  ];

  String get _aktif =>
      ModalRoute.of(context)?.settings.name ?? RuteAplikasi.dashboard;

  Future<void> _pilih(int indeks) async {
    final tujuan = _rute[indeks];
    if (tujuan == _aktif) return;
    await Navigator.pushReplacementNamed(context, tujuan);
  }

  int get _indeksAktif {
    final indeks = _rute.indexOf(_aktif);
    return indeks < 0 ? 0 : indeks;
  }

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: _indeksAktif,
      onDestinationSelected: _pilih,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Beranda',
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long),
          label: 'Riwayat',
        ),
        NavigationDestination(
          icon: Icon(Icons.bar_chart_outlined),
          selectedIcon: Icon(Icons.bar_chart),
          label: 'Laporan',
        ),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          selectedIcon: Icon(Icons.settings),
          label: 'Pengaturan',
        ),
      ],
    );
  }
}

class ScaffoldNavigasi extends StatelessWidget {
  final Widget child;

  const ScaffoldNavigasi({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final ruteTeratas = ModalRoute.of(context)?.canPop != true;
    return Scaffold(
      body: child,
      bottomNavigationBar: ruteTeratas ? const LayarShell() : null,
    );
  }
}
