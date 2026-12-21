# Spec Delta

## MODIFIED Requirements

### Requirement: Ringkasan Categories
Sublabel `Categories` SHALL berbentuk `N expense · N income` dengan jumlah kategori aktif tiap jenis.

#### Scenario: Ringkasan kategori
- **GIVEN** ada 9 kategori expense dan 3 kategori income
- **WHEN** hub dibuka
- **THEN** baris Categories menampilkan `9 expense · 3 income`

#### Scenario: Arsip tidak dihitung
- **GIVEN** 9 kategori expense dengan 1 diarsipkan dan 3 income
- **WHEN** hub dibuka
- **THEN** baris Categories menampilkan `8 expense · 3 income`
