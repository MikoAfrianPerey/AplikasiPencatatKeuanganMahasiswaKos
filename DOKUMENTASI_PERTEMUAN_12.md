# Pertemuan 12 — Identifikasi Risiko Keamanan

## Ringkasan

Audit risiko pada tiga area: **izin perangkat**, **penyimpanan sensitif**, dan **log**.
Untuk setiap area diidentifikasi fiturnya, pemicu (kapan risiko aktif), serta data atau
akses yang terpapar. Semua temuan merujuk kode aktual DompetKos v1.0.

Skala dampak: **Tinggi** = data pribadi/privat terbuka, **Sedang** = terpapar terbatas
satu perangkat, **Rendah** = hanya terlihat saat debugging.

---

## 1. Izin Perangkat

Aplikasi meminta 6 izin di `android/app/src/main/AndroidManifest.xml`:

| Izin | Fitur | Pemicu | Data/akses terpapar | Dampak |
|---|---|---|---|---|
| `ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION` | Lampirkan lokasi transaksi (`LayananLokasi`) | Pengguna menekan "Lokasi Transaksi" di form Tambah/Edit Transaksi | Koordinat GPS presisi ~1 m (5 desimal), riwayat tempat kebiasaan belanja | **Tinggi** |
| `POST_NOTIFICATIONS` | Pengingat harian & peringatan batas | Onboarding, toggle di Pengaturan, setelah simpan transaksi | Tidak ada data pribadi; hanya status izin | Rendah |
| `SCHEDULE_EXACT_ALARM` | Pengingat harian 21:00 | Saat `jadwalkanPengingatHarian` aktif | Jadwal notifikasi lokal (tidak keluar perangkat) | Rendah |
| `RECEIVE_BOOT_COMPLETED` | Penjadwalan ulang setelah reboot | Perangkat restart | Tidak ada data | Rendah |
| `INTERNET` | Sinkronisasi transaksi ke backend API | Setiap operasi CRUD transaksi | Seluruh data transaksi (jumlah, catatan, koordinat) dikirim via HTTP | **Tinggi** |

### Temuan

**R-01 · Lokasi presisi tinggi (Tinggi)**
`LayananLokasi.ambilLokasi()` memakai `LocationAccuracy.medium` lalu menyimpan
`toStringAsFixed(5)` — sekitar 1,1 m. Tidak ada penyamaran/agregasi. Pemicu: satu
ketukan pada "Lokasi Transaksi". Setelah tersimpan, koordinat ikut terkirim ke backend.

**R-02 · `usesCleartextTraffic="true"` (Tinggi)**
Manifest mengizinkan HTTP polos. Bila `API_BASE_URL` diarahkan ke host non-lokal (atau
Wi-Fi publik memetakan `10.0.2.2`), seluruh transaksi + koordinat dapat disadap
(man-in-the-middle). Pemicu: build dengan base URL non-HTTPS.

**R-03 · Izin lokasi tidak ada penjelasan sebelum diminta (Sedang)**
`requestPermission()` dipanggil langsung saat tombol ditekan, tanpa layar penjelasan
("mengapa perlu"). Ini melanggar praktik transparansi dan berisiko ditolak permanen
(`deniedForever`) — penanganannya hanya mengarahkan ke Pengaturan Android.

---

## 2. Penyimpanan Sensitif

| Fitur | Lokasi penyimpanan | Pemicu | Data terpapar | Dampak |
|---|---|---|---|---|
| Akun (nama, email, hash sandi) | `SharedPreferences` (`auth_nama`, `auth_email`, `auth_sandi`, `auth_masuk`) | Daftar / masuk | Email + hash SHA-256 sandi | **Tinggi** |
| Transaksi | SQLite `transaksi` (kolom `catatan`, `jumlah`, `lokasi`) | Setiap simpan transaksi | Catatan pribadi, nominal, koordinat | **Tinggi** |
| Kategori & periode anggaran | SQLite `kategori`, `periode_budget`, `budget_kategori` | Onboarding | Nominal pemasukan bulanan | Sedang |
| APK build | `dist/DompetKos-v1.0.0-release.apk` (repo Git) | Commit push | Kode + `assets` | Sedang |

### Temuan

**R-04 · Sandi memakai SHA-256 tanpa salt & iterasi (Tinggi)**
`PenyimpananProfilLokal.hash()` = `base64(sha256(sandi))`. Tanpa salt, tanpa iterasi
(PBKDF2/Argon2). Bila file `shared_preferences` diakses (root, backup ADB, atau
perangkat tanpa enkripsi), hash mudah dipecahkan dengan tabel pelangi/GPU. Pemicu:
akses fisik atau backup perangkat.

**R-05 · `SharedPreferences` & SQLite tidak terenkripsi (Tinggi)**
Keduanya tersimpan plaintext di direktori aplikasi. `android:allowBackup` tidak
dinyatakan `false`, sehingga default Android (API 23+) memungkinkan `adb backup`
menarik seluruh DB + prefs bila pengguna mengizinkan. Pemicu: `adb backup` / perangkat
di-root.

**R-06 · APK release ikut masuk Git (Sedang)**
Commit `c951477` menambahkan `dist/DompetKos-v1.0.0-release.apk` (54,85 MB). APK berisi
seluruh kode terkompilasi + aset. Bila repo publik, penyerang dapat menganalisis
struktur internal. GitHub sudah memperingatkan batas 50 MB.

