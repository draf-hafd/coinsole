# Spec Delta

## ADDED Requirements

### Requirement: Scan dari sheet entri
Header sheet `New entry` SHALL memuat tombol scan (area ketuk minimal 44 poin, label semantik `Scan receipt`) yang menutup sheet, membuka layar `new entries` dengan tanggal awal yang sama, dan langsung membuka pemilih gambar. Bila sheet berisi isian yang belum disimpan, konfirmasi yang sama seperti saat menutup sheet SHALL tampil lebih dulu. Mode entri SHALL NOT berubah.

#### Scenario: Sheet kosong
- **GIVEN** mode entri `Form` dan sheet belum berisi isian
- **WHEN** pengguna mengetuk tombol scan
- **THEN** sheet menutup, `new entries` terbuka, dan pemilih gambar tampil

#### Scenario: Ada isian
- **GIVEN** nominal sudah diisi
- **WHEN** pengguna mengetuk tombol scan lalu membatalkan konfirmasi
- **THEN** sheet tetap terbuka dengan isiannya

#### Scenario: Mode tetap
- **GIVEN** mode entri `Form`
- **WHEN** pengguna selesai memindai dan menyimpan
- **THEN** mengetuk prompt tambah berikutnya tetap membuka sheet `New entry`
