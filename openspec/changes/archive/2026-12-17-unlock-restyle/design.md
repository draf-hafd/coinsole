# Design

## Context

Lihat proposal.md untuk motivasi. Kondisi saat ini:

- `PinScaffold` (210 baris) dipakai bersama oleh `UnlockPinScreen` dan `SetPinScreen`. Ia menerima `lines` (daftar `PinLine` bergaya terminal), `length`, `filled`, `error`, `keypadEnabled`, `footer`, dan menggambar overlay scanline `CustomPaint`.
- `PinPrompt` menggambar `PIN: ■ ■ _ _` sebagai teks dan memiliki kursor berkedip sendiri; `PinPad` punya tombol `DEL` merah berborder.
- `UnlockPinScreen` memegang seluruh state lokal (input, error, `_wrongAttempts`, `_lockSecondsLeft`, `Timer`). `SetPinScreen` memegang `_firstEntry`. Keduanya memanggil `pinControllerProvider`. Logika ini tidak berubah.
- `AppDitherBar(fraction, color)` sudah ada (`core/widgets/app_dither_bar.dart`); `AppColors`, `AppTextStyles` (gaya baru `brand`, `screenTitle`, `bodySecondary`, `meta`), dan `AppSizing` (radius) sudah ada dari `redesign-foundation`.
- Mark `~$_` ada sebagai SVG 63x33 di `docs/design-handoff/assets/brand_pixel_mark.svg`: dua grup path berisi kotak 3x3 (grup `~` putih di offset y=12, grup `$_` emas di offset x=27). `flutter_svg` tidak ada di pubspec.
- `test/features/auth/pin_screens_test.dart` memakai finder teks lama (`'■'`, `'> [ FORGOT PIN? ]'`, `'> ACCESS DENIED'`, `'> SYSTEM LOCKED: 30s'`, `'DEL'`) dan harus diubah.

## Goals / Non-Goals

**Goals:**
- Tampilan sesuai spec `pin-lock-screen` dengan sesedikit mungkin perubahan pada logika yang sudah teruji (verifikasi, lockout, set PIN).
- `PinScaffold` tetap satu-satunya kerangka untuk unlock dan set PIN.
- Mark `~$_` tanpa dependensi baru.

**Non-Goals:**
- Biometrik, Auto-lock (2C), perubahan skema PIN/hash, perubahan `PinController`.
- Mengubah `SplashScreen` atau splash native.

## Decisions

**1. Mark digambar dengan `CustomPainter` dari daftar persegi, geometri murni.**
`AppBrandMark` di `core/widgets/app_brand_mark.dart` mengikuti pola `AppDitherBar`: fungsi murni `brandMarkRects()` mengembalikan daftar `(Rect, warna-token)` dalam ruang 63x33, widget hanya menyapu daftar itu dan menskalakannya. Persegi disalin dari SVG (dua grup, `~` memakai `AppColors.textPrimary`, `$_` memakai `AppColors.primary`) sehingga tidak ada aset atau dependensi tambahan, dan geometrinya bisa dites tanpa render. Alternatif `flutter_svg` ditolak (paket baru untuk satu logo); PNG splash ditolak (bukan vektor, latar tidak cocok). Ditaruh di `core/widgets` karena akan dipakai ulang di fase 3 (header Home).

**2. `PinScaffold` diubah tanpa mengubah kontrak datanya, kecuali `lines`.**
`lines: List<PinLine>` diganti `prompt: PinLine` (satu baris; `PinLine.error` tetap ada untuk warna). `length/filled/error/keypadEnabled/footer/onDigit/onBackspace` tetap. Tata letak menjadi kolom tengah: mark, judul `Coinsole`, prompt, slot (atau bar lockout), footer, `Spacer`, keypad. Scanline `CustomPaint` dan `_ScanlinePainter` dihapus. Alternatif membuat scaffold baru berdampingan ditolak: dua kerangka PIN akan berselisih.

**3. Slot PIN menggantikan `PinPrompt`.**
`pin_prompt.dart` ditulis ulang sebagai empat kotak 48x54 (jarak 12, radius `AppSizing.radiusCard`). Keadaan per kotak (terisi / aktif / kosong / error) dihitung dari `filled` dan `error`. Kursor aktif berupa blok vertikal 10x22 tanpa timer kedip (menghilangkan `Timer` dan test kedip; statis aman untuk pengguna yang mematikan animasi). Nama berkas dan kelas dipertahankan agar impor tidak berubah. `Semantics` pada seluruh baris slot berlabel `"$filled of $length digits entered"`.

