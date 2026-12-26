# Proposal: import-transaction-history

## Why

Scan yang ada membaca satu bukti pembayaran per gambar. Bila pengguna lupa mencatat beberapa hari, bukti satu per satu jarang tersimpan, sedangkan layar riwayat di aplikasi bank memuat sekitar sebelas transaksi dalam satu screenshot. Saat ini gambar itu tampil sebagai `Couldn't read this image`.

## What Changes

- Screenshot riwayat Bank Jago dibaca menjadi daftar transaksi: keterangan, nominal, tanggal, dan jenisnya.
- Kartu hasilnya berupa daftar bercentang. Pengguna memilih baris yang ditambahkan dan dapat mengganti jenis tiap baris menjadi pengeluaran, pemasukan, atau transfer.
- Aplikasi tidak menebak yang meragukan: nominal tanpa tanda tidak tercentang, dan `Top up` menjadi transfer yang meminta rekening lawan.
- Transaksi yang sudah tercatat, atau terbaca dua kali dari screenshot yang tumpang tindih, tidak tercentang dan diberi tanda.
- Baris yang terpotong di tepi gambar tidak ditambahkan dan disebut di kartu.
- Tidak berubah: pembacaan bukti pembayaran dan struk, pemilih gambar, penyimpanan lewat `new entries`, database, dan backup.

## Capabilities

### New Capabilities

Tidak ada.

### Modified Capabilities

- `payment-image-import`: membaca riwayat Bank Jago, memilih baris, jenis baris, dan penandaan yang sudah tercatat per baris.

## Impact

- `features/transactions`: model hasil scan, pembaca riwayat baru, penyusun baris (pemasukan dan transfer), service, DAO (hitungan transaksi per tanggal), controller, dan sheet hasil.
- Fixture baru dari keluaran asli ML Kit dan Vision dengan semua nama dan nominal diganti.
- Tanpa paket baru, perubahan native, izin, skema database, atau backup.
- Di luar cakupan: riwayat GoPay, DANA, dan BCA (menunggu contoh gambar), kamera, dan biaya admin pada baris riwayat.
