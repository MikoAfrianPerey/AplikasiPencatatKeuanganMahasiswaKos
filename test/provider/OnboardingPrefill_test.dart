import 'package:dompet_kos/data/repository/RepositoryKategori.dart';
import 'package:dompet_kos/data/repository/RepositoryPeriodeBudget.dart';
import 'package:dompet_kos/provider/ProviderOnboarding.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tanpa periode aktif, batas kategori mulai dari 0', () async {
    final kategori = RepositoryKategoriMock(jeda: Duration.zero);
    kategori.isiKategoriDefault();
    final periode = RepositoryPeriodeBudgetMock(jeda: Duration.zero);

    final provider = ProviderOnboarding(kategori, periode);
    await provider.muatKategori();

    final idPertama = provider.kategori!.first.id;
    expect(provider.controllerBatas[idPertama]!.text, '0');
  });

  test('dengan periode aktif, pemasukan dan batas terisi nilai lama', () async {
    final kategori = RepositoryKategoriMock(jeda: Duration.zero);
    kategori.isiKategoriDefault();
    final periode = RepositoryPeriodeBudgetMock(jeda: Duration.zero);
    await periode.buatPeriode(
      totalPemasukan: 1500000,
      batasKategori: {1: 500000, 2: 400000},
    );

    final provider = ProviderOnboarding(kategori, periode);
    await provider.muatKategori();

    expect(provider.controllerPemasukan.text, '1500000');
    expect(provider.controllerBatas[1]!.text, '500000');
    expect(provider.controllerBatas[2]!.text, '400000');
  });

  test('kategori yang belum punya batas tetap mulai dari 0', () async {
    final kategori = RepositoryKategoriMock(jeda: Duration.zero);
    kategori.isiKategoriDefault();
    final periode = RepositoryPeriodeBudgetMock(jeda: Duration.zero);
    await periode.buatPeriode(
      totalPemasukan: 1500000,
      batasKategori: {1: 500000},
    );

    final provider = ProviderOnboarding(kategori, periode);
    await provider.muatKategori();

    expect(provider.controllerBatas[1]!.text, '500000');
    expect(provider.controllerBatas[2]!.text, '0');
  });
}
