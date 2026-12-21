# Proposal

## Why

Menghapus kategori yang sudah dipakai membuat transaksi lamanya kehilangan nama dan warna. Lebih buruk, ID kategori yang dihapus bisa dipakai ulang oleh kategori baru, sehingga transaksi lama diam-diam pindah ke kategori itu.

## What Changes

- Menghapus kategori yang sudah dipakai transaksi menjadi **arsip**; yang belum pernah dipakai tetap dihapus permanen.
- Sub-view Categories mendapat bagian `ARCHIVED` dengan tombol `Restore`, seperti rekening.
- Kategori arsip hilang dari semua pilihan (entri baru, edit, form budget) dan tidak lagi dikenali di teks, tetapi riwayat, chart, dan Home tetap memakai nama dan warnanya.
- Budget periode berjalan dan lama tetap ada; periode baru tidak menyalin budget kategori arsip.
- Membuat atau mengganti nama kategori menjadi nama kategori arsip ditolak.
- Skema database naik ke 7: kolom arsip pada kategori, dan pembersihan `category_id` yang menunjuk kategori yang sudah tidak ada.
- Backup menyertakan status arsip; backup lama tetap bisa di-restore.

## Capabilities

### New Capabilities

Tidak ada.

### Modified Capabilities

- `category-management`: hapus menjadi arsip atau hapus, bagian arsip dan pemulihan, nama kembar, pelestarian data.
- `period-budget`: form budget dan penyalinan budget mengabaikan kategori arsip.
- `transaction-edit`: daftar kategori tanpa arsip, kategori arsip pada transaksi lama tetap tampil.
- `capture-screen`: kategori arsip tidak dikenali dan tidak ditawarkan.
- `line-entry-resolution`: saran kategori mengabaikan arsip.
- `settings-hub`: ringkasan hanya menghitung kategori aktif.

## Impact

`core/database` (tabel `categories`, migrasi 7, restore), `features/categories`, `features/budgets`, `features/transactions` (capture, saran, sheet edit), `features/backup`, `features/settings`. Tidak ada paket baru.
