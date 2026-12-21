# Design

## Context

Lihat proposal.md. `CategoryDao.delete` menghapus baris kategori beserta budget-nya; `transactions.category_id` tidak punya foreign key, dan `categories.id` adalah rowid tanpa AUTOINCREMENT sehingga ID tertinggi dipakai ulang. Rekening sudah punya pola arsip (`accounts.is_archived`, `AccountRemoval`, bagian `ARCHIVED`).

## Goals / Non-Goals

**Goals:** meniru pola arsip rekening; satu sumber data kategori dengan penyaringan di titik pilihan.

**Non-Goals:** menggabungkan kategori, memperbaiki transaksi yang sudah terlanjur pindah kategori (tidak bisa dideteksi), mencegah nama kembar antar kategori aktif, AUTOINCREMENT atau foreign key.

## Decisions

- **Kolom `categories.is_archived` (default false), `CategoryModel.isArchived` (default false).**
- **`categoriesProvider` tetap memuat semua kategori**; tambah `activeCategoriesProvider`, dan `expense/incomeCategoriesProvider` turun darinya. Alasan: Home, Chart, budget progress, dan baris transaksi butuh nama kategori arsip. Alternatif (provider default hanya aktif) akan menghilangkan nama di tempat yang terlewat.
- **Titik yang menyaring:** capture controller (alias, daftar, state), `suggestCategoryIds` (join `is_archived = 0` di SQL agar jatuh ke transaksi aktif sebelumnya), daftar kategori di sheet edit, form budget (aktif + yang sudah ber-budget di periode itu), `copyFromPreviousPeriod`, ringkasan Settings, dan layar Categories.
- **Form budget wajib tetap memuat kategori arsip ber-budget**, karena simpan mengganti seluruh budget periode; menyembunyikannya akan menghapus budget itu.
- **Keputusan arsip atau hapus di `CategoryService.remove(id)`** yang mengembalikan `deleted`/`archived`; layar menanyakan `isUsed` dulu untuk memilih dialog. "Dipakai" = ada transaksi dengan `category_id` itu. Kategori yang hanya punya budget dihapus permanen beserta budget-nya.
- **Nama kembar arsip ditolak di service** (create dan update) dengan `Failure`, sehingga form menampilkannya lewat jalur galat yang ada.
- **Kategori sistem** tidak bisa diarsipkan (sudah tidak bisa dihapus).
- **Ikon geser tetap tong sampah** untuk semua baris; dialog yang membedakan arsip dan hapus. Alternatif (ikon per baris) butuh query pemakaian tiap baris.

## Migration Plan

`schemaVersion` 7. Langkah `from < 7` (tambah kolom) **harus dijalankan sebelum blok `from < 2`**, karena `adminFeeCategoryId()` di blok itu melakukan `select(categories)` yang sudah mengharapkan kolom baru. Untuk `from < 2` tabel `categories` sudah ada, jadi `addColumn` aman. Setelah semua langkah lain: `UPDATE transactions SET category_id = NULL` untuk ID yang tidak ada di `categories`, dan hapus budget yatim. Pembersihan yang sama dijalankan di akhir `replaceAll` (restore backup lama).

Backup: `is_archived` ditambahkan sebagai kolom terakhir tab `Categories`. `padRow` sudah mengisi kosong untuk backup lama (terbaca aktif); versi lama mengabaikan kolom tambahan. Tidak ada rollback: app versi lama tidak bisa membuka database skema 7.

## Risks / Trade-offs

- [Titik pilihan terlewat sehingga arsip masih muncul] → tes per titik.
- [Transaksi yang dikosongkan kategorinya meminta kategori saat diedit] → perilaku sheet edit yang sudah ada.
- [Kategori arsip yang semua transaksinya lalu dihapus tetap di arsip] → diterima; bisa di-Restore lalu dihapus.
