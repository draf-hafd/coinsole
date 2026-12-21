# Spec Delta

## MODIFIED Requirements

### Requirement: Kategori dikelompokkan per jenis
Layar Categories SHALL menampilkan kategori dalam kartu terpisah per jenis dengan label `EXPENSE · n` dan `INCOME · n`, dengan n adalah jumlah kategori jenis itu. Kartu jenis `both` berlabel `BOTH · n` SHALL tampil hanya bila ada kategori berjenis `both`. Tiap baris SHALL menampilkan kotak warna kategori, nama kategori, dan penanda `›`. Kartu tanpa isi SHALL NOT ditampilkan.

#### Scenario: Kategori bawaan
- **GIVEN** ada 10 kategori expense dan 2 kategori income
- **WHEN** layar Categories dibuka
- **THEN** tampil kartu `EXPENSE · 10` berisi 10 baris dan kartu `INCOME · 2` berisi 2 baris, tanpa kartu `BOTH`

#### Scenario: Ada kategori both
- **GIVEN** ada 1 kategori berjenis `both`
- **WHEN** layar Categories dibuka dengan filter All
- **THEN** tampil kartu `BOTH · 1` setelah kartu INCOME

#### Scenario: Belum ada kategori
- **GIVEN** tidak ada kategori
- **WHEN** layar Categories dibuka
- **THEN** tampil petunjuk kosong `No categories yet`
