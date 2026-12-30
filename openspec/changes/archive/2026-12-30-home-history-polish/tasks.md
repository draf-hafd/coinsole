# Tasks: home-history-polish

## 1. Hasil periode yang sudah lewat

- [x] 1.1 Kembalikan `calculateAllowance` dan `DailyAllowance.savings` beserta tesnya ke rumus semula; verifikasi `git diff` kosong untuk ketiga berkas itu
- [x] 1.2 Hero periode lewat sesuai design bagian 2, tanpa `Savings short by`; verifikasi widget test seluruh skenario `Hasil periode yang sudah lewat`
- [x] 1.3 Saldo rekening di akhir periode sesuai design bagian 3, menggantikan penanda `now`; verifikasi tes DAO dan widget test seluruh skenario `Saldo rekening di akhir periode`, termasuk lebar 320

## 2. History

- [x] 2.1 Rentang bawaan `Day` tanpa menunggu periode, dan berpindah saat hari berganti, termasuk melewati tengah malam tanpa menutup aplikasi; verifikasi unit dan widget test skenario `Pemilih rentang`, tanggal awal tombol tambah, dan keadaan setelah reset PIN
- [x] 2.2 Rentang pencarian dari `Day`; verifikasi widget test skenario `Rentang pencarian dari Day`
- [x] 2.3 `History ›` mengikuti periode lewat; verifikasi widget test kedua skenario `Tautan History mengikuti periode lewat`

## 3. Umpan balik tekan

- [x] 3.1 Tema tanpa percikan dan sorotan, serta `AppPressable`; verifikasi widget test redup, pulih, ketukan cepat, nonaktif, dan semantik
- [x] 3.2 Ganti semua `InkWell` di `lib/` dengan `AppPressable`; verifikasi tes sumber bahwa `InkWell` hanya ada di `AppPressable`, dan tes yang ada tetap lulus

## 4. Penutup

- [x] 4.1 Perbarui `CLAUDE.md` (hero, rentang History, pencarian, `AppPressable`, `todayProvider`); verifikasi terhadap kode
- [x] 4.2 `flutter analyze` bersih, `flutter test` lulus, `flutter build apk --release` lulus, `openspec validate home-history-polish --strict` valid
- [x] 4.3 Uji manual oleh pengguna di HP: periode lewat dan berjalan di Home, History dibuka pada hari ini, pencarian dari `Day`, dan efek tekan pada ikon mata, panah, baris, serta chip
