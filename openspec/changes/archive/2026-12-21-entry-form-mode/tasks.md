# Tasks

## 1. Preferensi dan Settings

- [x] 1.1 `EntryMode` + repository `CacheStore` + service + provider; verifikasi unit test nilai awal, tak dikenal, dan tersimpan
- [x] 1.2 Kartu `ENTRY` dan sheet pilihan di Settings; verifikasi widget test urutan kartu dan ganti mode

## 2. Komponen sheet

- [x] 2.1 Pindahkan editor nominal, kursor blok, dan editor keterangan ke `widgets/entry/`; verifikasi tes sheet edit lulus tanpa diubah
- [x] 2.2 `EntryFormSheet` untuk pengeluaran dan pemasukan: jenis, nominal + numpad, keterangan, chip rekening dan kategori, tanggal; verifikasi widget test skenario `Isi sheet entri` dan `Pilihan lewat chip` (termasuk tanpa arsip)
- [x] 2.3 Transfer dan biaya admin; verifikasi tes tersimpan dengan baris biaya admin dan `Transfer` tersembunyi bila rekening kurang dari dua

## 3. Simpan dan sambungan

- [x] 3.1 Validasi, `Save`, pesan galat di sheet; verifikasi widget test
- [x] 3.2 `Save & add more` dengan hitungan tersimpan dan isian yang dipertahankan; verifikasi widget test dua entri beruntun
- [x] 3.3 Konfirmasi tutup dan tanpa geser tutup; verifikasi widget test
- [x] 3.4 `AppShell` membuka sheet atau capture sesuai mode, dengan tanggal awal yang sama; verifikasi router test kedua mode
- [x] 3.5 Getar ringan pada numpad dan pilihan di sheet entri; verifikasi tes dengan mock channel haptic

## 4. Penutup

- [x] 4.1 Perbarui `CLAUDE.md` (mode entri, `EntryFormSheet`, widget bersama); verifikasi isinya cocok dengan kode
- [x] 4.2 Tes lebar 320 tanpa overflow, `flutter analyze` bersih, `flutter test` lulus, `openspec validate entry-form-mode --strict` lulus
- [x] 4.3 Uji manual oleh pengguna di HP: ganti mode, entri pengeluaran, pemasukan, transfer, `Save & add more`, tutup dengan isian
