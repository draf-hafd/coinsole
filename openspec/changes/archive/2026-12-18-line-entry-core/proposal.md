## Why

Fase 4 mengganti form tambah transaksi dengan layar `new entries` bergaya terminal: satu baris teks = satu transaksi, beberapa tanggal dalam satu sesi. Layar itu bergantung pada inti yang belum ada: pembaca baris, penentuan tanggal/rekening/kategori per baris, dan penyimpanan banyak baris sekaligus. Inti ini dibangun lebih dulu tanpa tampilan agar aturannya teruji rapat sebelum UI ditulis (change `terminal-capture-screen` menyusul).

## What Changes

- Pembaca baris murni (tanpa UI, tanpa database): mengenali baris tanggal (`11`, `11/06`, `11/06/26`, `11/06/2026`), penanda jenis `+`/`-`, nominal (`18`, `18k`, `5jt`, `1,5jt`, `18.500`), rekening, transfer (`bca > gopay 100`), dan biaya admin (`adm 2,5`), beserta masalah per baris (tanpa harga, tanggal tidak valid, perlu tujuan, rekening sama).
- Penentu hasil per sesi: tanggal diwarisi dari judul blok (baris di atas judul pertama memakai hari ini), rekening bawaan, saran kategori dari riwayat transaksi, status tiap baris (`ok`, `transfer`, `perlu kategori`, dan masalah lain), hitungan `OK`/`FIX`, dan net sesi.
- Saran kategori diambil dari riwayat transaksi yang sudah ada (kategori terbaru untuk nama barang dan jenis yang sama). **Tidak ada tabel baru dan tidak ada skema v7**: backup, restore, wipe, dan Forgot PIN tidak berubah.
- Penyimpanan banyak baris dalam satu operasi atomik: semua baris siap tersimpan atau tidak ada sama sekali; baris yang belum siap tetap tidak tersimpan.
- Tidak ada perubahan tampilan. Form transaksi lama dan titik masuknya tetap seperti sekarang sampai change layar selesai.

## Capabilities

### New Capabilities
- `line-entry-parser`: tata bahasa baris (tanggal, jenis, nominal, rekening, transfer, biaya admin) dan masalah yang dikenali.
- `line-entry-resolution`: tanggal blok, rekening bawaan, saran kategori dari riwayat, status baris, hitungan dan net sesi.
- `line-entry-save`: penyimpanan atomik baris siap, termasuk transfer dengan biaya admin.

### Modified Capabilities
<!-- tidak ada -->

## Impact

- Kode baru di `features/transactions/` (domain model baris, parser dan resolver murni di `application/services/`, metode DAO/service untuk saran kategori, rekening terakhir, dan simpan batch).
- Tidak menyentuh `core/database` (skema tetap 6), backup, auth, atau layar mana pun.
- Test: unit parser dan resolver (banyak contoh kalimat), test DAO/service dengan database dalam memori.
