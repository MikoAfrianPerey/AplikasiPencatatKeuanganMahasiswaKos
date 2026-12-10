class SisaHari {
  const SisaHari._();

  static int hitung(DateTime sekarang) {
    final akhirBulan = DateTime(sekarang.year, sekarang.month + 1, 0);
    final hariIni = DateTime(sekarang.year, sekarang.month, sekarang.day);
    return akhirBulan.difference(hariIni).inDays + 1;
  }
}
