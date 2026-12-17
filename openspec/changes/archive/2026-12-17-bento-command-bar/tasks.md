# Tasks

## 1. Pace dan perakit stats (logika murni)

- [x] 1.1 Tambah getter `usedPercent` (`double?`, `spent / basis`; null bila `basis <= 0` atau mode `noPeriod`/`upcoming`/`allPeriods`) pada `DailyAllowance`, dengan unit test di `test/features/budgets/` untuk basis normal, melebihi 100%, basis 0, dan tiap mode tanpa angka; verifikasi `flutter test` pada file itu hijau.
- [x] 1.2 Buat `BentoStats` (empat string) dan fungsi murni `buildBentoStats(...)` di `lib/core/router/` yang memetakan `AsyncValue<DailyAllowance>`, `AsyncValue<TransactionSummary>`, dan `bool?` PIN ke string (`Rp ... rb/day`, `N entries`, `N% used`, `accounts · pin`, `--` untuk null/loading/error) beserta flag tampil `Lock app`; verifikasi dengan unit test yang mencakup semua skenario "Sel grid menampilkan ringkasan angka" dan "tanda strip" pada spec.

## 2. Widget `AppCommandBar`

- [x] 2.1 Buat `lib/core/widgets/app_command_bar.dart` berisi bar (prompt `$` + kursor blok berkedip + `add transaction...` + tombol return emas, tombol bento 46x46 dengan kotak aktif beraksen, area aman bawah) tanpa import feature/Riverpod; verifikasi dengan widget test: prompt memanggil `onAdd`, kotak aktif sesuai `currentIndex`, kursor statis saat animasi dinonaktifkan, label aksesibilitas "Add transaction".
- [x] 2.2 Tambah grid 2x2 (empat sel dengan nama + ringkasan, sel aktif ditandai, `Semantics` tombol/terpilih) dan footer `Lock app` yang hanya muncul bila `onLock != null`; verifikasi dengan widget test: ketuk sel memanggil `onSelect(index)`, sel tab aktif tetap memanggil `onSelect`, footer tersembunyi tanpa `onLock`.
- [x] 2.3 Ganti `test/core/widgets/pixel_bottom_nav_test.dart` dengan `app_command_bar_test.dart` yang memuat semua pengujian di 2.1-2.2 serta tinggi bar dan inset bawah; verifikasi file lama sudah terhapus dan `flutter test test/core/widgets` hijau.

## 3. Integrasi di `AppShell`

- [x] 3.1 Ubah `AppShell` menjadi `StatefulWidget` dengan `_open`, body `Stack` (shell + scrim penelan ketukan + grid `Positioned(bottom: 0)`), `PopScope(canPop: !_open)`, dan bar dibungkus `Consumer` yang memanggil `buildBentoStats`; sel memanggil `goBranch` (dengan `initialLocation` bila tab aktif) lalu menutup grid, tombol tambah menutup grid dan membuka `TransactionFormSheet` dengan `addTransactionInitialDate`, `Lock app` memanggil `authControllerProvider.notifier.lock()`; verifikasi lewat widget test bahwa keempat tab bisa dicapai lewat sel grid dan Lock app membuat `authControllerProvider` menjadi `AuthLocked` (hanya tampil bila PIN true); cek manual di perangkat ada di 4.2.
- [x] 3.2 Sesuaikan `test/core/router/app_shell_sheets_test.dart` ke `AppCommandBar` dan tambah kasus: grid terbuka lalu tombol kembali menutup grid tanpa pindah rute, ketuk di luar grid tidak diteruskan ke konten, sheet tetap menutupi bar saat grid tertutup; verifikasi `flutter test test/core/router` hijau.
- [x] 3.3 Hapus `lib/core/widgets/pixel_bottom_nav.dart` (`PixelBottomNav`, `PixelNavItem`) dan perbarui `_navItems`/impor di `app_router.dart`; verifikasi `grep -rn "Pixel\(BottomNav\|NavItem\)" lib test` kosong.

## 4. Dokumen dan verifikasi akhir

- [x] 4.1 Perbarui `CLAUDE.md` (bagian struktur `core/widgets` dan daftar widget: tambah `app_command_bar.dart`, hapus penyebutan bottom nav lama) dan `docs/superpowers/progress.md` bila ada kolom fase 1B; verifikasi dengan membaca diff dokumen.
- [x] 4.2 Jalankan `flutter analyze` dan `flutter test` penuh; verifikasi analyze bersih dan seluruh test hijau (sebelumnya 590 lulus), lalu cek manual di perangkat: bar tampil di keempat tab, grid buka/tutup, angka berubah setelah menambah transaksi, `Lock app` hanya tampil bila PIN ada. Jangan menjalankan `dart format` ke seluruh proyek dan jangan menyentuh `Package.resolved`.

## Workflow follow-up

- Arsipkan change ini hanya setelah uji manual oleh pengguna selesai.
