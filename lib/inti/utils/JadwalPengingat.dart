class JadwalPengingat {
  const JadwalPengingat._();

  static DateTime berikutnya(DateTime sekarang, int jam, int menit) {
    var jadwal =
        DateTime(sekarang.year, sekarang.month, sekarang.day, jam, menit);
    if (!jadwal.isAfter(sekarang)) {
      jadwal = jadwal.add(const Duration(days: 1));
    }
    return jadwal;
  }
}
