import 'package:flutter/material.dart';

import '../data/model/Kategori.dart';
import '../data/repository/RepositoryKategori.dart';
import '../inti/state/StatusData.dart';

class ProviderKategori extends ChangeNotifier {
  final RepositoryKategori _repository;

  ProviderKategori(this._repository);

  StatusData<List<Kategori>> _status = const StatusData.loading();

  StatusData<List<Kategori>> get status => _status;

  Future<void> muat() async {
    _status = const StatusData.loading();
    notifyListeners();
    try {
      final daftar = await _repository.ambilSemua();
      _status = StatusData.sukses(daftar);
    } on Exception catch (e) {
      _status = StatusData.dariError(e);
    }
    notifyListeners();
  }

  Future<void> tambah({
    required String nama,
    required String namaIkon,
    required int nilaiWarna,
  }) async {
    await _repository.buat(
      nama: nama,
      namaIkon: namaIkon,
      nilaiWarna: nilaiWarna,
    );
    await muat();
  }

  Future<void> hapus(int id) async {
    await _repository.hapus(id);
    await muat();
  }
}
