## 1. Pemformat nominal ringkas

- [x] 1.1 Tambah `CurrencyFormatter.compactBare` (aturan jt/k/M, pembulatan naik satuan, tanpa `Rp`, tanpa tanda) di `core/utils/currency_formatter.dart` dan unit test: `12,5jt`, `4,98jt`, `1jt`, `600k`, `362k`, `999.600` → `1jt`, di bawah seribu, miliaran; pastikan `compact` lama tidak berubah.

## 2. Header dan pemilih periode

- [x] 2.1 Ubah `PeriodFilterCard` menjadi `PeriodSelector` (berkas `period_selector.dart`): tanpa kotak/garis/teks `PERIOD`, nama periode emas 12 di atas rentang muted 10 rata kanan, chevron emas yang berbalik saat sheet terbuka, area ketuk minimal 44, sheet pilihan tidak berubah. Perbarui test pemilih periode.
- [x] 2.2 Ubah `_DashboardHeader`: brand `~$ coinsole.log` satu baris di kiri, `PeriodSelector` di kanan, hapus tombol kunci dan parameter `onLock` (termasuk di `_OfflineBody`); hapus `PeriodFilterCard` dari badan Home. Test: brand, tanpa tombol kunci, 320 poin tidak overflow.
- [x] 2.3 Margin horizontal Home 22 lewat pembungkus lokal di `DashboardScreen`; test lebar 390 dan bahwa layar lain tidak berubah.

## 3. Hero terbuka

- [x] 3.1 Ubah `AllowanceHeroCard` menjadi tanpa `AppCard`: judul huruf kalimat + `Day N / M` (hanya berjalan), nominal dengan tombol mata di kanan, subline, `AppDitherBar` hanya mode berjalan; `_NoPeriod` tanpa kartu. Perilaku lima mode dan privasi tetap.
- [x] 3.2 Ganti blok INCOME/EXPENSE dan baris SAVINGS dengan baris ringkasan `In`/`Out`/`Saved` memakai `compactBare` (`+`/`-`, `600k/1jt`, hijau saat tercapai, tersamar `******`, `Saved` tersembunyi sesuai aturan). Skeleton tetap bekerja.
- [x] 3.3 Perbarui test hero (judul huruf kalimat, bar dither, baris ringkasan semua skenario spec, mode lain, samaran, 320 poin satu baris) dan test dashboard yang bergantung pada teks lama.

## 4. Penutup

- [x] 4.1 Perbarui `CLAUDE.md` (pemformat `compactBare`, `PeriodSelector`, header Home tanpa tombol kunci, margin Home).
- [x] 4.2 Jalankan `flutter analyze` dan `flutter test` penuh; bandingkan render Home dengan kolom kiri `02_home_flow.png` (kecuali label brand yang sengaja `coinsole.log`) dan catat selisih tersisa.
- [x] 4.3 Uji manual pengguna di perangkat: header dan pemilih periode (buka/tutup sheet), hero di tiap mode periode, samarkan/tampilkan saldo, baris ringkasan dengan dan tanpa tabungan.
