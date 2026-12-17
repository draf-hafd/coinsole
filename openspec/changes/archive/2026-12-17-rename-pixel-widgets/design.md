# Design

## Context

Lihat proposal.md untuk alasan. Keadaan sekarang, hasil inventaris kode:

- 13 file widget di `lib/core/widgets/` dan 1 di `lib/features/auth/presentation/widgets/` berawalan `pixel_`.
- 56 file di `lib/` dan `test/` menyebut nama berawalan `Pixel`. Tidak ada golden test, tidak ada kode hasil generate (Drift) yang menyebut widget, dan tidak ada spec aktif di `openspec/specs/` yang menyebut `Pixel*`.
- Tidak ada nama `App*` baru yang sudah dipakai (sudah dicek: `AppButton`, `AppCard`, `AppChip`, dan seterusnya bebas), jadi tidak ada tabrakan.
- Kata `Pixel` juga muncul di hal-hal yang **bukan** milik kita dan tidak boleh berubah: namespace ikon `Pixel.xxx` dari paket `pixelarticons` (89 kemunculan), `devicePixelRatio` (6), dan `metrics.pixels` (1).
- Tidak ada aturan lint urutan import, jadi mengganti `pixel_` menjadi `app_` tidak memicu peringatan walau urutan alfabet bergeser.

### Peta nama

| Lama | Baru | Lokasi |
|---|---|---|
| `PixelButton`, `PixelButtonVariant`, `PixelButtonSize`, `PixelIconButton`, `_PixelButtonColors`, `_PixelButtonState`, `_PixelIconButtonState` | `AppButton`, `AppButtonVariant`, `AppButtonSize`, `AppIconButton`, `_AppButtonColors`, `_AppButtonState`, `_AppIconButtonState` | `pixel_button.dart` → `app_button.dart` |
| `PixelCard` | `AppCard` | `pixel_card.dart` → `app_card.dart` |
| `PixelChip` | `AppChip` | `pixel_chip.dart` → `app_chip.dart` |
| `PixelSelectChip` | `AppSelectChip` | `pixel_select_chip.dart` → `app_select_chip.dart` |
| `PixelErrorView` | `AppErrorView` | `pixel_error_view.dart` → `app_error_view.dart` |
| `PixelAmountField`, `_PixelAmountFieldState` | `AppAmountField`, `_AppAmountFieldState` | `pixel_amount_field.dart` → `app_amount_field.dart` |
| `PixelFieldLabel` | `AppFieldLabel` | `pixel_field_label.dart` → `app_field_label.dart` |
| `PixelExpandable`, `_PixelExpandableState` | `AppExpandable`, `_AppExpandableState` | `pixel_expandable.dart` → `app_expandable.dart` |
| `PixelBottomSheetFrame`, `showPixelBottomSheet`, `_PixelSheetHeader` | `AppBottomSheetFrame`, `showAppBottomSheet`, `_AppSheetHeader` | `pixel_bottom_sheet.dart` → `app_bottom_sheet.dart` |
| `PixelColorPicker`, `pixelColorPalette` | `AppColorPicker`, `appColorPalette` | `pixel_color_picker.dart` → `app_color_picker.dart` |
| `PixelSnackBarMessenger`, `showPixelSnackBar` | `AppSnackBarMessenger`, `showAppSnackBar` | `pixel_snack_bar.dart` → `app_snack_bar.dart` |
| `showPixelConfirm`, `_PixelConfirmDialog` | `showAppConfirm`, `_AppConfirmDialog` | `pixel_confirm_dialog.dart` → `app_confirm_dialog.dart` |
| `PixelPinPad` | `PinPad` | `pixel_pin_pad.dart` → `pin_pad.dart` |

File test: `pixel_amount_field_test`, `pixel_bottom_sheet_test`, `pixel_button_test`, `pixel_color_picker_test`, `pixel_error_view_test`, `pixel_expandable_test` menjadi `app_*_test.dart`. `pixel_bottom_nav_test.dart` tidak diganti nama.

Pemetaan untuk change berikutnya (handoff memakai nama lama): `PixelToggle` → `AppToggle`, `PixelConfirmDialog` → `AppConfirmDialog`, aset `brand_pixel_mark.svg` → `coinsole_mark.svg` saat aset itu dimasukkan ke app.

## Goals / Non-Goals

**Goals:**
- Semua widget bersama memakai awalan `App*`, dan nama file mengikuti nama class.
- Tidak ada perubahan perilaku: `flutter analyze` bersih dan seluruh test (532) lulus tanpa mengubah isi assertion, selain nama class yang dirujuk.
- Hasilnya bisa diperiksa mekanis lewat grep, bukan hanya lewat dibaca.

