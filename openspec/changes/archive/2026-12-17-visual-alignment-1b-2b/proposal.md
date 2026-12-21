# Proposal

## Why

Setelah fase 1B dan 2B-1 diuji manual, tiga tampilan terlihat berbeda dari mockup (`02_home_flow.png` bagian tengah dan `07_settings_flow.png`): card grid perintah bento (sudut membulat dan border gelap, mockup bersudut siku dengan bingkai emas), kartu Backup (susunan, warna ikon, tombol), dan gaya kartu hub Settings (border dan garis pemisah). Penyebabnya, spec fase tersebut ditulis dari teks HANDOFF tanpa mencocokkan PNG, dan test tidak menjaga tampilan. Change ini menyamakan ketiganya dengan mockup.

## What Changes

- **Grid perintah bento:** panel bersudut siku (radius kartu) dengan bingkai emas, selebar bar (rata kiri-kanan dengan bar), sel bersudut siku, sel aktif diberi titik emas bulat sebelum nama (nama tetap putih) dan bingkai emas tipis, footer `Lock app (PIN)`.
- **Kartu hub Settings:** kartu `DATA`, `BACKUP`, `SECURITY` tanpa border (hanya permukaan kartu), garis pemisah baris berwarna `#222225` yang inset (sejajar isi, tidak sampai tepi kartu), ikon baris memakai warna sekunder (Lock App emas, Reset PIN merah beserta judulnya merah).
- **Kartu Backup:** ikon awan hijau, judul `Google Sheets` dengan email kecil redup di bawahnya, status hijau rata kanan pada baris yang sama (`Synced · 2m`, waktu relatif), garis pemisah sebelum `Auto-backup`, tombol `Backup Now` (permukaan gelap, teks emas, border emas redup) dan `Restore` (latar kanvas, teks sekunder, border abu) tanpa ikon dan sejajar; tombol `Disconnect` bergaya danger selebar penuh di bagian paling bawah kartu.
- `AppCard` menjadi tanpa border secara default di seluruh aplikasi (sesuai mockup: permukaan kartu datar `#171719` di atas kanvas); parameter `bordered: true` tersedia untuk kartu yang memang butuh garis (mis. kartu di atas permukaan lain). Kartu di layar Home, History, Chart, dan lainnya dibandingkan dengan mockup masing-masing dan hanya gaya kartunya (border, radius, isi permukaan) yang disamakan; isi dan tata letak layar tidak didesain ulang (itu fase 3 dan 5). `AppButton` mendapat dua varian baru untuk dua tombol Backup.
- Tambah test yang menjaga hal-hal tampilan yang bisa diuji (radius dan warna border panel grid, penanda sel aktif, teks footer, label waktu relatif, urutan elemen kartu Backup).
- Di luar scope: desain ulang isi layar Home/History/Chart (fase 3 dan 5), gestur swipe pada bar, teks `Rp 362k / day` dan `% pace` (tetap `Rp 362,1 rb/day` dan `% used`), Auto-lock berfungsi (2C), desain ulang sub-view Accounts (2B-2).

## Capabilities

### New Capabilities
<!-- Tidak ada -->

### Modified Capabilities
- `shared-ui`: persyaratan baru untuk gaya kartu bersama (tanpa border secara default).
- `settings-hub`: kartu Backup (susunan, label waktu relatif, `Disconnect` selebar penuh di bawah) dan persyaratan baru untuk gaya kartu hub.
- `command-bar`: persyaratan baru untuk tampilan card grid perintah.

## Impact

- Kode: `lib/core/widgets/app_command_bar.dart` (`AppCommandGrid`, posisi panel di `AppShell` pada `app_router.dart`), `lib/core/widgets/app_card.dart` (default tanpa border) dan semua pemakai `AppCard` (26 pemakaian di 17 berkas: dashboard, budgets, accounts, chart, transactions, backup, auth, bottom sheet), `lib/core/widgets/app_button.dart` (dua varian), `lib/features/settings/presentation/screens/settings_screen.dart` dan `widgets/settings_row.dart`, `lib/features/backup/presentation/screens/widgets/backup_section.dart`.
- Test: `app_command_bar_test.dart`, `settings_screen_test.dart`, `backup_section_test.dart` (disesuaikan dan ditambah).
- Dependensi, skema database, dan perilaku fungsional tidak berubah.
