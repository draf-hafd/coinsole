## Why

Layar `new entries` (4B-1) sudah dapat dipakai penuh, tetapi dua bantuan penting dari mockup belum ada: teks banyak baris yang ditempel (petunjuk di layar sendiri menjanjikannya) dan teks petunjuk kontekstual saat sebuah baris butuh tindakan. Saat ini karakter baris baru pada teks tempelan dibuang oleh editor sehingga semuanya menyatu menjadi satu baris panjang.

## What Changes

- Menempel teks banyak baris memecahnya menjadi satu entri per baris, lengkap dengan warna dan status masing-masing; baris tanggal ikut menjadi judul seperti kalau diketik satu per satu; baris kosong pada tempelan dibuang.
- Satu baris petunjuk redup di bawah baris yang berfokus yang berubah menurut kondisinya (rekening saja tanpa tujuan, kategori belum ada, rekening belum ada) dan hilang bila baris tidak bermasalah.
- Tidak termasuk: popover saran saat mengetik dan saran `> transfer` di extra-keys (ruang baris pertama dipakai tombol pilihan; petunjuk kontekstual sudah menuntun ke `>`).

## Capabilities

### New Capabilities
<!-- tidak ada -->

### Modified Capabilities
- `capture-screen`: perilaku tempel banyak baris dan petunjuk kontekstual.

## Impact

- Kode: `capture_line_tile.dart` (pemfilter tempelan), `capture_controller.dart` (aksi tempel), `capture_editor.dart` (petunjuk kontekstual), fungsi murni baru untuk memecah tempelan.
- Test: unit fungsi pemecah, test controller, test widget (tempel, petunjuk) pada lebar 390 dan 320.
- Tidak ada perubahan parser, resolver, simpan, atau skema.
