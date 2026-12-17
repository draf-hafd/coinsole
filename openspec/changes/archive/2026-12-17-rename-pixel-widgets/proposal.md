# Proposal

## Why

Rebrand ke Coinsole sudah mengganti nama app, package, dan semua teks yang terlihat pengguna, tetapi kode masih memakai awalan `Pixel*` untuk widget bersama (`PixelButton`, `PixelCard`, `PixelAmountField`, dan seterusnya). Awalan itu berasal dari nama lama dan akan ikut tertulis di setiap widget baru pada redesign Deep Obsidian (handoff memakai `PixelToggle` dan `PixelConfirmDialog`). Lebih murah mengganti nama sekarang, sebelum redesign menambah widget dan layar baru di atasnya, daripada membuat widget baru lalu mengganti namanya lagi.

Konvensi `App*` sudah dipakai oleh `AppColors`, `AppSpacing`, `AppSizing`, `AppTextStyles`, `AppTheme`, `AppShell`, dan `AppDatabase`, jadi awalan itu netral terhadap brand dan tidak perlu diganti lagi kalau brand berubah.

## What Changes

Refactor murni: tidak ada perubahan perilaku, tampilan, skema database, atau format backup.

- Ganti awalan `Pixel*` menjadi `App*` pada widget bersama di `lib/core/widgets/`, termasuk helper dan kelas privatnya:
  `PixelButton`, `PixelButtonVariant`, `PixelButtonSize`, `PixelIconButton`, `PixelCard`, `PixelChip`, `PixelSelectChip`, `PixelErrorView`, `PixelAmountField`, `PixelFieldLabel`, `PixelExpandable`, `PixelBottomSheetFrame`, `PixelColorPicker`, `PixelSnackBarMessenger`, `showPixelConfirm`, `showPixelBottomSheet`, `showPixelSnackBar`, `pixelColorPalette`.
- `PixelPinPad` di fitur `auth` menjadi `PinPad` (bukan `AppPinPad`), karena widget itu khusus fitur auth dan berdampingan dengan `PinPrompt` dan `PinScaffold`.
- Ganti nama file `pixel_*.dart` menjadi `app_*.dart` (dan `pixel_pin_pad.dart` menjadi `pin_pad.dart`), beserta file test yang bersesuaian, dengan `git mv` supaya riwayat file terjaga.
- Perbarui semua import dan pemakaian di `lib/` dan `test/`.
- Perbarui `CLAUDE.md` dan `README.md` (struktur folder dan daftar widget).

Dikecualikan dengan sengaja:
- `PixelBottomNav`, `PixelNavItem`, dan file `pixel_bottom_nav.dart` beserta test-nya: akan dihapus di change `bento-command-bar`. Hanya referensinya ke `PixelButton` yang ikut diperbarui.
- Paket `pixelarticons` dan namespace ikon `Pixel.xxx` (milik pustaka luar), serta `devicePixelRatio` dan `metrics.pixels` (milik Flutter).
- Kata "pixel-art" yang menjelaskan gaya ikon di README, CHANGELOG, dan komentar aset.
- Riwayat: entri lama `CHANGELOG.md`, `reports/`, `openspec/changes/archive/`.
- `docs/design-handoff/`: sumber dari alat desain, tidak diedit. Pemetaan nama (`PixelToggle` menjadi `AppToggle`, `PixelConfirmDialog` menjadi `AppConfirmDialog`) dicatat di design.md untuk dipakai change berikutnya.

## Capabilities

### New Capabilities
(tidak ada)

### Modified Capabilities
(tidak ada; tidak ada requirement yang berubah, sehingga change ini memakai `skip_specs: true`)

## Impact

- `lib/core/widgets/`: 12 file widget diganti nama dan isinya, 1 file (`pixel_bottom_nav.dart`) hanya diperbarui referensinya.
- `lib/features/auth/presentation/widgets/pixel_pin_pad.dart` menjadi `pin_pad.dart`, dan `pin_scaffold.dart` diperbarui.
- Sekitar 56 file di `lib/` dan `test/` menyebut nama lama dan ikut diperbarui; 6 file test diganti nama.
- `CLAUDE.md` dan `README.md`.
- Tidak ada dependency baru, perubahan skema, perubahan perilaku, atau perubahan format backup.
- Urutan: dikerjakan lebih dulu dari `redesign-foundation` dan `bento-command-bar`.
