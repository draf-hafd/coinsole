# Proposal

## Why

Handoff redesign ("Deep Obsidian") menetapkan bahasa visual baru untuk seluruh app, dan tahap 2 sampai 5 semuanya bergantung pada fondasinya: palet warna, tema, font, serta komponen dasar (kartu, tombol, toggle, dialog, bar dither). Mengerjakan fondasi lebih dulu sebagai satu change yang terisolasi membuat tampilan seluruh app bergeser sekali saja dan bisa dites manual dengan jelas, sebelum layar demi layar dirombak.

Dua masalah di kode sekarang ikut diselesaikan karena berada di jalur yang sama:
- Tema masih campuran: `ColorScheme` terang di atas scaffold gelap, `cardTheme` dan `dividerTheme` memakai garis krem `#E3DACB` dengan radius 16, dan tombol elevated berteks putih. Surface baru akan menampilkan sisa-sisa itu apa adanya.
- Font IBM Plex Mono diunduh dari internet saat runtime lewat `google_fonts` (tidak ada font di aset dan runtime fetching tidak dimatikan), padahal app ini offline-first. Pada instalasi pertama tanpa internet, teks jatuh ke font bawaan.

## What Changes

- **Token warna Deep Obsidian.** Nilai pada nama `AppColors` yang sudah ada diganti (nama tidak berubah, jadi seluruh app ikut berganti tanpa menyentuh tiap layar): `background` `#0E0E0F`, `surface` `#171719`, `surfaceVariant` `#222225`, `border` `#2C2C30`, `textMuted` `#968C82`, `income` `#2EA043`, `expense` `#F06464`, `textDark` menjadi tinta gelap di atas emas `#0E0E0F`. Token baru: `keyboardTray`, `dotTrack`, `receiptDash`, `goldBorder`, `incomeLow`, `expenseMid`, `dangerBg`, `dangerBorder`. Konstanta warna per kategori yang tidak dipakai di mana pun dihapus (`AppColors.other` tetap karena dipakai `fromHex`).
- **Token pendukung.** Radius (`pixel` 1, `card` 2, `control` 4, `modal` 8), spasi `s20`, dan gaya teks baru sesuai skala handoff yang **ditambahkan** tanpa mengubah ukuran gaya teks yang sudah dipakai layar. Layar berpindah ke skala baru pada tahapnya masing-masing.
- **Tema dark yang benar.** `ColorScheme` dark, `cardTheme`, `dividerTheme`, tema dialog, input, dan date picker mengikuti token baru. `AppTheme.light` diganti nama menjadi `AppTheme.dark` karena nama lama menyesatkan.
- **Font dibundel.** IBM Plex Mono (Regular, Medium, SemiBold, Bold) masuk ke `assets/fonts/` beserta lisensinya dan dideklarasikan di `pubspec.yaml`. Paket `google_fonts` dihapus sehingga tidak ada lagi unduhan font saat runtime.
- **Kartu dan tombol datar.** `AppCard` dan `AppButton` tanpa bayangan keras, garis 1px, radius 2. Ketujuh varian tombol dipertahankan, digambar datar sesuai papan desain. Varian `secondary` berubah rupa dari oranye menjadi permukaan gelap dengan garis, sehingga 11 pemakaiannya (kebanyakan tombol CANCEL dan aksi backup) ikut berubah tampil. Parameter `elevated` pada `AppCard` dihapus beserta 5 pemakainya.
- **Komponen baru.** Toggle on/off (mengganti 2 pemakaian `Switch`), bar progres dither Bayer (dibuat dan dites saja, belum dipasang ke layar sampai tahap 3 dan 5), dan dialog konfirmasi bergaya baru dengan slot pratinjau opsional (Mini Receipt Preview) tanpa merusak 8 pemanggil lama.
- **Analyzer.** Folder `docs/` dikecualikan dari analyzer supaya `flutter analyze` kembali bersih.

Di luar lingkup: bottom navigation baru dan penggantian `PixelBottomNav` (change `bento-command-bar`), semua perombakan layar (tahap 2 sampai 5), parser baris dan schema v7, serta perubahan ukuran gaya teks yang sudah dipakai layar.

## Capabilities

### New Capabilities
- `shared-ui`: perilaku komponen dan tampilan dasar yang dipakai lintas layar: font dibundel tanpa unduhan runtime, keterbacaan teks (kontras), kontrol toggle, dialog konfirmasi dengan pratinjau opsional, dan bar progres dither.

### Modified Capabilities
(tidak ada; belum ada spec yang mengatur tampilan dasar)

## Impact

- `lib/core/theme/` (`app_color.dart`, `app_spacing.dart`, `app_sizing.dart`, `app_text_style.dart`, `app_theme.dart`) dan `lib/main.dart` (`AppTheme.dark`).
- `lib/core/widgets/`: `app_card.dart`, `app_button.dart` diubah; `app_confirm_dialog.dart` direstyle; `app_toggle.dart` dan `app_dither_bar.dart` baru.
- Pemakai `AppCard(elevated: true)`: `app_bottom_sheet.dart`, `app_confirm_dialog.dart`, `account_detail_screen.dart`, `allowance_hero_card.dart`, `restore_decision_dialog.dart`.
- Pemakai `Switch`: `backup_section.dart`, `account_form_sheet.dart` (beserta `account_form_sheet_test.dart`).
- `pubspec.yaml` (font ditambahkan, `google_fonts` dihapus), `pubspec.lock`, `assets/fonts/` baru, `analysis_options.yaml`, `CLAUDE.md`.
- Tampilan seluruh app berubah (palet, tema, tombol, kartu). Tidak ada perubahan skema database, format backup, atau logika bisnis. Tidak ada golden test, jadi tidak ada snapshot yang perlu dibuat ulang.
- Urutan: setelah `rename-pixel-widgets` (selesai), sebelum `bento-command-bar`.
