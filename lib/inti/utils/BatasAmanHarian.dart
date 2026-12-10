class BatasAmanHarian {
  const BatasAmanHarian._();

  static int? hitung(int sisaSaldo, int sisaHari) {
    if (sisaHari <= 0 || sisaSaldo <= 0) return null;
    final harian = sisaSaldo ~/ sisaHari;
    return harian == 0 ? null : harian;
  }
}