**4. Keypad: ubah `PinPad` secara lokal.**
Tinggi tombol 58, latar `AppColors.surface`, tanpa border, radius `radiusCard`; tekan = latar `primary` dan teks `textDark` (kontras aman). Tombol hapus memakai `Icon(Pixel.delete)` berwarna `textSecondary` dengan `Semantics(label: 'Delete')`, parameter `danger` dibuang. Sel kosong kiri-bawah tetap `SizedBox`. Label digit tetap `Text` sehingga finder `find.text('1')` di test tetap bekerja.

**5. Lockout memakai `AppDitherBar` dan menyusut linear.**
Saat `_locked`, slot diganti `AppDitherBar(fraction: _lockSecondsLeft / 30, color: AppColors.expense)` dengan lebar tetap (sekitar 228) di tengah. Fraksi diturunkan dari `_lockSecondsLeft` yang sudah ada, jadi tidak ada animasi atau timer baru. Prompt memakai `PinLine.error('Too many attempts · Wait ${n}s')`.

**6. Aturan tautan bantuan di layar unlock.**
Tambah flag lokal `_hasFailed` (true pada salah pertama, tidak pernah direset selama layar hidup; hitungan `_wrongAttempts` tetap direset saat lockout selesai seperti sekarang). `footer`: `_locked` -> CTA beraksen `Reset PIN` (dengan `Pixel.chevronright`), `_hasFailed` -> tautan muted `Forgot PIN?`, selain itu null. Dengan begitu pengguna yang lupa PIN tidak kehilangan jalan keluar setelah lockout berakhir. `PinLink` ditulis ulang tanpa awalan `> [ ]`.

**7. Set PIN: teks prompt baru, logika tetap.**
`SetPinScreen._lines` menjadi satu prompt: awal `Create 4-digit PIN`, konfirmasi `Re-enter PIN to confirm`, tidak cocok `PINs don't match · Start over` (error). Tidak ada perubahan pada `_onFilled`.

**8. `ForgotPinScreen` memakai komponen yang sudah ada.**
Ikon `Pixel.warningbox` 40 merah, judul `Erase data & reset PIN?` (`AppTextStyles.screenTitle`), subjudul `Permanent action · Cannot be undone`, `AppCard` "WHAT WILL BE ERASED" dengan tiga baris berpenanda kotak pixel merah, `TextField` bergaya terminal untuk `DELETE`, `AppButton` danger `Erase & Reset PIN` (nonaktif sampai teks persis `DELETE`), dan `AppButton` varian sekunder `Cancel · Keep my data` yang memanggil `Navigator.pop`. Logika `_submit`/`_canSubmit`/`PopScope` tidak diubah.

## Risks / Trade-offs

- [Test lama bergantung pada teks terminal] -> Ditulis ulang bersamaan; skenario yang sama dipertahankan, finder diganti ke teks/Semantics baru.
- [Menghapus timer kedip kursor mengubah nuansa] -> Disengaja demi kesederhanaan dan aksesibilitas; slot aktif tetap terbedakan dari kosong lewat bentuk (blok vs garis) dan border.
- [Set PIN ikut berubah tampilan] -> Satu kerangka bersama; tercakup spec "Alur buat PIN" dan test set PIN yang diperbarui.
- [Flag `_hasFailed` hanya hidup selama layar] -> Membuka ulang layar (mis. setelah kunci ulang) menyembunyikan tautan sampai ada salah lagi; sesuai spec "selama layar yang sama terbuka".
- [Kontras teks di atas permukaan `surface`] -> Hanya memakai pasangan token yang sudah dijaga test kontras (`textPrimary`/`textSecondary`/`textMuted` di atas `surface`).

## Migration Plan

Satu PR di branch `redesign`; tidak ada migrasi data. Rollback = revert commit.

## Open Questions

- Bunyi persis daftar tiga poin pada kartu "WHAT WILL BE ERASED" mengikuti `forgot_pin_screen.dart` saat ini (menyatukan teks lama menjadi tiga baris); penyuntingan kata dilakukan saat apply dan tidak memengaruhi spec.
