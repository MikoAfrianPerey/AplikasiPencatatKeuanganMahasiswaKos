# CLAUDE.md — DompetKos

Panduan permanen untuk bekerja di repositori ini. Baca sebelum mengubah kode.

---

## 1. Identitas proyek

| Item | Nilai |
|---|---|
| Nama | **DompetKos** (aplikasi pencatat keuangan mahasiswa kos) |
| Repo | `https://github.com/MikoAfrianPerey/AplikasiPencatatKeuanganMahasiswaKos` |
| Lokasi lokal | `C:\Users\mikoa\OneDrive\Documents\dompet_kos` |
| Platform | Android (mobile saja) — **bukan web**, meski folder `web/`/`windows/` ada |
| Stack | Flutter + Dart 3, Provider, sqflite, shared_preferences, fl_chart, intl |
| Flutter SDK | `C:\src\flutter` (`flutter`/`dart` sudah ada di PATH) |
| Konteks | Proyek mata kuliah, dikerjakan per **pertemuan (P3–P12)** dengan dokumentasi terpisah per pertemuan |

Tujuan aplikasi: mahasiswa mencatat pemasukan/pengeluaran harian, memantau sisa saldo
per kategori, dan menerima notifikasi lokal saat kategori mendekati batas.

---

## 2. Aturan coding (WAJIB)

Diambil dari `architecture.md` (DOK Pertemuan 2) yang menjadi kontrak proyek:

- **Tanpa komentar** di kode kecuali benar-benar perlu.
- **PascalCase** untuk class, enum, model, nama Widget.
- **camelCase** untuk variabel lokal, fungsi, properti model.
- **snake_case** untuk nama file dan kolom SQLite.
- **Maksimal 120 karakter per baris.**
- Semua label, tombol, pesan, dan validasi berbahasa **Indonesia**.
- Mata uang: `Rp 1.500.000` via `intl` locale `id_ID`. **Uang selalu `int`, tidak pernah floating point.**
- Material 3, tema terang/gelap mengikuti sistem.
- Warna progress bar: `<60%` hijau, `60–85%` oranye, `>85%` merah (`inti/konstanta/WarnaBatas.dart`).
- **Jangan hardcode nama kategori di Widget** — selalu ambil dari repository.
- Setiap penghapusan wajib dialog konfirmasi.
- Setiap daftar kosong wajib punya state kosong (widget `StateKosong`).
- Jika ada interaksi yang memakan waktu, wajib ada feedback (loading / snackbar via
  `UmpanBalik`) — jangan biarkan UI diam.

### Aturan layer (ditegakkan di review)

```
presentasi  →  hanya boleh bergantung pada provider + inti
provider    →  hanya boleh bergantung pada data/repository + layanan
data/repository → satu-satunya layer yang menyentuh BantuanDatabase
data/model  →  wajib implementasi keMap() / dariMap() untuk serialisasi
```

- Perhitungan bisnis (saldo tersisa, persentase terpakai) **tidak boleh** ada di Widget.
- Widget **tidak boleh** query SQLite langsung.
- Model wajib memvalidasi tipe di `dariMap()` dan melempar `FormatException` bila data rusak
  (lihat `Transaksi.dariMap` — jangan dilonggarkan tanpa alasan).

### Konvensi tambahan yang terbentuk

- Status UI standar memakai `StatusData<T>` (`inti/state/StatusData.dart`) dengan 5 status:
  `initial`, `loading`, `sukses`, `kosong`, `error`. Jangan buat enum status baru per layar.
- Error yang dilempar repository berupa `Exception` dengan pesan bahasa Indonesia;
  `pesanException()` membuang prefix `Exception: `.
- Logging wajib memakai `LogAplikasi` (bukan `print`): level `debug/info/peringatan/error`,
  tag `DompetKos`, terlihat di `logcat`.
- Validasi murni (tanpa BuildContext) ditaruh di `inti/validasi/` supaya bisa di-unit-test.

---

## 3. Arsitektur aktual