**R-07 · APK unsigned / debug key (Sedang)**
Build rilis belum memakai keystore produksi (belum ada konfigurasi signing di
`android/app/build.gradle`). APK yang disebar tidak dapat diverifikasi asalnya.

---

## 3. Log

| Fitur | Berkas | Pemicu | Data terpapar | Dampak |
|---|---|---|---|---|
| Logging runtime | `lib/inti/utils/LogAplikasi.dart` | Setiap request API, setiap error provider | Path + query URL (memuat `?id=<id transaksi>`), pesan error mentah | Sedang |
| `debugPrint` | `LogAplikasi._tulis` | Build debug saja | Pesan log yang sama | Rendah |
| Log backend | `server/api.dart` `stderr.writeln(error)` | Error server | Stack trace server | Rendah |

### Temuan

**R-08 · URL lengkap dicatat di log (Sedang)**
`RepositoryTransaksiApi._kirim` menulis `LogAplikasi.info('API $method ${uri.path}${uri.query}')`.
Query memuat `id=<id transaksi>` dan pada operasi tertentu parameter lain. Di `logcat`,
log ini terbaca oleh `adb logcat` — bisa diambil lewat kabel USB di perangkat yang
debuggable. Tidak mencakup isi body (jumlah/catatan), tetapi membocorkan pola aktivitas.

**R-09 · Error mentah ikut tampil & tercatat (Sedang)**
`StatusData.dariError` + `pesanException` meneruskan `Exception.toString()` ke UI dan
log (`Simpan profil: Exception: ...`). Pesan internal (mis. path file, status HTTP,
nama host backend) bisa bocor ke pengguna akhir dan ke log.

**R-10 · `error.toString()` lokasi masuk dialog (Rendah)**
`LayananLokasi` baris 60: `'Gagal mengambil lokasi: $error'` — menampilkan detail
exception platform ke snackbar pengguna.

**R-11 · Log tidak dihapus saat rilis (Rendah)**
`developer.log` tetap aktif pada build release (hanya `debugPrint` yang dibungkus
`kDebugMode`). Tidak ada level minimum/redaksi otomatis untuk data sensitif.

---

## Ringkasan Risiko

| ID | Area | Risiko | Dampak |
|---|---|---|---|
| R-01 | Izin | Lokasi presisi tinggi tanpa agregasi | Tinggi |
| R-02 | Izin | Cleartext HTTP (`usesCleartextTraffic`) | Tinggi |
| R-03 | Izin | Tanpa penjelasan sebelum minta izin lokasi | Sedang |
| R-04 | Penyimpanan | SHA-256 tanpa salt/iterasi | Tinggi |
| R-05 | Penyimpanan | Prefs & SQLite plaintext, backup aktif | Tinggi |
| R-06 | Penyimpanan | APK release masuk Git | Sedang |
| R-07 | Penyimpanan | APK unsigned / key debug | Sedang |
| R-08 | Log | URL + query (id transaksi) tercatat | Sedang |
| R-09 | Log | Pesan error mentah ke UI & log | Sedang |
| R-10 | Log | `error.toString()` di snackbar lokasi | Rendah |
| R-11 | Log | Log tidak dibatasi saat rilis | Rendah |

**Jumlah: 11 temuan** — 4 Tinggi, 5 Sedang, 2 Rendah.

## Rekomendasi (rencana iterasi v1.1)

| ID | Rekomendasi |
|---|---|
| R-01 | Bulatkan koordinat ke 3 desimal (±110 m) atau tawarkan opsi tanpa lokasi sebagai default |
| R-02 | Set `usesCleartextTraffic="false"` pada build rilis; izinkan cleartext khusus debug/emulator via `networkSecurityConfig` |
| R-03 | Tambah layar penjelasan izin sebelum `requestPermission()` |
| R-04 | Ganti ke PBKDF2/Argon2 dengan salt per pengguna (pakai `package:cryptography`) |
| R-05 | Aktifkan `android:allowBackup="false"`; pertimbangkan `sqflite_sqlcipher` |
| R-06 | Hapus APK dari repo; distribusikan via GitHub Release / artefak CI |
| R-07 | Konfigurasi `signingConfigs` dengan keystore produksi |
| R-08 | Log hanya `method` + `path`; jangan sertakan query string |
| R-09 | Petakan error ke pesan ramah pengguna; log detail hanya di mode debug |
| R-10 | Ganti `$error` dengan pesan generik |
| R-11 | Bungkus seluruh penulisan log dengan `kDebugMode` atau `kReleaseMode` check |

> **Status v1.1:** R-07 (signing keystore produksi) belum ditutup — butuh keystore
> milik pemilik proyek. Lihat `DOKUMENTASI_FINAL_V1_1.md`.

## Bukti pada kode

| Berkas | Baris | Terkait |
|---|---|---|
| `android/app/src/main/AndroidManifest.xml` | 2–9 | R-02, R-05 |
| `lib/layanan/LayananLokasi.dart` | 25–47, 60 | R-01, R-03, R-10 |
| `lib/data/repository/RepositoryProfil.dart` | `PenyimpananProfilLokal.hash` | R-04 |
| `lib/data/repository/RepositoryProfilLokal.dart` | 12–49 | R-04, R-05 |
| `lib/data/database/BantuanDatabase.dart` | 65–119 | R-05 |
| `lib/data/repository/RepositoryTransaksiApi.dart` | `_kirim` | R-02, R-08 |
| `lib/inti/utils/LogAplikasi.dart` | 16–30 | R-09, R-11 |
| `lib/inti/state/StatusData.dart` | `pesanException` | R-09 |
