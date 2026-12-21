# Spec Delta

## MODIFIED Requirements

### Requirement: Sisa periode yang minus
Bila basis periode lebih dari nol dan sisa periode bernilai negatif, termasuk karena tabungan periode melebihi basis, Home SHALL menampilkan berapa sisa itu kurang, dengan warna peringatan, alih-alih angka per hari yang negatif.

#### Scenario: Pengeluaran melewati basis
- **GIVEN** basis Rp 6.000.000, tanpa tabungan, dan expense periode Rp 6.250.000
- **WHEN** Home menampilkan periode itu
- **THEN** hero card menampilkan bahwa pengeluaran lewat Rp 250.000 dalam warna peringatan
- **AND** tidak ada angka per hari yang negatif

#### Scenario: Target tabungan melebihi basis
- **GIVEN** basis Rp 1.000.000, target tabungan Rp 1.500.000, dan belum ada expense
- **WHEN** Home menampilkan periode itu
- **THEN** hero card menampilkan lewat Rp 500.000 dalam warna peringatan

## ADDED Requirements

### Requirement: Periode tanpa uang
Bila basis periode yang dipilih nol (gaji kosong atau nol dan belum ada pemasukan), hero SHALL menampilkan judul `Spending this period`, total expense periode, dan tautan `Set salary` ke daftar periode, tanpa angka per hari, sisa, atau warna peringatan. Total itu SHALL mengikuti tombol samarkan saldo. Elemen hero lainnya SHALL tetap seperti biasa.

#### Scenario: Pengeluaran pertama pengguna baru
- **GIVEN** periode tanpa gaji dan satu expense Rp 18.000, saldo terbuka
- **WHEN** Home ditampilkan
- **THEN** hero menampilkan `Spending this period`, `Rp 18.000`, dan `Set salary`, tanpa `Over budget`

#### Scenario: Setelah gaji diisi
- **GIVEN** periode tanpa gaji
- **WHEN** pengguna mengisi gaji periode itu
- **THEN** hero kembali menampilkan angka per hari

#### Scenario: Ringkasan grid
- **GIVEN** basis periode berjalan nol
- **WHEN** grid ringkasan dibuka
- **THEN** angka Home tampil `--`
