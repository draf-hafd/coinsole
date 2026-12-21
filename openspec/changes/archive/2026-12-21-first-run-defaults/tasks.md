# Tasks

## 1. Data bawaan

- [x] 1.1 Ganti `defaultCategories` dan tambah `#C1666B` ke palet; verifikasi tes seed (10 expense, 2 income) dan `readable_on_test`
- [x] 1.2 `seedFirstRunData` (rekening + periode bulan berjalan), dipakai `main.dart` dan `wipeAllData`; verifikasi tes database kosong, data lama tidak berubah, dipanggil dua kali, dan bulan Februari
- [x] 1.3 Reset PIN menampilkan data bawaan tanpa restart, termasuk pilihan periode yang lama tidak tertinggal; verifikasi tes controller

## 2. Home tanpa uang

- [x] 2.1 Hero `Spending this period` + `Set salary`, mengikuti samaran; verifikasi widget test basis nol (berjalan, lewat, mendatang) dan basis lebih dari nol tetap seperti sebelumnya
- [x] 2.2 Angka Home di grid `--` saat basis nol; verifikasi tes `buildBentoStats`

## 3. Penutup

- [x] 3.1 Perbarui `CLAUDE.md`; verifikasi isinya cocok dengan kode
- [x] 3.2 `flutter analyze` bersih, `flutter test` lulus, `openspec validate first-run-defaults --strict` lulus
- [x] 3.3 Uji manual oleh pengguna: install bersih, reset PIN, pengeluaran pertama, isi gaji, dan update di atas data lama
