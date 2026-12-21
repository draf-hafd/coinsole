## MODIFIED Requirements

### Requirement: Hero card mengikuti periode yang dipilih
Isi hero SHALL mengikuti pilihan di pemilih periode pada header Home: sisa per hari untuk periode berjalan, rata-rata expense per hari untuk periode yang sudah lewat, basis dikurangi tabungan periode lalu dibagi seluruh hari periode untuk periode yang belum mulai, dan ajakan membuat periode gaji bila tidak ada periode yang mencakup hari ini.

#### Scenario: Periode yang sudah lewat
- **GIVEN** pemilih periode memilih periode 30 hari yang sudah selesai dengan expense Rp 4.500.000
- **WHEN** Home menampilkan periode itu
- **THEN** hero menampilkan rata-rata Rp 150.000 per hari, bukan sisa per hari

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

### Requirement: Privasi angka di hero card
Angka per hari SHALL selalu terlihat. Sisa periode serta nominal In, Out, dan Saved di baris ringkasan hero SHALL mengikuti tombol tampil/samarkan saldo yang sudah ada, yang secara default menyamarkan.

#### Scenario: Home dibuka dalam keadaan tersamar
- **GIVEN** saldo dalam keadaan tersamar
- **WHEN** Home ditampilkan untuk periode berjalan
- **THEN** angka per hari terlihat
- **AND** sisa periode serta nominal In dan Out tampil tersamar

#### Scenario: Pengguna membuka samaran
- **WHEN** pengguna menekan tombol mata
- **THEN** sisa periode serta nominal In dan Out tampil sebagai nominal
