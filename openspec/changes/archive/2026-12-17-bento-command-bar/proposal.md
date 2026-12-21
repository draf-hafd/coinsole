# Proposal

## Why

Navigasi bawah masih memakai `PixelBottomNav` (empat tab + tombol tambah di tengah), satu-satunya komponen berawalan `Pixel*` yang tersisa. Desain Deep Obsidian (HANDOFF 3.2) menggantinya dengan satu bar: prompt "add transaction..." di kiri dan tombol bento 2x2 di kanan yang membuka grid perintah berisi ringkasan angka tiap tab. Ini fase 1B redesign; fondasi (token, tema, font) sudah selesai di `redesign-foundation`, jadi bar ini bisa dibangun tanpa menunggu fase lain.

## What Changes

- Tambah `BentoCommandBar` (di `core/widgets`) menggantikan `PixelBottomNav` dan `PixelNavItem`: prompt `$ add transaction...` dengan kursor blok dan tombol return emas, serta tombol bento 2x2 46x46 yang menandai tab aktif.
- Tombol bento membuka overlay grid 2x2 tepat di atas bar (Home, History, Chart, Settings), masing-masing menampilkan satu angka ringkas. Mengetuk sel berpindah tab dan menutup overlay; mengetuk di luar grid atau tombol (kini ikon tutup) menutupnya.
- Angka ringkas: Home `Rp 362,1 rb/day` (sisa per hari ringkas), History `<n> entries`, Chart `<n>% used` (pace = pengeluaran ÷ basis, dibulatkan), Settings `accounts · pin` (teks tetap). Mode tanpa angka bermakna (`noPeriod`, `upcoming`, `allPeriods`, basis 0) menampilkan `--`.
- Footer overlay memuat aksi `Lock app` yang memanggil `lock()` dan hanya tampil bila PIN sudah diatur.
- Ketuk prompt tetap membuka `TransactionFormSheet` yang ada (layar terminal baru menyusul di fase 4).
- `AppShell` merakit `BentoStats` dari provider yang sudah ada dan meneruskannya ke bar sebagai string siap tampil; `BentoCommandBar` tidak mengimpor feature atau Riverpod.
- Tulis ulang `pixel_bottom_nav_test.dart` dan sesuaikan `app_shell_sheets_test.dart`.
- Di luar scope: gestur geser antar tab, marker pace di `AppDitherBar` (fase 3), layar terminal capture (fase 4), perubahan skema Drift.

## Capabilities

### New Capabilities
- `command-bar`: bar navigasi bawah bersama (prompt tambah transaksi, tombol bento, overlay grid perintah dengan ringkasan angka per tab, aksi kunci aplikasi) dan aturan angka ringkasnya.

### Modified Capabilities
<!-- Tidak ada: spec yang sudah ada tidak berubah persyaratannya. -->

## Impact

- Kode: hapus `lib/core/widgets/pixel_bottom_nav.dart`; tambah `lib/core/widgets/app_command_bar.dart` (widget murni) dan perakit stats di `lib/core/router/app_router.dart` (`AppShell`); getter persen terpakai pada `DailyAllowance` (`lib/features/budgets/domain/models/daily_allowance.dart`).
- Test: `test/core/widgets/pixel_bottom_nav_test.dart` (diganti), `test/core/router/app_shell_sheets_test.dart` (disesuaikan), test baru untuk getter pace dan perakitan stats.
- Dependensi dan skema database: tidak ada yang berubah. Nama `Pixel*` di lib/test tidak tersisa setelah change ini.