```
lib/
  main.dart                  entry (initializeDateFormatting id_ID → runApp)
  app.dart                   MultiProvider + MaterialApp (semua wiring dependency)
  inti/
    routing/RuteAplikasi.dart 11 named route (gerbang, masuk, onboarding, dashboard,
                              tambah/edit transaksi, riwayat, laporan, pengaturan,
                              profil, kelola-kategori)
    state/StatusData.dart     5-state UI wrapper
    validasi/                 ProfilValidasi, ValidasiAngka
    utils/                    LogAplikasi, PemformatMataUang, PemformatTanggal,
                              DataBeranda, PemetaIkon, TataLetak, UmpanBalik
    konstanta/WarnaBatas.dart
    tema/Tema.dart
  data/
    database/BantuanDatabase.dart   singleton, skema v2 + migrasi (kolom `lokasi`)
    model/                    Transaksi, Kategori, PeriodeBudget, BudgetKategori
    repository/               abstrak + implementasi:
                                RepositoryKategoriSqlite
                                RepositoryPeriodeBudgetSqlite
                                RepositoryTransaksiApi   ← dipakai app.dart
                                RepositoryTransaksiSqlite ← dipakai test/persistence
                                RepositoryProfilLokal
  layanan/                    LayananAuth, LayananNotifikasi, LayananLokasi
  provider/                   ProviderAuth, ProviderOnboarding, ProviderTransaksi,
                              ProviderPengaturan, ProviderProfil, ProviderKategori
  presentasi/
    layar/                    auth (Gerbang, Masuk), onboarding, dashboard,
                              transaksi (Tambah, Riwayat), laporan, pengaturan
                              (+ KelolaKategori), profil
    widget/                   TombolUtama, BidangTeks, FormulirProfil, KartuSaldo,
                              KartuPeringatan, ItemKategori, ItemTransaksi,
                              KeypadAngka, StateKosong, TampilanStatus
server/
  api.dart                    REST Dart murni, port 8080, file JSON sebagai storage
  data/transaksi.json         penyimpanan server
test/                         ~200 test (lihat bagian 5)
```

### Alur data runtime

```
Widget → Provider (ChangeNotifier) → Repository → (SQLite | HTTP API | SharedPreferences)
```

- Transaksi runtime: **API** (`RepositoryTransaksiApi`, base URL dari
  `--dart-define=API_BASE_URL`, default `http://10.0.2.2:8080`).
  SQLite tetap dipakai untuk kategori, periode budget, dan persistence test.
- Auth & profil: lokal via `SharedPreferences` (kunci `auth_nama`, `auth_email`,
  `auth_sandi`, `auth_masuk`). Sandi disimpan `base64(sha256(sandi))`.
- Notifikasi: `flutter_local_notifications` (tanpa Firebase/push).
- Lokasi: `geolocator`, disimpan `toStringAsFixed(5)` di kolom `transaksi.lokasi`.

### Backend lokal

```bash
dart run server/api.dart                      # terminal 1
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080   # terminal 2
```
Endpoint hanya `GET/POST/PUT/DELETE /transaksi` (+ `?id=`), CORS `*`, body JSON tervalidasi
di `_valid()`.

---

## 4. Skema database (SQLite v2)

`kategori`, `periode_budget`, `budget_kategori`, `transaksi`. Foreign key aktif
(`PRAGMA foreign_keys = ON`).

Aturan yang harus tetap dijaga:
- Hanya **satu** `periode_budget.aktif_sekarang = true` pada satu waktu.
- `(id_periode_budget, id_kategori)` unik di `budget_kategori`.
- Hapus kategori **diblokir** bila masih dirujuk transaksi → tawarkan nonaktifkan.
- `peringatan_sudah_dikirim` di-reset saat `jumlah_batas` berubah / periode baru.
- 4 kategori default saat peluncuran: **Makan, Kos, Transport, Lain-lain**.
- Migrasi harus ditambahkan di `_migrasi()` dan versi dinaikkan — jangan ubah `_buatTabel`
  tanpa migrasi.

---

## 5. Status fitur per pertemuan

| P | Deliverable | Status | Dokumen |
|---|---|---|---|
| 2 | DOK arsitektur | selesai | `architecture.md` |
| 3 | Kerangka UI + routing, 6 widget reusable, tema, format id_ID | selesai | README |
| 4 | State management (Provider), form + validasi, 6 kondisi UI | selesai | `DOKUMENTASI_PERTEMUAN_4.md` |
| 5 | SQLite + CRUD transaksi + persistence test | selesai | `DOKUMENTASI_PERTEMUAN_5.md` |
| 6 | Vertical slice API transaksi + unit test API | selesai | `DOKUMENTASI_PERTEMUAN_6.md` |
| 7 | MVP: auth lokal, notifikasi, lokasi | selesai | `DOKUMENTASI_PERTEMUAN_7.md` |
| 8 | Layout adaptif (≥720px), keyboard-safe, accessibility, feedback aksi | selesai | `DOKUMENTASI_PERTEMUAN_8.md` |
| 9 | Fitur Profil + refactor anti-duplikasi | selesai | `DOKUMENTASI_PERTEMUAN_9.md` |
| 10 | Logging runtime, APK, 12 issues GitHub | selesai | `DOKUMENTASI_PERTEMUAN_10.md` |
| 11 | Git Flow (v1.0/v1.0_dev/v1.1), 200 UT hijau, CI/CD | selesai | `DOKUMENTASI_PERTEMUAN_11.md` |
| 12 | Identifikasi risiko (izin, penyimpanan, log) | selesai | `DOKUMENTASI_PERTEMUAN_12.md` |

### Rincian fitur yang sudah jadi
- Onboarding (input pemasukan + batas kategori + izin notifikasi).
- Dashboard: kartu saldo, progress per kategori, 5 transaksi terbaru, sisa hari.
- Tambah/Edit transaksi: keypad angka (maks 12 digit, tombol `000`), kategori, tanggal,
  catatan, lampiran lokasi opsional.
