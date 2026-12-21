# Proposal

## Why

Layar Settings sekarang satu `ListView` panjang (sekitar tiga layar gulir) berisi tiga CRUD sekaligus (periode gaji, kategori, rekening), kartu Backup, dan satu baris Reset PIN, masing-masing dengan tombol besar `Add ...`. File `settings_screen.dart` 765 baris tanpa satu pun test. Desain Deep Obsidian (HANDOFF Flow 07) menggantinya dengan hub ringkas tiga kartu (`DATA`, `BACKUP`, `SECURITY`) yang menautkan ke sub-view. Ini fase 2B-1; fase 2B-2 (desain ulang sub-view Accounts) menyusul sebagai change terpisah.

## What Changes

- Layar Settings menjadi hub: header `Settings` (kanan: `offline`) dan tiga kartu berisi baris-baris ringkas yang dipisah garis tipis, tanpa scroll panjang.
- Kartu `DATA` berisi tiga baris tautan, masing-masing dengan sublabel hidup: `Salary Periods` (periode aktif dan jumlah total), `Categories` (jumlah expense dan income), `Accounts` (jumlah aktif, jumlah arsip, dan deretan kotak warna akun aktif).
- Tiga sub-view baru, masing-masing layar sendiri dengan tombol kembali dan judul: Salary Periods, Categories, Accounts. Isinya dipindahkan **apa adanya** dari bagian lama di Settings (chip, form sheet, reorder, arsip, tombol tambah); desain ulang Accounts adalah 2B-2. Sub-view berada di dalam cabang Settings sehingga bar perintah tetap tampil dan tab Settings tetap aktif.
- Kartu `BACKUP` menjadi kartu ringkas: terhubung -> ikon awan, email, lencana `Synced · <waktu>`, toggle Auto-backup, tombol `Backup Now` dan `Restore` sejajar; belum terhubung -> satu baris `Connect Google Sheets`. Seluruh alur backup/restore/disconnect dan banner keputusan restore tetap sama.
- Kartu `SECURITY`: `Lock App` (hanya tampil bila PIN sudah diatur; memanggil `lock()`), `Auto-lock` (tampil redup dengan teks `Off`, tidak bisa diubah, karena fiturnya baru ada di 2C), dan `Reset PIN` (memakai dialog konfirmasi yang sudah ada).
- Tambah test untuk hub, sublabel, navigasi ke sub-view, dan visibilitas baris `Lock App`/`Auto-lock`; `SettingsScreen` sebelumnya tidak punya test.
- Di luar scope: desain ulang sub-view Accounts (2B-2), fungsi Auto-lock (2C), versi aplikasi di header (`package_info_plus` tidak ditambahkan), perubahan form sheet atau logika CRUD, perubahan skema Drift.

## Capabilities

### New Capabilities
- `settings-hub`: hub Settings (kartu Data, Backup, Security), sublabel ringkasannya, navigasi ke sub-view data, dan aturan baris keamanan.

### Modified Capabilities
<!-- Tidak ada: spec yang ada tidak mengatur layar Settings. -->

## Impact

- Kode: `lib/features/settings/presentation/screens/settings_screen.dart` ditulis ulang; bagian Salary Period, Category, dan Account dipindahkan menjadi layar di feature masing-masing (`salary_period`, `categories`, `accounts`); `lib/features/backup/presentation/screens/widgets/backup_section.dart` diubah kerangkanya; `lib/core/router/app_router.dart` (rute anak di cabang Settings); widget bersama untuk kartu data dan kerangka sub-view di `core/widgets`.
- Test: baru untuk hub dan sub-view; test backup yang ada disesuaikan bila finder berubah.
- Dependensi dan skema database: tidak berubah.
