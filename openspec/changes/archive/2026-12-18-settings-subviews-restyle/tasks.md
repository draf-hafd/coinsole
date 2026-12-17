## 1. Rute di luar shell

- [x] 1.1 Pindahkan `settingsChildRoutes` ke daftar rute tingkat atas di `app_router.dart` (path tetap) dan hapus dari cabang Settings
- [x] 1.2 Ubah `settings_routes_test` dan `settings_screen_test`: sub-view tampil tanpa bar perintah, tombol kembali kembali ke hub yang masih berbar

## 2. Komponen bersama

- [x] 2.1 Tambah token `AppColors.goldDeep` (`#B8922A`) dan `AppFab` (48x48, radius 4, border goldDeep, ikon plus 20 gelap, semantik `Add`) di `lib/core/widgets/app_fab.dart` + test ukuran, callback, semantik
- [x] 2.2 `AppSubViewScaffold`: hapus parameter `action`, tombol kembali berbingkai 32x32, tambah slot `fab` di kanan bawah (20/24 + inset aman) dan ruang bawah 84 untuk isi; sesuaikan test scaffold
- [x] 2.3 `AppBottomSheetFrame`: tambah `docked`, `trailing`, handle; header `[x]` berbingkai + judul tengah + aksi kanan; `AppButton` mendapat `uppercase` (default true); test varian `docked` dan sheet lain tidak berubah
- [x] 2.4 Hapus `app_add_button.dart` dan `app_add_button_test.dart` setelah tidak ada pemakai (dikerjakan setelah 3.x, 4.x, 5.x)

## 3. Accounts

- [x] 3.1 Daftar Accounts: petunjuk, kartu `ACTIVE · N` (kotak warna 8x8, nama, saldo dari `accountBalancesProvider` atau `--`, handle), kartu `ARCHIVED · N` redup dengan subteks dan `Restore` emas, `No accounts yet`, FAB tambah
- [x] 3.2 Geser kiri memicu alur arsip/hapus yang ada; seret handle menyimpan urutan; `Restore` tetap meminta konfirmasi; pesan hasil tidak berubah
- [x] 3.3 `AccountFormSheet` docked: `NAME` fokus emas, `OPENING BALANCE`, `COLOR` dengan petunjuk, kartu `Savings account`, CTA `Save account`/`Save changes`, tombol hapus merah di header (hasil `deleted` dijalankan layar)
- [x] 3.4 Test layar dan sheet Accounts (daftar, saldo gagal, geser, seret, restore, simpan, hapus dari sheet, validasi nama)

## 4. Categories

- [x] 4.1 `CategoriesScreen`: FAB menggantikan `AppAddButton`, ruang bawah 84, keadaan galat/kosong tetap menampilkan FAB
- [x] 4.2 `CategoryFormSheet` docked: `NAME`, `TYPE` 3 arah dengan tint jenis, `COLOR` swatch 30x30, CTA `Save category`/`Save changes`, hapus di header kecuali kategori sistem
- [x] 4.3 Sesuaikan dan tambah test kategori (FAB, sheet, hapus dari sheet, kategori sistem)

## 5. Salary Periods

- [x] 5.1 `SalaryPeriodsScreen`: FAB menggantikan `AppAddButton`, ruang bawah 84, keadaan kosong/galat tetap menampilkan FAB
- [x] 5.2 `SalaryPeriodFormSheet` docked: `NAME`, `START DATE`/`END DATE` bersisian berikon kalender, `SALARY AMOUNT (OPTIONAL)` dengan label jumlah hari (`· active` emas), CTA `Save period`/`Save changes`, hapus di header
- [x] 5.3 Sesuaikan dan tambah test periode (FAB, sheet, label hari berubah saat tanggal diganti, hapus dari sheet)

## 6. Penutup

- [x] 6.1 Hapus `AppAddButton` dan testnya (2.4); perbarui `CLAUDE.md` (daftar `core/widgets`: `app_fab.dart`, sheet `docked`, rute sub-view di luar shell, token `goldDeep`)
- [x] 6.2 Bandingkan hasil render tiap layar dan sheet dengan `07_settings_flow.png` dan `08_settings_forms.png`, catat selisih yang tersisa; `flutter analyze` dan `flutter test` penuh hijau
- [x] 6.3 Cek manual oleh pengguna di perangkat: tiga sub-view tanpa bar, FAB, enam sheet, geser/seret/restore, tombol kembali (dicentang setelah pengguna mengonfirmasi)
