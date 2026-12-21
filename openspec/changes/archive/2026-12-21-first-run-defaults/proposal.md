# Proposal

## Why

Setelah pertama kali dipasang atau setelah reset PIN, Home meminta membuat periode dan belum ada rekening, sehingga pengguna harus menyiapkan data dulu sebelum bisa mencatat. Kategori bawaan juga tertinggal dari daftar yang dipakai sekarang.

## What Changes

- Pada data kosong (pertama install dan setelah reset PIN), aplikasi membuat periode bulan berjalan tanpa nominal gaji serta rekening `Cash` dan `Bank`.
- Daftar kategori bawaan diganti: 10 expense (termasuk `Admin Fee`) dan 2 income.
- Home tidak lagi menampilkan `Over budget` saat periode belum punya uang (gaji dan pemasukan nol); diganti total terpakai dan ajakan `Set salary`.
- Data pengguna yang sudah ada tidak berubah.

## Capabilities

### New Capabilities

- `first-run-setup`: data bawaan yang dibuat saat aplikasi mulai dari keadaan kosong.

### Modified Capabilities

- `period-budget`: tampilan hero untuk periode tanpa uang.
- `category-management`: jumlah kategori bawaan.

## Impact

`core/database` (seed, daftar kategori, wipe), `main.dart`, `features/budgets` (hero), `core/router` (angka Home di grid), palet warna. Tanpa perubahan skema, backup, atau paket.
