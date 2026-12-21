# Design

## Context

Lihat proposal.md. `TransactionsController.create` dan `createTransfer` masih ada beserta validasi transfer di service. `TransactionFormSheet` hanya untuk edit (~950 baris) dan memuat editor nominal, kursor blok, dan editor keterangan sebagai widget privat. Form tambah lama ada di riwayat git (`cc9e224~1`) sebagai acuan perilaku, bukan untuk disalin.

## Goals / Non-Goals

**Goals:** jalur entri berbasis ketukan yang memakai logika simpan dan komponen yang sudah ada.

**Non-Goals:** mengubah sheet edit atau layar `new entries`; tombol nominal cepat dan saran nominal sering dipakai; templat; memasukkan preferensi mode ke backup.

## Decisions

- **Sheet terpisah `EntryFormSheet`**, bukan menambah mode "baru" ke `TransactionFormSheet`: tata letaknya beda (chip vs baris ledger) dan sheet edit sudah besar. Editor nominal, kursor, dan editor keterangan dipindah menjadi widget bersama di `presentation/screens/widgets/entry/`; tes sheet edit harus tetap lulus tanpa diubah.
- **Preferensi milik `transactions`** (`EntryMode` di `domain/models`, repository tipis ke `CacheStore` kunci `entry_mode`, service, provider), mengikuti pola auto-lock. `settings` hanya menampilkan.
- **`AppShell._onAdd` bercabang** menurut provider mode; tanggal awal tetap dari `addTransactionInitialDate`, null jatuh ke `rangeFilterProvider.defaultEntryDate`.
- **Chip kategori dan rekening berwarna** seperti di data: varian warna opsional pada `AppSelectChip` atau chip lokal; chip terpilih harus jelas berbeda dan teksnya berkontras >= 4,5:1.
- **Pesan di dalam sheet**, bukan snackbar, untuk galat dan hitungan `N saved`: snackbar tertutup oleh sheet modal. `Transaction saved` setelah `Save` memakai snackbar karena sheet sudah tertutup.
- **Numpad di dock** seperti sheet edit: saat terbuka, tombol simpan diganti `Done` milik numpad.
- **Perlindungan isian** lewat `PopScope` dan menonaktifkan geser tutup, memakai `showAppConfirm`.

## Risks / Trade-offs

- [Dua jalur entri harus dirawat] → keduanya lewat service yang sama; aturan kategori aktif diuji di keduanya.
- [Banyak kategori membuat sheet panjang] → isi sheet digulir, dock tetap di bawah; uji lebar 320.
- [Memindah widget merusak sheet edit] → pindahkan dulu tanpa perubahan perilaku, jalankan tes.
