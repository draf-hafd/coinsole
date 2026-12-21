# Design

## Context

Lihat proposal.md. `main.dart` dan `wipeAllData` memanggil `seedDefaultCategoriesIfEmpty`, yang hanya bekerja bila tabel kategori kosong. `calculateAllowance` memakai `max(gaji, pemasukan)` sebagai basis, sehingga basis nol dengan expense dianggap minus.

## Goals / Non-Goals

**Goals:** data awal yang langsung bisa dipakai tanpa menyentuh data lama.

**Non-Goals:** onboarding atau wizard; membuat periode otomatis tiap bulan; mengubah kategori pengguna lama.

## Decisions

- **`seedFirstRunData(today)` di `AppDatabase`**, satu transaksi: bila kategori kosong, isi kategori, rekening, dan periode. Dipanggil `main.dart` dan `wipeAllData`. Kategori kosong adalah penanda data baru karena `Admin Fee` tidak bisa dihapus. Alternatif flag di `CacheStore` bisa tidak sinkron dengan database. `seedDefaultCategoriesIfEmpty` tetap ada untuk bagian kategori.
- **Warna kategori** (dari daftar user): Housing & Household `#B5847A`, Groceries `#7D9B76`, Meals & Snacks `#CC7358`, Transport `#4A7C8C`, Selfcare & Health `#A0856C`, Shopping & Hobbies `#9B6B8C`, Digital & Subscriptions `#7B6D8D`, Family & Social `#C1666B`, Other `#8C8C7B`, Admin Fee `#8C6B6B`, Salary `#6B8C5F`, Other Income `#7A8C6B`.
- **Warna:** `Cash` `#7D9B76`, `Bank` `#4A7C8C`; `#C1666B` ditambahkan ke `appColorPalette`.
- **"Tanpa uang" sebagai aturan tampilan** (getter di `DailyAllowance`, `period != null && basis <= 0`), bukan mode tersimpan; kalkulasi tidak berubah. Berlaku juga untuk pengguna lama yang periodenya tanpa gaji.
- **`Set salary` membuka `/settings/salary-periods`** dengan `push`, bukan sheet edit langsung.

## Risks / Trade-offs

- [Data bawaan ikut ter-backup bila pengguna memilih mempertahankan data lokal saat menghubungkan Google] → perilaku pilihan restore tidak berubah; restore mengganti seluruh data.
- [Banyak tes mengandalkan kategori bawaan lama] → perbarui tes bersama daftar.
