# Spec Delta

## MODIFIED Requirements

### Requirement: Hero card mengikuti periode yang dipilih
Isi hero SHALL mengikuti pilihan di pemilih periode pada header Home: sisa per hari untuk periode berjalan, hasil akhir (sisa atau lebih) beserta rata-rata expense per hari untuk periode yang sudah lewat, basis dikurangi tabungan periode lalu dibagi seluruh hari periode untuk periode yang belum mulai, dan ajakan membuat periode gaji bila tidak ada periode yang mencakup hari ini.

#### Scenario: Periode yang sudah lewat
- **GIVEN** pemilih periode memilih periode 30 hari yang sudah selesai dengan basis Rp 5.000.000, expense Rp 4.500.000, dan tanpa tabungan
- **WHEN** Home menampilkan periode itu
- **THEN** hero menampilkan sisa Rp 500.000 dan rata-rata Rp 150.000 per hari, bukan sisa per hari

#### Scenario: Periode yang belum mulai
- **GIVEN** pemilih periode memilih periode 30 hari yang belum mulai, dengan Salary Amount Rp 6.000.000, tanpa target tabungan, dan belum ada transaksi
- **WHEN** Home menampilkan periode itu
- **THEN** hero menampilkan Rp 200.000 per hari dan 30 hari

#### Scenario: Periode yang belum mulai dengan target tabungan
- **GIVEN** pemilih periode memilih periode 30 hari yang belum mulai, dengan Salary Amount Rp 6.000.000, target tabungan Rp 1.500.000, dan belum ada transaksi
- **WHEN** Home menampilkan periode itu
- **THEN** hero menampilkan Rp 150.000 per hari dan 30 hari

#### Scenario: Tidak ada periode untuk hari ini
- **GIVEN** pemilih periode pada mode periode otomatis dan tidak ada periode gaji yang mencakup hari ini
- **WHEN** Home ditampilkan
- **THEN** hero mengajak pengguna membuat periode gaji, dengan jalan ke Settings

#### Scenario: Semua periode
- **WHEN** pemilih periode memilih All Periods
- **THEN** hero tidak menampilkan angka per hari
