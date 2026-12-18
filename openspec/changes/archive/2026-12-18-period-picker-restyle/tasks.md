## 1. Header docked dengan aksi teks

- [x] 1.1 Ubah `_DockedHeader` agar judul benar-benar di tengah header dan slot `trailing` menerima widget selebar isinya (min 32 x 32); tambah parameter `barrierColor` opsional pada `showAppBottomSheet` bila belum ada. Test: aksi teks `Manage` utuh dan judul tetap di tengah; sheet docked yang ada tidak berubah (test lama hijau).

## 2. Sheet pemilih periode

- [x] 2.1 Pindahkan `_PeriodPickerSheet` ke varian docked: header `Select period` + `Manage`, redup latar 68%, tinggi maks 80%.
- [x] 2.2 Bangun kartu mode cepat (`Current Period`, `All Periods`), chip tahun menurun dengan tahun awal mengikuti pilihan, dan daftar periode terbaru dulu (nama + `CURRENT`, `periodRangeLabel`, `Rp compactBare` atau `—`); baris terpilih bernuansa emas dengan centang.
- [x] 2.3 `Manage`: tutup sheet lalu `push` ke `AppRoutes.salaryPeriods`; pertahankan perilaku memilih (menerapkan lalu menutup), keadaan memuat, gagal, dan tahun kosong.
- [x] 2.4 Perbarui `period_selector_test.dart` untuk semua skenario spec (isi default, All, periode spesifik, ganti tahun, tahun awal, nominal/`—`, lencana, Manage, gagal).

## 3. Perbaikan chip rekening

- [x] 3.1 Ratakan chip kartu Accounts terlipat ke kiri (sejajar dengan teks `Accounts · N`; penyebabnya Wrap/penampungnya terpusat). Test lebar nyata: tepi kiri chip pertama sama dengan tepi kiri judul di 390 poin, dan baris kedua mulai dari x yang sama di 320 poin.

## 4. Penutup

- [x] 4.1 Perbarui `CLAUDE.md` (sheet pemilih periode docked, header docked mendukung aksi teks).
- [x] 4.2 Jalankan `flutter analyze` dan `flutter test` penuh; bandingkan render sheet dengan frame `Home / 4` di `02_home_flow.png` dan catat selisih.
- [x] 4.3 Uji manual pengguna di perangkat: buka sheet dari header, pilih Current/All/periode lama, ganti tahun, `Manage` lalu kembali ke Home.