**Non-Goals:**
- Tidak mengubah tampilan, ukuran, warna, atau API widget (parameter, varian, nilai default).
- Tidak mengganti `PixelBottomNav`, `PixelNavItem`, `_PixelNavTab`, dan `_PixelNavTabState`; semuanya dihapus di `bento-command-bar`.
- Tidak menyentuh paket `pixelarticons`, ikon `Pixel.xxx`, `devicePixelRatio`, `metrics.pixels`, riwayat CHANGELOG, `reports/`, `openspec/changes/archive/`, dan `docs/design-handoff/`.

## Decisions

**1. Awalan `App*`.** Sudah dipilih pemilik proyek. Alternatif: `Coin*` membawa brand ke kode sehingga perlu diganti lagi bila brand berubah; tanpa awalan bentrok dengan `Card` dan `Button` bawaan Flutter; mempertahankan `Pixel*` bertentangan dengan tujuan rebrand. `App*` sudah menjadi konvensi (`AppColors`, `AppSpacing`, `AppSizing`, `AppTheme`, `AppShell`).

**2. `PinPad`, bukan `AppPinPad`.** Widget ini hanya dipakai fitur `auth` dan sejajar dengan `PinPrompt` dan `PinScaffold`. Awalan `App*` dipakai untuk widget lintas-fitur di `core/widgets/`.

**3. Ganti nama lewat daftar identifier yang eksplisit, bukan `s/Pixel/App/` global.** Penggantian global akan merusak `Pixel.plus` (ikon), `devicePixelRatio`, dan `PixelBottomNav`. Caranya: satu daftar pasangan lama→baru (peta di atas), diterapkan dengan batas kata (`\b`) dan **dari nama terpanjang ke terpendek** (`PixelButtonVariant` sebelum `PixelButton`) agar awalan tidak termakan lebih dulu. Alternatif yang ditolak: refactor-rename lewat IDE satu per satu (lambat, tidak bisa diulang), dan analyzer-driven fix (tidak ada `dart fix` untuk rename class).

**4. File dipindah dengan `git mv`, lalu isinya diganti.** Git mendeteksi rename berdasarkan kemiripan isi, dan perubahan per file kecil (nama class dan import), sehingga `git log --follow` tetap berfungsi. Karena `pixel_` menjadi `app_` bukan perubahan huruf besar-kecil saja, filesystem macOS yang tidak peka huruf tidak menjadi masalah.

**5. Jalur import diganti terpisah dari nama class.** Pola `core/widgets/pixel_<nama>.dart` → `core/widgets/app_<nama>.dart` untuk daftar file di atas saja. `pixel_bottom_nav.dart` sengaja tidak masuk daftar. `pixel_bottom_nav.dart` dan testnya tetap diedit karena masih memakai `PixelButton` (menjadi `AppButton`) dan mengimpor `pixel_button.dart` (menjadi `app_button.dart`).

**6. Satu commit.** Pemecahan per widget membuat commit antara tidak bisa dikompilasi karena widget saling memakai. Satu commit yang hijau lebih mudah ditinjau dan di-revert.

**7. Verifikasi dua lapis.** (a) `flutter analyze` dan `flutter test` harus lulus. (b) Gerbang grep setelah rename: tidak boleh tersisa identifier `Pixel[A-Z]*` atau `pixel_` di `lib/` dan `test/` kecuali daftar pengecualian; jumlah `devicePixelRatio` tetap 6, `Pixel.` ikon tetap 89, `pixelarticons` tidak berubah.

**8. Dokumentasi diperbarui, riwayat tidak.** `CLAUDE.md` (struktur folder) dan `README.md` (daftar widget dan struktur folder) diperbarui. Riwayat tetap karena menggambarkan keadaan saat itu.

## Risks / Trade-offs

- [Penggantian terlalu luas menyentuh `devicePixelRatio`, ikon `Pixel.*`, atau `PixelBottomNav`] → daftar eksplisit dengan batas kata, plus gerbang grep yang menghitung ulang kemunculan yang harus tidak berubah (keputusan 3 dan 7).
- [Awalan terpotong saat memakai nama pendek lebih dulu, misalnya `PixelButton` memakan `PixelButtonVariant`] → urutan terpanjang dahulu, dan `\b` di akhir pola.
- [Nama di dalam string atau deskripsi test ikut berubah, atau justru tertinggal] → 23 kemunculan di `test/` yang berupa string atau `find.byType` ikut daftar yang sama; sisa dicek lewat grep.
- [Change lain yang sedang berjalan memakai nama lama] → tidak ada change aktif di `openspec/changes/`; `redesign-foundation` dan `bento-command-bar` baru ditulis setelah ini selesai. Handoff memakai nama lama, dan petanya dicatat di atas.
- [Diff besar sulit ditinjau] → hampir semua baris hanya berubah nama; `git diff -M --stat` menunjukkan rename, dan gerbang grep membuktikan tidak ada yang terlewat.

## Migration Plan

Satu commit di branch `redesign`. Tidak ada migrasi data atau konfigurasi. Rollback: revert commit tersebut. Tidak ada efek pada pengguna karena tidak ada perubahan perilaku maupun format penyimpanan.
