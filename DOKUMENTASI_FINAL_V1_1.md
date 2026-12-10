# DompetKos v1.1 — Dokumentasi Final

**Tanggal rilis:** 2026-12-10
**Rentang:** `v1.0_dev` → `v1.1`
**Acuan:** plan `docs/superpowers/plans/2026-12-10-v1.1-hardening.md`,
spec `docs/superpowers/specs/2026-12-10-v1.1-hardening-design.md`

## 1. Ringkasan

v1.1 menutup audit keamanan Pertemuan 12 (R-01…R-11) dan mengerjakan empat issue
fitur yang belum tersentuh (#8–#11). Tidak ada dependensi baru. Semua perilaku baru
diuji lewat test unit murni di `lib/inti/`, sehingga tidak butuh emulator.

## 2. Penutupan risiko R-01…R-11

| ID | Risiko | Status | Bukti |
|---|---|---|---|
| R-01 | Lokasi presisi ~1 m | **Tertutup** | Koordinat dibulatkan 3 desimal (±110 m) — `LayananLokasi.formatKoordinat` |
| R-02 | Cleartext HTTP global | **Tertutup** | `network_security_config.xml`: cleartext hanya `10.0.2.2`/`localhost`/`127.0.0.1`; debug izinkan semua |
| R-03 | Izin tanpa penjelasan | **Tertutup** | `DialogPenjelasanIzin` sebelum izin lokasi, izin notifikasi via Pengaturan, dan pemilih jam pengingat. Izin dari onboarding masih langsung (setelah periode disimpan) — dicatat sebagai sisa |
| R-04 | SHA-256 tanpa salt | **Tertutup** | `SandiHash` PBKDF2-HMAC-SHA256, 100.000 iterasi, salt 16 byte; migrasi otomatis saat login |
| R-05 | Backup aktif, prefs plaintext | **Sebagian** | `allowBackup=false` + `data_extraction_rules.xml` menutup backup & transfer; enkripsi prefs/SQLite **ditunda** (butuh `sqflite_sqlcipher`, di luar lingkup) |
| R-06 | APK 54,85 MB di Git | **Tertutup** | `git rm --cached dist`, `.gitignore` abaikan `dist/` dan `*.apk` |
| R-07 | APK unsigned | **Ditunda** | Butuh keystore produksi milik pemilik proyek — tidak bisa diotomasi. Lihat `DOKUMENTASI_PERTEMUAN_12.md` catatan status v1.1 |
| R-08 | Query string di log | **Tertutup** | `LogAplikasi.ringkasPermintaan` hanya `API <method> <path>` |
| R-09 | Stack trace bocor di rilis | **Tertutup** | `LogAplikasi.bolehTulis` menahan debug/info di rilis; detail error hanya saat non-rilis |
| R-10 | `toString()` exception di snackbar | **Tertutup** | Snackbar lokasi & hapus transaksi memakai pesan tetap |
| R-11 | Log aktif di rilis | **Tertutup** | Gerbang `kReleaseMode` di `_tulis` |

## 3. Fitur #8–#11

| Issue | Fitur | Kode utama |
|---|---|---|
| #8 | Filter rentang tanggal riwayat | `lib/inti/utils/FilterTransaksi.dart`, `lib/presentasi/layar/transaksi/LayarRiwayatTransaksi.dart` |
| #9 | Tutup periode + saldo per periode | `lib/inti/utils/DataBeranda.dart` (`denganRentang`, `kosong`), `RepositoryPeriodeBudget.tutupPeriode`, `lib/presentasi/layar/dashboard/LayarDashboard.dart`, `lib/presentasi/layar/pengaturan/LayarPengaturan.dart` |
| #10 | Jam pengingat harian dapat diatur | `lib/inti/utils/JadwalPengingat.dart`, `lib/layanan/LayananNotifikasi.dart`, `lib/provider/ProviderPengaturan.dart`, `LayarPengaturan.dart` |
| #11 | Ekspor laporan ke CSV | `lib/inti/utils/EksporCsv.dart`, `lib/inti/utils/PenyimpanLaporan.dart`, `lib/presentasi/layar/laporan/LayarLaporan.dart` |

## 4. Perubahan perilaku yang perlu diketahui pengguna

- **Saldo dashboard kini per periode aktif.** Transaksi di luar rentang periode tidak
  ikut dijumlahkan. Setelah "Tutup Periode Anggaran" dari Pengaturan, dashboard
  menampilkan nol sampai periode baru dibuat. Transaksi lama tetap ada di riwayat.
- **Koordinat lokasi dibulatkan ke ±110 meter** (3 desimal), bukan ~1 meter sebelumnya.
- **Dialog penjelasan izin** muncul sebelum aplikasi meminta izin lokasi atau
  notifikasi. Pengguna dapat menolak tanpa kehilangan fungsi lain.
- **Izinkan Notifikasi di onboarding kini benar-benar meminta izin** sistem setelah
  periode disimpan; sebelumnya hanya mengubah flag di memori. Ini perbaikan tambahan
  di luar daftar R-01…R-11 yang ditemukan saat mengerjakan Task 6.
- **Riwayat** punya tombol "Filter Tanggal" dan teks state kosong yang menyebut filter.
- **Laporan** punya tombol unduh di AppBar untuk menyimpan CSV ke folder
  dokumen eksternal aplikasi (mundur ke folder dokumen aplikasi bila tidak ada).
- **Dashboard menampilkan state error** (bukan saldo palsu nol) saat backend tidak
  terjangkau, dan memuat ulang otomatis setelah kembali dari Pengaturan.

## 5. Pemolesan UI/UX akhir

| Area | Perubahan | Berkas |
|---|---|---|
| Tema | Permukaan `#F8FAFC` (terang) / `#0F172A` (gelap), kartu radius 20 tanpa bayangan, aksen teal/emerald, angka tabular pada semua gaya teks | `lib/inti/tema/Tema.dart` |
| Kartu saldo | Gradien halus, lencana **Batas aman harian** (`sisaSaldo ~/ sisaHari`), tanggal berakhir periode, tombol **Buat Periode Baru** saat periode ditutup | `lib/presentasi/widget/KartuSaldo.dart`, `lib/inti/utils/BatasAmanHarian.dart` |
| Navigasi | `NavigationBar` 4 tab (Beranda/Riwayat/Laporan/Pengaturan); otomatis disembunyikan pada layar yang dibuka lewat `pushNamed` agar tidak tampil ganda | `lib/presentasi/layar/shell/LayarShell.dart` |
| Micro-interactions | Getar ringan pada keypad, animasi progress kategori dan kartu saldo, fade+slide pada tab laporan | `KeypadAngka.dart`, `ItemKategori.dart`, `LayarLaporan.dart` |
| Pencarian riwayat | Kotak cari catatan yang bekerja bersama filter kategori dan rentang tanggal | `lib/inti/utils/FilterTransaksi.dart` (`cari`), `LayarRiwayatTransaksi.dart` |
| Perbaikan navigasi | Onboarding yang dibuka dari Pengaturan/Dashboard kembali ke layar asal (dulu mengganti seluruh stack); Pengaturan memuat ulang batas setelah periode diperbarui | `LayarOnboarding.dart`, `LayarPengaturan.dart`, `LayarDashboard.dart` |

## 6. Hasil verifikasi

Dijalankan pada `2026-12-11`, Dart/Flutter sesuai CI (Flutter 3.24.0):

| Perintah | Hasil |
|---|---|
| `dart format lib test` | 107 file, 0 berubah |
| `flutter analyze` | 143 issue, **0 error, 0 warning** — seluruhnya `info` pre-existing (`file_names`, `avoid_relative_lib_imports`, `withOpacity` deprecated, `prefer_const`) |
| `flutter test` | **+275 All tests passed** (baseline v1.0_dev: +200) |

## 7. Langkah merge

```bash
git checkout v1.1
git merge --no-ff v1.0_dev -m "Rilis v1.1: pengerasan keamanan + fitur #8-#11"
git push origin v1.1
git checkout main
git merge --no-ff v1.1 -m "Rilis v1.1"
git push origin main
git checkout v1.0_dev
```

Langkah merge **belum dijalankan** — menunggu konfirmasi pemilik proyek.
