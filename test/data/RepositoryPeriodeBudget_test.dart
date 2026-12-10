import 'package:dompet_kos/data/repository/RepositoryPeriodeBudget.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tutupPeriode membuat periode aktif hilang', () async {
    final repo = RepositoryPeriodeBudgetMock(jeda: Duration.zero);
    await repo.buatPeriode(totalPemasukan: 1000000, batasKategori: {1: 500000});
    expect(await repo.ambilPeriodeAktif(), isNotNull);

    await repo.tutupPeriode();
    expect(await repo.ambilPeriodeAktif(), isNull);
  });
}
