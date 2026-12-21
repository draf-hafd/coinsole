# Tasks

## 1. Mark `~$_`

- [x] 1.1 Buat `lib/core/widgets/app_brand_mark.dart`: fungsi murni `brandMarkRects()` (persegi disalin dari `docs/design-handoff/assets/brand_pixel_mark.svg`, ruang 63x33, `~` token `textPrimary`, `$_` token `primary`) dan widget `AppBrandMark` berbasis `CustomPainter`; verifikasi dengan `test/core/widgets/app_brand_mark_test.dart` (jumlah dan batas persegi sama dengan SVG, tidak ada persegi di luar 63x33, warna `~` dan `$_` benar, widget ter-render dengan ukuran 63x33) dan `flutter test` file itu hijau.

## 2. Komponen PIN

- [x] 2.1 Tulis ulang `pin_prompt.dart` menjadi empat slot 48x54 (terisi / aktif dengan blok vertikal / kosong / error) tanpa timer kedip, dengan `Semantics` "N of 4 digits entered"; verifikasi dengan widget test slot untuk 0, 2, 4 terisi dan keadaan error, serta pembaca layar tidak menyebut digit.
- [x] 2.2 Ubah `pin_pad.dart`: tombol tinggi 58 tanpa border berlatar permukaan, flash emas saat ditekan, tombol hapus `Pixel.delete` netral berlabel Semantics "Delete" (parameter `danger` dibuang), sel kiri-bawah kosong; verifikasi dengan widget test (digit memanggil `onDigit`, hapus memanggil `onBackspace`, nonaktif tidak memanggil, ukuran tombol minimal 44x44).
- [x] 2.3 Ubah `pin_scaffold.dart`: ganti `lines` menjadi satu `prompt`, tata letak tengah (`AppBrandMark`, judul `Coinsole`, prompt, slot atau slot pengganti, footer, keypad), hapus `_ScanlinePainter`, ubah `PinLink` menjadi tautan `Forgot PIN?` muted dan varian CTA emas `Reset PIN`; verifikasi `flutter analyze` bersih dan tidak ada sisa `Scanline` (`grep -rn Scanline lib` kosong).

## 3. Layar

- [x] 3.1 Ubah `unlock_pin_screen.dart`: prompt `Enter 4-digit PIN` / `Wrong PIN · N attempts left` (singular untuk 1) / `Too many attempts · Wait Ns`, slot diganti `AppDitherBar(fraction: sisa/30, color: expense)` saat terkunci, footer: terkunci -> `Reset PIN`, flag `_hasFailed` (set pada salah pertama, tidak direset oleh lockout) -> `Forgot PIN?`, selain itu tidak ada; logika verifikasi, lockout 6x/30 dtk, dan reset hitungan tidak diubah. Perbarui `test/features/auth/pin_screens_test.dart` bagian `UnlockPinScreen` ke finder baru dan tambah test: tautan hilang di awal, `Forgot PIN?` setelah 1 salah membuka rute reset dan tetap tampil setelah lockout berakhir, `Reset PIN` saat terkunci, bar dither menyusut tiap detik; verifikasi `flutter test test/features/auth/pin_screens_test.dart` hijau.
- [x] 3.2 Ubah `set_pin_screen.dart` ke satu prompt (`Create 4-digit PIN`, `Re-enter PIN to confirm`, `PINs don't match · Start over` error) tanpa mengubah `_onFilled`; perbarui bagian `SetPinScreen` di `pin_screens_test.dart`; verifikasi tiga test set PIN tetap hijau (lanjut ke konfirmasi, tidak cocok mengulang, cocok menyimpan).
- [x] 3.3 Ubah `forgot_pin_screen.dart` ke tata letak peringatan (ikon `Pixel.warningbox` merah, judul `Erase data & reset PIN?`, kartu "WHAT WILL BE ERASED" 3 poin, kolom `DELETE`, tombol `Erase & Reset PIN`, tombol `Cancel · Keep my data`) tanpa mengubah `_submit`/`_canSubmit`; verifikasi dengan widget test baru `forgot_pin_screen_test.dart`: tombol nonaktif sampai `DELETE`, aktif lalu memanggil `resetForgottenPin`, batal kembali tanpa reset, kegagalan menampilkan pesan galat.

## 4. Dokumen dan verifikasi akhir

- [x] 4.1 Perbarui `CLAUDE.md` (daftar `core/widgets`: tambah `app_brand_mark.dart`; catatan tombol danger kontras 3,13:1 sudah tidak berlaku bila tertulis) dan `docs/superpowers/progress.md` bila ada kolom fase 2A; verifikasi dengan membaca diff dokumen.
- [x] 4.2 Jalankan `flutter analyze` dan `flutter test` penuh; verifikasi analyze bersih dan semua test hijau (sebelumnya 611), lalu cek manual oleh pengguna di perangkat: unlock default, salah PIN (getar, sisa percobaan), lockout (bar menyusut, keypad redup), tautan `Forgot PIN?`/`Reset PIN`, layar reset dengan gate `DELETE`, dan alur buat PIN. Jangan menjalankan `dart format` ke seluruh proyek dan jangan menyentuh `Package.resolved`.

## Workflow follow-up

- Arsipkan change ini hanya setelah uji manual oleh pengguna selesai.
