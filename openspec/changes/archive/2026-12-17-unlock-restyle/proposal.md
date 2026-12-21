# Proposal

## Why

Layar PIN (unlock, set PIN, forgot PIN) masih bergaya terminal teks lama: judul `COINSOLE` berteks biasa, baris `> AUTH REQUIRED`, indikator `PIN: ■ ■ _ _`, overlay scanline CRT, dan tombol `DEL` merah dengan label putih berkontras 3,13:1. Fondasi Deep Obsidian dan `AppDitherBar` sudah ada (`redesign-foundation`), jadi layar pertama yang dilihat pengguna ini bisa disamakan dengan desain fase 2A (HANDOFF Flow 01) tanpa menunggu fase lain. Aturan tombol "Forgot PIN?" juga ikut dirapikan agar pengguna yang lupa tidak baru ditolong setelah terkunci.

## What Changes

- Layar unlock dan set PIN dipasang ulang di atas `PinScaffold` yang sama dengan tata letak tengah: mark pixel `~$_` (digambar dengan `CustomPainter` dari kotak-kotak pixel, tanpa dependensi baru), judul `Coinsole`, satu baris prompt di bawahnya.
- Empat slot PIN pixel (48x54): terisi = blok `12x12`, slot aktif = kursor blok vertikal, kosong = garis redup, error = tint merah, border merah, getar, dan haptic. Menggantikan indikator teks `PIN: ■ ■ _ _`.
- Keypad 3x4 tanpa border (tinggi 58, latar permukaan, tekan = flash emas). Tombol hapus memakai ikon `Pixel.delete` netral (bukan merah); sel kiri-bawah dibiarkan kosong. Keypad nonaktif saat terkunci.
- Overlay scanline CRT dihapus.
- Lockout 30 detik setelah 6 kali salah menampilkan `AppDitherBar` yang menyusut (merah) plus teks sisa detik, menggantikan teks `SYSTEM LOCKED`.
- Tautan bantuan: tersembunyi saat belum pernah salah, `Forgot PIN?` muncul setelah minimal 1 kali salah, dan berubah menjadi CTA emas `Reset PIN` saat terkunci. **BREAKING (perilaku)**: sebelumnya tautan hanya muncul saat terkunci.
- `ForgotPinScreen` memakai tata letak peringatan: ikon `Pixel.warningbox` merah, judul `Erase data & reset PIN?`, kartu "WHAT WILL BE ERASED" berisi 3 poin, kolom konfirmasi `DELETE`, tombol `Erase & Reset PIN` (nonaktif sampai `DELETE` diketik) dan tombol batal `Cancel · Keep my data`. Logika reset tidak berubah.
- Perbarui `pin_screens_test.dart` (teks dan finder lama berubah) dan tambah test untuk slot, aturan tautan, lockout bar, dan mark.
- Di luar scope: biometrik (sel kiri-bawah keypad hanya dikosongkan), Auto-lock (2C), perubahan logika PIN/verifikasi/hash, perubahan skema Drift.

## Capabilities

### New Capabilities
- `pin-lock-screen`: tampilan dan perilaku layar PIN (unlock, set PIN, reset PIN): slot dan keypad, status error, lockout dengan hitung mundur, aturan kapan tautan bantuan tampil, dan konfirmasi reset berpagar `DELETE`.

### Modified Capabilities
<!-- Tidak ada: belum ada spec auth/PIN yang ada. -->

## Impact

- Kode: `lib/features/auth/presentation/widgets/{pin_scaffold,pin_pad,pin_prompt}.dart`, `screens/{unlock_pin,set_pin,forgot_pin}_screen.dart`; widget mark baru (`core/widgets` atau `auth/presentation/widgets/`, diputuskan di design.md).
- Test: `test/features/auth/pin_screens_test.dart` (diubah), test baru untuk mark dan slot.
- Dependensi dan skema: tidak ada. Kontras tombol danger merah di keypad hilang bersama tombolnya.
