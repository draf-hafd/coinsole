## MODIFIED Requirements

### Requirement: Prompt membuka form tambah transaksi
Mengetuk prompt atau tombol return-nya SHALL membuka layar `new entries` dengan tanggal awal yang sama seperti perilaku tombol tambah sebelumnya (mengikuti tab aktif). Prompt SHALL punya label aksesibilitas "Add transaction".

#### Scenario: Ketuk prompt
- **WHEN** pengguna mengetuk prompt
- **THEN** layar `new entries` terbuka

#### Scenario: Pembaca layar
- **WHEN** layanan aksesibilitas membaca prompt
- **THEN** prompt terbaca sebagai tombol berlabel "Add transaction"
