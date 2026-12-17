# Tasks

## 1. Baseline

- [ ] 1.1 Catat kondisi awal: jalankan `flutter analyze` dan `flutter test`, dan pastikan bersih serta 532 test lulus. Simpan juga hitungan acuan dari `lib/` dan `test/`: `grep -rn "devicePixelRatio"` (6), `grep -rn "Pixel\."` untuk ikon (89), dan jumlah file yang menyebut `Pixel[A-Z]` atau `pixel_` (56). Verifikasi: angka-angka itu tercatat di laporan ke mandor.
- [ ] 1.2 Pastikan working tree bersih dan branch aktif adalah `redesign` (`git status --short` kosong, `git branch --show-current` = `redesign`). Verifikasi: kedua perintah itu menunjukkan hasil yang diharapkan.

## 2. Ganti nama file

- [ ] 2.1 Dengan `git mv`, ganti nama file di `lib/core/widgets/`: `pixel_amount_field`, `pixel_bottom_sheet`, `pixel_button`, `pixel_card`, `pixel_chip`, `pixel_color_picker`, `pixel_confirm_dialog`, `pixel_error_view`, `pixel_expandable`, `pixel_field_label`, `pixel_select_chip`, `pixel_snack_bar` menjadi `app_*.dart`. **Jangan** menyentuh `pixel_bottom_nav.dart`. Verifikasi: `git status --short` menampilkan 12 baris `R` dan `ls lib/core/widgets` hanya menyisakan `pixel_bottom_nav.dart` berawalan `pixel_`.
- [ ] 2.2 Ganti nama `lib/features/auth/presentation/widgets/pixel_pin_pad.dart` menjadi `pin_pad.dart` dengan `git mv`. Verifikasi: `git status --short` menampilkan baris `R` untuk file itu.
- [ ] 2.3 Ganti nama file test di `test/core/widgets/`: `pixel_amount_field_test`, `pixel_bottom_sheet_test`, `pixel_button_test`, `pixel_color_picker_test`, `pixel_error_view_test`, `pixel_expandable_test` menjadi `app_*_test.dart`, tanpa menyentuh `pixel_bottom_nav_test.dart`. Verifikasi: `git status --short` menampilkan 6 baris `R` tambahan.

## 3. Ganti identifier dan import

- [ ] 3.1 Terapkan penggantian import path di `lib/` dan `test/`: `core/widgets/pixel_<nama>.dart` menjadi `core/widgets/app_<nama>.dart` untuk 12 file widget di 2.1, dan `widgets/pixel_pin_pad.dart` menjadi `widgets/pin_pad.dart`. `pixel_bottom_nav.dart` tidak diganti. Verifikasi: `grep -rn "widgets/pixel_" lib test` hanya menunjukkan `pixel_bottom_nav`.
- [ ] 3.2 Terapkan penggantian identifier sesuai peta di design.md, dari nama terpanjang ke terpendek dan dengan batas kata (`\b`): `PixelButtonVariant`, `PixelButtonSize`, `PixelIconButton`, `PixelButton`, `_PixelButtonColors`, `_PixelButtonState`, `_PixelIconButtonState`, `PixelCard`, `PixelChip`, `PixelSelectChip`, `PixelErrorView`, `PixelAmountField`, `_PixelAmountFieldState`, `PixelFieldLabel`, `PixelExpandable`, `_PixelExpandableState`, `PixelBottomSheetFrame`, `showPixelBottomSheet`, `_PixelSheetHeader`, `PixelColorPicker`, `pixelColorPalette`, `PixelSnackBarMessenger`, `showPixelSnackBar`, `showPixelConfirm`, `_PixelConfirmDialog`, `PixelPinPad`. Hasil `PixelPinPad` adalah `PinPad`; sisanya `App*` atau `app*`. Jangan memakai penggantian global `Pixel` → `App`. Verifikasi: `flutter analyze` bersih.
- [ ] 3.3 Rapikan teks yang masih menyebut gaya lama pada file yang direname: komentar `pixel-style data chip` di `app_chip.dart` diganti dengan deskripsi netral. Komentar `keep pixel art crisp` di `splash_screen.dart` dibiarkan karena menjelaskan gaya gambar. Verifikasi: `grep -rn "pixel-style" lib test` kosong.
- [ ] 3.4 Jalankan seluruh test. Verifikasi: `flutter test` lulus 532 test dengan jumlah yang sama seperti baseline 1.1, tanpa mengubah isi assertion selain nama class yang dirujuk.

## 4. Dokumentasi

- [ ] 4.1 Perbarui `CLAUDE.md`: struktur folder `core/widgets/` (`pixel_card.dart` dan seterusnya menjadi `app_card.dart` dan seterusnya), dan penyebutan `PixelAmountField` menjadi `AppAmountField`. Tambahkan satu kalimat bahwa widget bersama memakai awalan `App*`. Verifikasi: `grep -n "Pixel[A-Z]\|pixel_" CLAUDE.md` hanya menyisakan penyebutan yang disengaja (paket `pixelarticons` dan komentar gaya).
- [ ] 4.2 Perbarui `README.md`: baris `shared pixel components (PixelCard, PixelButton, PixelChip, …)` dan penyebutan widget lain menjadi nama `App*`. Biarkan kata "pixel-art" yang menjelaskan gaya ikon. Verifikasi: `grep -n "Pixel[A-Z]" README.md` kosong.

## 5. Verifikasi akhir dan commit

- [ ] 5.1 Jalankan gerbang grep sesuai design.md keputusan 7: tidak ada `Pixel[A-Z]` atau `pixel_` di `lib/` dan `test/` selain `PixelBottomNav`, `PixelNavItem`, `_PixelNavTab`, `_PixelNavTabState`, `pixel_bottom_nav`, dan `pixelarticons`; `devicePixelRatio` tetap 6 kemunculan; ikon `Pixel.` tetap 89 kemunculan. Verifikasi: hasil grep dan hitungan dilaporkan ke mandor.
- [ ] 5.2 Jalankan `flutter analyze` dan `flutter test` untuk terakhir kali dan `git diff -M --stat` untuk memastikan perubahan didominasi rename. Verifikasi: analyze bersih, 532 test lulus, dan statistik diff menunjukkan rename.
- [ ] 5.3 Commit satu kali di branch `redesign` dengan pesan `refactor: rename Pixel* widgets to App*`, memakai identitas git lokal repo (`draf-hafd`), tanpa baris Co-authored-by atau atribusi Claude. Verifikasi: `git log -1 --format='%an <%ae>%n%B'` menunjukkan identitas yang benar dan tanpa trailer, serta `git status --short` kosong.

## Workflow follow-up

- Buruh melapor ke mandor setiap selesai satu task.
- Tes manual oleh pemilik proyek (jalankan app, buka layar yang memakai tombol, kartu, field nominal, dialog konfirmasi, bottom sheet, snackbar, dan layar PIN) sebelum archive.
- Archive change ini hanya setelah tes manual selesai; setelah itu `redesign-foundation` boleh dimulai.