- Riwayat: filter kategori, grup per tanggal, swipe-delete + konfirmasi.
- Laporan: tab mingguan/bulanan, pie + bar chart `fl_chart`.
- Pengaturan: batas kategori, kelola kategori, ambang notifikasi, pengingat 21:00,
  reset data.
- Auth: daftar/masuk/keluar lokal, gerbang routing.
- Profil: ubah nama/email, ubah sandi dengan validasi terpisah (`ProfilValidasi`).

---

## 6. Testing & CI

- Target **200 test hijau** (klaim P11). Test tersebar di `test/data`, `test/inti`,
  `test/provider`, `test/layar`, `test/widget`, `test/persistence`, `test/layanan`.
- Jalankan: `flutter test`. Jangan menambah test yang mengandalkan emulator/perangkat.
- Test SQLite memakai `sqflite_common_ffi` + `BantuanDatabase(customPath: ...)` → file DB
  sementara, jangan sentuh DB asli.
- Test widget memakai helper `test/pembantu/AplikasiTest.dart`.
- CI: `.github/workflows/ci.yml` — job `test` → `build` (`flutter build apk --release`)
  → `deploy` (hanya branch `v1.0`/`v1.1`). **Build tidak boleh jalan bila test gagal.**

### Git Flow
- `main` — riwayat utama.
- `v1.0` — Release OK (stabil, jangan commit fitur di sini).
- `v1.0_dev` — **branch kerja aktif** (fix bug / fitur baru, under testing).
- `v1.1` — iterasi berikutnya.
- Commit message berbahasa Indonesia, format `Pertemuan N: <ringkasan>` atau
  `v1.0_dev: <ringkasan>`. Push ke `origin` setelah pekerjaan selesai, dan **jangan**
  commit `build/`, `.dart_tool/`, atau artefak besar lain (lihat risiko R-06).

---

## 7. Status saat ini & masalah terbuka

**Branch aktif:** `v1.0_dev` · commit terakhir `92d4903` · working tree bersih.

Pekerjaan terakhir: **Pertemuan 12 — identifikasi risiko keamanan**. Hasil audit
(11 temuan, terdokumentasi di `DOKUMENTASI_PERTEMUAN_12.md`) dan **belum diperbaiki**:

| Kode | Risiko | Prioritas |
|---|---|---|
| R-01 | Lokasi presisi ~1 m tanpa penyamaran | Tinggi |
| R-02 | `usesCleartextTraffic="true"` → transaksi + koordinat bisa disadap | **Tinggi — putuskan segera** |
| R-03 | Izin lokasi diminta tanpa layar penjelasan | Sedang |
| R-04 | Sandi SHA-256 tanpa salt/iterasi | Tinggi |
| R-05 | SharedPreferences & SQLite plaintext, `allowBackup` aktif | Tinggi |
| R-06 | APK 54,85 MB ikut ter-commit di Git | **Sedang — pindah ke GitHub Release** |
| R-07 | APK unsigned | Sedang |
| R-08 | URL + query parameter tercatat di log | Rendah |
| R-09 | Error mentah (stack trace) bocor ke log rilis | Rendah |
| R-10 | `toString()` exception tampil di snackbar | Rendah |
| R-11 | Log aktif di build rilis | Rendah |

**Arah perbaikan berikutnya (v1.1):** matikan cleartext di build rilis, PBKDF2/Argon2
untuk sandi, `allowBackup=false`, keluarkan APK dari repo, matikan log di release mode.

**12 issues GitHub** (6 bug + 6 fitur) sudah dibuat tahun P10; keenam bug sudah diperbaiki
di `v1.0_dev` (lihat `DOKUMENTASI_PERTEMUAN_11.md`).

### Catatan deviasi DOK yang disengaja
DOK P2 menyatakan "jangan tambahkan autentikasi di versi pertama" dan "tidak ada server".
Pertemuan 6–7 menambahkan API backend dan auth lokal karena tuntutan tugas. Jangan
"membersihkan" ini — itu bagian dari deliverable mata kuliah.

---

## 8. Cara kerja yang diharapkan

- Jawab dan tulis dokumentasi dalam **bahasa Indonesia**.
- Sebelum mengubah fitur, baca `architecture.md` dan dokumentasi pertemuan terkait.
- Dokumentasi pertemuan baru: file `DOKUMENTASI_PERTEMUAN_<N>.md` di root, judul
  `# Pertemuan N — <tema>`, lalu tambahkan baris di `README.md` bagian
  "Status Implementasi".
- Setelah menyelesaikan satu pertemuan: jalankan `flutter test`, lalu commit + push.
- Jangan membuat file dokumentasi/history sementara di root repo — hanya doc pertemuan
  dan source code.
- Shell di mesin ini adalah Git Bash di Windows; path dengan spasi bisa bermasalah pada
  perintah cmd/PowerShell — gunakan path relatif atau parameter working directory.
- Emulator Android untuk demo: Medium Phone (API 37). Backend harus dijalankan terpisah.
