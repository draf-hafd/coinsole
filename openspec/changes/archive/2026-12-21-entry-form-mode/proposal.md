# Proposal

## Why

Sejak redesign, transaksi baru hanya bisa dicatat dengan mengetik di layar `new entries`. Pengguna yang lebih suka memilih lewat tombol tidak punya jalur itu.

## What Changes

- Settings mendapat kartu `ENTRY` dengan pilihan `Add transaction`: `Terminal` (bawaan) atau `Form`.
- Pada mode `Form`, prompt `add transaction...` membuka sheet entri berbasis ketukan: jenis, nominal dengan numpad, keterangan, chip rekening dan kategori, tanggal; transfer dengan biaya admin.
- Sheet punya `Save` (simpan lalu tutup) dan `Save & add more` (simpan lalu lanjut mengisi).
- Mode `Terminal` dan sheet edit transaksi tidak berubah.

## Capabilities

### New Capabilities

- `entry-form`: pencatatan transaksi baru lewat sheet berbasis ketukan dan pilihan mode entri.

### Modified Capabilities

- `command-bar`: prompt membuka layar sesuai mode entri.
- `capture-screen`: layar `new entries` dibuka dari prompt hanya pada mode `Terminal`.
- `settings-hub`: hub berisi empat kartu, termasuk `ENTRY`.

## Impact

`features/transactions` (sheet entri baru, preferensi mode, widget editor yang dipakai bersama sheet edit), `features/settings`, `core/router`. Preferensi disimpan di `CacheStore`. Tanpa perubahan skema database, backup, atau paket.
