import 'package:flutter/material.dart';

import '../../inti/konstanta/WarnaBatas.dart';
import '../../inti/utils/BatasAmanHarian.dart';
import '../../inti/utils/PemformatMataUang.dart';

class KartuSaldo extends StatelessWidget {
  final int sisaSaldo;
  final int totalPemasukan;
  final int totalPengeluaran;
  final int sisaHari;
  final String? labelPeriode;
  final String? tanggalAkhirPeriode;
  final VoidCallback? saatBuatPeriode;

  const KartuSaldo({
    super.key,
    required this.sisaSaldo,
    required this.totalPemasukan,
    required this.totalPengeluaran,
    required this.sisaHari,
    this.labelPeriode,
    this.tanggalAkhirPeriode,
    this.saatBuatPeriode,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme;
    final batasHarian = BatasAmanHarian.hitung(sisaSaldo, sisaHari);

    double persenTerpakai =
        totalPemasukan == 0 ? 0 : (totalPengeluaran / totalPemasukan) * 100;

    return Semantics(
      container: true,
      label: 'Saldo ${PemformatMataUang.format(sisaSaldo)}',
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                warna.primaryContainer,
                warna.surfaceContainerLowest,
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        labelPeriode == null
                            ? 'Sisa Saldo Bulan Ini'
                            : 'Sisa Saldo — $labelPeriode',
                        style: tema.textTheme.titleSmall?.copyWith(
                          color: warna.onSurfaceVariant,
                        ),
                      ),
                    ),
                    if (batasHarian != null)
                      _Lencana(
                        ikon: Icons.shield_moon_outlined,
                        label: 'Batas aman harian',
                        nilai: PemformatMataUang.format(batasHarian),
                        warna: warna,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    PemformatMataUang.format(sisaSaldo),
                    style: tema.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: warna.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: persenTerpakai),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutCubic,
                    builder: (context, nilai, _) => Semantics(
                      label:
                          'Pemakaian anggaran ${nilai.toStringAsFixed(0)} persen',
                      child: LinearProgressIndicator(
                        value: (nilai / 100).clamp(0.0, 1.0),
                        minHeight: 10,
                        backgroundColor: warna.surfaceContainerHighest,
                        color: WarnaBatas.berdasarkanPersen(nilai),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _InfoRingkas(
                      judul: 'Pemasukan',
                      nilai: PemformatMataUang.format(totalPemasukan),
                      warna: Colors.green,
                    ),
                    _InfoRingkas(
                      judul: 'Pengeluaran',
                      nilai: PemformatMataUang.format(totalPengeluaran),
                      warna: Colors.red,
                    ),
                    _InfoRingkas(
                      judul: 'Sisa Hari',
                      nilai: '$sisaHari hari',
                      warna: warna.primary,
                    ),
                  ],
                ),
                if (saatBuatPeriode != null) ...[
                  const SizedBox(height: 16),
                  FilledButton.tonalIcon(
                    onPressed: saatBuatPeriode,
                    icon: const Icon(Icons.event_available),
                    label: const Text('Buat Periode Baru'),
                  ),
                ] else if (tanggalAkhirPeriode != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Periode berakhir ${tanggalAkhirPeriode!}',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: warna.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Lencana extends StatelessWidget {
  final IconData ikon;
  final String label;
  final String nilai;
  final ColorScheme warna;

  const _Lencana({
    required this.ikon,
    required this.label,
    required this.nilai,
    required this.warna,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Semantics(
      label: '$label $nilai',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: warna.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 16, color: warna.primary),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: tema.textTheme.labelSmall?.copyWith(
                    color: warna.onSurfaceVariant,
                  ),
                ),
                Text(
                  nilai,
                  style: tema.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: warna.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRingkas extends StatelessWidget {
  final String judul;
  final String nilai;
  final Color warna;

  const _InfoRingkas({
    required this.judul,
    required this.nilai,
    required this.warna,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          judul,
          style: tema.textTheme.labelSmall?.copyWith(
            color: tema.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            nilai,
            style: tema.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: warna,
            ),
          ),
        ),
      ],
    );
  }
}
