# Pertemuan 11 — Git Flow Release, Fix Bug, 200 UT, dan CI/CD

## Ringkasan

Menerapkan alur rilis bercabang (Git Flow) dan mengubah bug backlog (issues #1–#6)
menjadi perbaikan nyata, lengkap dengan 200 unit test hijau dan pipeline CI/CD.

**Struktur branch:**

| Branch | Peran | Status |
|---|---|---|
| `v1.0` | Release OK | rilis stabil |
| `v1.0_dev` | Fix bug / tambah fitur | on running (under testing) |
| `v1.1` | Iterasi berikutnya | siap dikembangkan |

## 1. Issues / Bug (min. 10)

Dibuat 12 issues di GitHub (Pertemuan 10): **6 bug** + **6 fitur** (memenuhi syarat
"minimal 5 bug, selebihnya fitur").

## 2. Branch `v1.0` — Release OK

Titik stabil sebelum perubahan. Dibuat dari `main` (commit `46320f2`).

## 3. Branch `v1.0_dev` — Fix bug (on running)

Keenam bug diperbaiki:

| # | Bug | Perbaikan |
|---|---|---|
| 1 | Saldo dashboard tidak sinkron | verifikasi: refresh lintas layar sudah ada via `.then((_) => _muatData())` |
| 2 | Kelola Kategori tidak berfungsi | layar baru `LayarKelolaKategori` + `RepositoryKategori.buat/perbarui/hapus` |
| 3 | Ambang notifikasi 100% | `ProviderTransaksi.hitungAmbang()` pakai persen (default 80) |
| 4 | Reset data demo tak hapus backend | `hapusSemua()` + endpoint `DELETE /transaksi` tanpa id |
| 5 | Keypad `000` inkonsisten | batasi 12 digit, tombol `000` konsisten |
| 6 | Error sandi ganda | hapus snackbar duplikat, kartu peringatan saja |

## 4. Unit test — 200 hijau

Test ditingkatkan dari 55 menjadi **200** (145 test baru):

- `test/data/` — RepositoryKategori (16), RepositoryTransaksi (13), ModelBudget (9),
  TransaksiModel (5).
- `test/inti/` — DataBeranda (11), LogAplikasi (6), Pemformat (13), StatusData (11),
  Validasi (30).
- `test/provider/` — KeypadTransaksi (13), ProviderAuth (14), ProviderKategori (5).
- `test/widget/` — WidgetUmum (6).

**Hasil:** `flutter test` → `+200: All tests passed!`

### Efek unit test gagal

Ketika satu test gagal:

```
00:00 +0 -1: DEMO: test yang sengaja gagal [E]
  Expected: <3>
    Actual: <2>
Some tests failed.
```

- Exit code non-zero.
- Di CI, job `test` gagal → job `build` dan `deploy` **tidak dijalankan**
  (`needs: test`).
- Artinya: build yang masuk ke `Live` selalu hanya dari kode yang semua test-nya hijau.

## 5. CI/CD — auto build → deploy → Live

**File:** `.github/workflows/ci.yml`

| Job | Aksi |
|---|---|
| `test` | `flutter test` (200 UT) — trigger setiap push/PR ke `v1.0_dev`, `v1.0`, `v1.1` |
| `build` | `flutter build apk --release` — hanya jalan bila `test` sukses |
| `deploy` | menandai rilis siap testing Live — hanya pada branch `v1.0` / `v1.1` |

APK hasil build diunggah sebagai artifact GitHub Actions (`app-release-apk`).

## 6. Branch `v1.1`

Cabang iterasi berikutnya, dibuat dan di-push. Menampung 6 fitur backlog
(issues #7–#12) untuk pengembangan lanjutan.

## Bukti verifikasi

| Bukti | Hasil |
|---|---|
| `flutter analyze` | 0 error, 0 warning |
| `flutter test` | `+200: All tests passed!` |
| Demo test gagal | `Some tests failed` + exit non-zero, blok build |
| Branch | `v1.0`, `v1.0_dev`, `v1.1` ter-push ke origin |
| CI | workflow `ci.yml` terpasang |

## File yang berubah

**Baru:**
- `lib/presentasi/layar/pengaturan/LayarKelolaKategori.dart`
- `lib/provider/ProviderKategori.dart`
- `.github/workflows/ci.yml`
- 16 file test baru (lihat daftar di §4)

**Diubah:**
- `lib/data/repository/RepositoryKategori.dart` (+`buat`/`perbarui`/`hapus`)
- `lib/data/repository/RepositoryKategoriSqlite.dart`
- `lib/data/repository/RepositoryTransaksi.dart` (+`hapusSemua`)
- `lib/data/repository/RepositoryTransaksiApi.dart`
- `lib/data/repository/RepositoryTransaksiSqlite.dart`
- `lib/provider/ProviderPengaturan.dart` (reset hapus transaksi)
- `lib/provider/ProviderTransaksi.dart` (ambang notifikasi + batas digit)
- `lib/app.dart`, `lib/inti/routing/RuteAplikasi.dart` (rute + provider)
- `lib/presentasi/layar/pengaturan/LayarPengaturan.dart`
- `lib/presentasi/layar/profil/LayarProfil.dart`
- `server/api.dart` (DELETE tanpa id)
