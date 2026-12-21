# Spec Delta

## MODIFIED Requirements

### Requirement: Prompt membuka form tambah transaksi
Mengetuk prompt atau tombol return-nya SHALL membuka layar `new entries` pada mode entri `Terminal`, atau sheet `New entry` pada mode `Form`, dengan tanggal awal yang sama seperti perilaku tombol tambah sebelumnya (mengikuti tab aktif). Prompt SHALL punya label aksesibilitas "Add transaction".

#### Scenario: Ketuk prompt
- **GIVEN** mode entri `Terminal`
- **WHEN** pengguna mengetuk prompt
- **THEN** layar `new entries` terbuka

#### Scenario: Pembaca layar
- **WHEN** layanan aksesibilitas membaca prompt
- **THEN** prompt terbaca sebagai tombol berlabel "Add transaction"

#### Scenario: Mode Form
- **GIVEN** mode entri `Form`
- **WHEN** pengguna mengetuk prompt
- **THEN** sheet `New entry` terbuka di atas tab aktif
