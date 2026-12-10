import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/repository/RepositoryKategori.dart';
import '../data/repository/RepositoryTransaksi.dart';
import '../layanan/LayananNotifikasi.dart';

class ProviderPengaturan extends ChangeNotifier {
  final RepositoryKategori _repositoryKategori;
  final RepositoryTransaksi _repositoryTransaksi;
  final LayananNotifikasi _notifikasi;
  double _ambangNotifikasi = 80;
  bool _pengingatHarian = true;
  bool _simulasiError = false;
  bool _izinNotifikasi = false;
  bool _sedangMengaturNotifikasi = false;
  int _jamPengingat = 21;
  int _menitPengingat = 0;

  ProviderPengaturan(
    this._repositoryKategori,
    this._repositoryTransaksi,
    this._notifikasi,
  );

  double get ambangNotifikasi => _ambangNotifikasi;
  bool get pengingatHarian => _pengingatHarian;
  bool get simulasiError => _simulasiError;
  bool get izinNotifikasi => _izinNotifikasi;
  bool get sedangMengaturNotifikasi => _sedangMengaturNotifikasi;
  int get jamPengingat => _jamPengingat;
  int get menitPengingat => _menitPengingat;

  String get labelPengingat => '${_jamPengingat.toString().padLeft(2, '0')}:'
      '${_menitPengingat.toString().padLeft(2, '0')}';

  static const _kunciJam = 'pengingat_jam';
  static const _kunciMenit = 'pengingat_menit';

  Future<void> muatJamPengingat() async {
    final prefs = await SharedPreferences.getInstance();
    _jamPengingat = prefs.getInt(_kunciJam) ?? _jamPengingat;
    _menitPengingat = prefs.getInt(_kunciMenit) ?? _menitPengingat;
    notifyListeners();
  }

  Future<void> _simpanJam() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kunciJam, _jamPengingat);
    await prefs.setInt(_kunciMenit, _menitPengingat);
  }

  Future<bool> setJamPengingat(int jam, int menit) async {
    _jamPengingat = jam;
    _menitPengingat = menit;
    if (!_izinNotifikasi) {
      _izinNotifikasi = await _notifikasi.mintaIzin();
    }
    if (_izinNotifikasi && _pengingatHarian) {
      await _notifikasi.jadwalkanPengingatHarian(
        aktif: true,
        jam: jam,
        menit: menit,
      );
    }
    await _simpanJam();
    notifyListeners();
    return _izinNotifikasi;
  }

  Future<void> periksaIzinNotifikasi() async {
    _izinNotifikasi = await _notifikasi.inisialisasi();
    notifyListeners();
  }

  Future<bool> mintaIzinNotifikasi() async {
    _izinNotifikasi = await _notifikasi.mintaIzin();
    notifyListeners();
    return _izinNotifikasi;
  }

  void setAmbangNotifikasi(double nilai) {
    _ambangNotifikasi = nilai;
    notifyListeners();
  }

  Future<void> setPengingatHarian(bool nilai) async {
    _sedangMengaturNotifikasi = true;
    notifyListeners();
    if (!_izinNotifikasi) {
      _izinNotifikasi = await _notifikasi.mintaIzin();
    }
    if (_izinNotifikasi) {
      await _notifikasi.jadwalkanPengingatHarian(
        aktif: nilai,
        jam: _jamPengingat,
        menit: _menitPengingat,
      );
      _pengingatHarian = nilai;
    }
    _sedangMengaturNotifikasi = false;
    notifyListeners();
  }

  Future<void> kirimUjiNotifikasi() async {
    if (!_izinNotifikasi) {
      _izinNotifikasi = await _notifikasi.mintaIzin();
      notifyListeners();
    }
    if (_izinNotifikasi) {
      await _notifikasi.kirimPeringatanBatas('makan');
    }
  }

  void setSimulasiError(bool nilai) {
    _simulasiError = nilai;
    if (nilai) {
      _repositoryKategori.aktifkanModeError();
    } else {
      _repositoryKategori.nonaktifkanModeError();
    }
    notifyListeners();
  }

  Future<void> resetDataDemo() async {
    await _repositoryKategori.reset();
    await _repositoryTransaksi.hapusSemua();
    _simulasiError = false;
    notifyListeners();
  }
}
