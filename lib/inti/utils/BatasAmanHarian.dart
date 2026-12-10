class BatasAmanHarian {
  const BatasAmanHarian._();

  static int? hitung(int sisaSaldo, int sisaHari) {
    if (sisaHari <= 0 || sisaSaldo <= 0) return null;
    return sisaSaldo ~/ sisaHari;
  }
}
