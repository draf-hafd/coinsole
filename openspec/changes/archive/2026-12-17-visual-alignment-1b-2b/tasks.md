# Tasks

## 1. Komponen bersama

- [x] 1.1 Tambah parameter `bordered` (default `true`) pada `AppCard`, dan dua varian `AppButtonVariant.accent` serta `AppButtonVariant.inset` pada `AppButton` dengan warna sesuai design #4; verifikasi dengan widget test (card tanpa border tidak punya border, card default tetap berborder, tombol accent/inset memakai face, label, dan border yang benar, tombol nonaktif tetap redup) dan `flutter test test/core/widgets` hijau.

## 2. Grid perintah bento

- [x] 2.1 Ubah `AppCommandGrid`: panel `radiusCard` dengan bingkai emas 1,5, sel `radiusCard`, titik emas bulat 8x8 sebelum nama pada sel aktif (nama `textPrimary`, border sel aktif `goldBorder`), footer `Lock app (PIN)`, dan margin horizontal disamakan dengan inset isi bar lewat satu konstanta bersama; bandingkan hasil render dengan mockup tengah `02_home_flow.png` dan lampirkan selisih yang tersisa dalam laporan; verifikasi dengan widget test (radius dan warna bingkai panel, hanya sel aktif bertitik, teks footer, lebar panel sama dengan lebar bar) dan `app_command_bar_test.dart` serta `settings_routes_test`/`app_shell_sheets_test` tetap hijau.

## 3. Hub Settings

- [x] 3.1 Ubah `SettingsRow` (pemisah inset `surfaceVariant`, ikon default `textSecondary`, parameter `titleColor`) dan pakai `AppCard(bordered: false)` untuk kartu DATA dan SECURITY di `settings_screen.dart`; `Lock App` berikon emas, `Reset PIN` ikon dan judul merah; verifikasi dengan widget test (kartu tanpa border, pemisah inset tidak menyentuh tepi, warna ikon dan judul baris Security) dan `settings_screen_test.dart` hijau.
- [x] 3.2 Susun ulang `BackupSection` terhubung sesuai design #5 (ikon awan hijau, `Google Sheets` + email, status hijau rata kanan, pemisah, `Auto-backup`, `Backup Now`/`Restore` memakai varian accent/inset tanpa ikon, `Disconnect` danger selebar penuh di bawah) dengan `AppCard(bordered: false)`, plus fungsi `relativeSyncLabel` (design #6); verifikasi dengan unit test `relativeSyncLabel` (null, kurang dari semenit, menit, jam, hari, lebih dari 30 hari) dan widget test urutan elemen, label `Synced · 2m`, dan `Disconnect` selebar kartu berada di bawah tombol lain; `flutter test test/features/backup` hijau, termasuk skenario banner restore, dan sertakan perbandingan dengan `07_settings_flow.png` dalam laporan.

## 4. Semua kartu mengikuti mockup

- [x] 4.1 Ubah default `AppCard.bordered` menjadi `false`, hapus argumen `bordered: false` yang kini berlebihan (hub Settings dan Backup), dan periksa semua 26 pemakaian `AppCard` di 17 berkas: kartu di atas kanvas dibiarkan datar, kartu di atas permukaan lain (bottom sheet, dialog, kartu bersarang) diberi `bordered: true` atau latar kontras; verifikasi dengan `app_card_test` (default tanpa border, `bordered: true` berborder), `flutter test` hijau, dan daftar singkat setiap pemakaian beserta keputusannya dalam laporan.
- [x] 4.2 Bandingkan gaya kartu di layar Home (`02_home_flow.png`: Accounts, Budget, Recent, hero), History (`04_history_flow.png`), dan Chart (`06_chart_flow.png`) dengan PNG-nya (buka dengan Read): sesuaikan hanya border, radius, dan isi permukaan kartu, bukan isi atau tata letak layar; laporkan selisih yang tersisa per layar (yang termasuk desain ulang fase 3 dan 5 dicatat, tidak dikerjakan); verifikasi `flutter test` hijau dan test radius/border yang relevan ditambah.

## 5. Dokumen dan verifikasi akhir

- [x] 5.1 Perbarui `CLAUDE.md` (daftar `AppButton` varian bertambah menjadi 9; `AppCard` punya opsi `bordered`) dan `docs/superpowers/progress.md` bila perlu; verifikasi dengan membaca diff dokumen.
- [x] 5.2 Jalankan `flutter analyze` dan `flutter test` penuh; verifikasi analyze bersih dan semua test hijau (sebelumnya 663), lalu cek manual oleh pengguna di perangkat dengan membandingkan layar dengan mockup: card grid bento, kartu Backup (terhubung dan belum terhubung), dan hub Settings. Jangan menjalankan `dart format` ke seluruh proyek dan jangan menyentuh `Package.resolved`.

## Workflow follow-up

- Arsipkan change ini hanya setelah uji manual oleh pengguna selesai.
