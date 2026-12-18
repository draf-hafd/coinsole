## 1. Aturan dan pengaturan

- [x] 1.1 Tambah `AutoLockOption` (durasi dan label) dan fungsi murni `shouldLock` di domain `auth` + test tabel (tiap opsi, tepat di batas, `pausedAt` null, `off`)
- [x] 1.2 Tambah layanan baca/tulis opsi lewat `CacheStore` (nilai awal `oneMinute`, nilai tak dikenal jatuh ke nilai awal) + `nowProvider` + test
- [x] 1.3 Tambah `AutoLockController` (Notifier opsi, `onPaused`/`onResumed`, `suspendWhile`) yang mengunci lewat `authControllerProvider` hanya bila PIN `true` + test (1 min: 30 dtk tidak kunci, 2 mnt kunci; `immediately` kunci saat paused; `off`; tanpa PIN; sudah terkunci; `suspendWhile` bersarang)

## 2. Integrasi

- [x] 2.1 Hubungkan `main.dart` (`paused`/`resumed`) ke `AutoLockController` tanpa mengubah flush backup dan pemuatan hari yang ada; test lifecycle tingkat widget dengan jam palsu
- [x] 2.2 Bungkus alur login Google di `backup_controller.connect()` dengan `suspendWhile` + test (Immediately tidak mengunci selama connect, berlaku lagi sesudahnya)

## 3. Tampilan Settings

- [x] 3.1 Baris `Auto-lock` di kartu Security: nilai emas + chevron, tersembunyi tanpa PIN; perbarui test lama `Auto-lock redup, bernilai Off, dan tidak bereaksi`
- [x] 3.2 Sheet pilihan `docked` `Auto-lock` (empat baris, pilihan berlaku ditandai, tanpa tombol utama, memilih menyimpan dan menutup) + test; pastikan `AppBottomSheetFrame` mendukung isi tanpa tombol utama

## 4. Penutup

- [x] 4.1 Perbarui `CLAUDE.md` (auth: pengaturan auto-lock, `AutoLockController`, aturan `shouldLock`) dan `docs/superpowers/progress.md` (2C)
- [x] 4.2 Bandingkan baris dan sheet dengan `07_settings_flow.png`, catat selisih; `flutter analyze` dan `flutter test` penuh hijau
- [x] 4.3 Cek manual pengguna di perangkat: pilih tiap opsi, background lalu kembali (di bawah dan di atas batas), `Immediately`, `Off`, tanpa PIN, menghubungkan Google Sheets pada `Immediately` (dicentang setelah pengguna mengonfirmasi)
