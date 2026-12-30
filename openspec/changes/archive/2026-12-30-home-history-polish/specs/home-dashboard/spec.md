# Spec Delta

## ADDED Requirements

### Requirement: Hasil periode yang sudah lewat
Untuk periode yang sudah lewat dan punya basis, hero SHALL menampilkan `Rp X left`, atau `Over by Rp X` berwarna peringatan bila sisa periode minus, dengan tabungan periode yang sama seperti periode berjalan (target tetap disisihkan). Di bawahnya tampil `Spent Rp A of Rp B`, dengan B basis dikurangi tabungan periode (paling kecil nol), lalu `Avg Rp C / day · N days`. Saat saldo disamarkan, semua nominal ini SHALL ikut disamarkan dan warna peringatan SHALL NOT tampil.

#### Scenario: Target tabungan tidak terpenuhi
- **GIVEN** periode 27 Nov sampai 25 Des yang sudah lewat, basis Rp 2.865.007, pengeluaran Rp 2.105.052, tabungan Rp 745.000, dan target Rp 1.000.000
- **WHEN** Home menampilkan periode itu dengan saldo terbuka
- **THEN** hero menampilkan `Over by Rp 240.045` berwarna peringatan, `Spent Rp 2.105.052 of Rp 1.865.007`, dan `Avg Rp 72.588 / day · 29 days`

#### Scenario: Masih sisa setelah target
- **GIVEN** periode yang sudah lewat dengan basis Rp 5.000.000, pengeluaran Rp 3.500.000, dan target tabungan Rp 1.000.000
- **WHEN** Home menampilkan periode itu dengan saldo terbuka
- **THEN** hero menampilkan `Rp 500.000 left` dan `Spent Rp 3.500.000 of Rp 4.000.000` tanpa warna peringatan

#### Scenario: Tanpa target
- **GIVEN** periode yang sudah lewat dengan basis Rp 3.000.000, pengeluaran Rp 3.200.000, dan tanpa tabungan
- **WHEN** Home menampilkan periode itu dengan saldo terbuka
- **THEN** hero menampilkan `Over by Rp 200.000` berwarna peringatan

#### Scenario: Saldo disamarkan
- **WHEN** pengguna menyamarkan saldo
- **THEN** sisa, pengeluaran, pembandingnya, dan rata-rata tidak terbaca

#### Scenario: Layar sempit
- **GIVEN** lebar layar 320 poin dan nominal puluhan juta
- **WHEN** hero ditampilkan
- **THEN** setiap baris tetap satu baris tanpa terpotong atau overflow

### Requirement: Saldo rekening di akhir periode
Saat Home menampilkan periode yang sudah lewat, saldo tiap rekening dan total di kartu Accounts SHALL dihitung dari saldo awal ditambah semua transaksi sampai tanggal akhir periode itu, termasuk tanggal tersebut. Judul kartu SHALL diikuti `at <tanggal akhir>`, misalnya `at 25 Dec`. Pada pilihan periode lain saldo SHALL tetap saldo saat ini tanpa penanda. Detail rekening SHALL tetap menampilkan saldo saat ini.

#### Scenario: Transaksi setelah periode
- **GIVEN** periode yang berakhir 25 Desember, saldo BCA Rp 2.000.000 pada tanggal itu, dan pemasukan Rp 800.000 ke BCA pada 26 Desember
- **WHEN** Home menampilkan periode itu
- **THEN** BCA menampilkan Rp 2.000.000, totalnya mengikuti, dan judul kartu memuat `at 25 Dec`

#### Scenario: Transaksi pada hari terakhir
- **GIVEN** pengeluaran dan transfer bertanggal sama dengan tanggal akhir periode
- **WHEN** saldo akhir periode dihitung
- **THEN** keduanya ikut dihitung, transfer mengurangi rekening asal dan menambah rekening tujuan

#### Scenario: Transaksi lama diubah
- **GIVEN** Home menampilkan periode yang sudah lewat
- **WHEN** transaksi di periode itu ditambah, diubah, atau dihapus
- **THEN** saldo akhir periode di kartu ikut berubah

#### Scenario: Kembali ke periode berjalan
- **WHEN** pengguna memilih periode berjalan
- **THEN** kartu menampilkan saldo saat ini tanpa `at`

### Requirement: Tautan History mengikuti periode lewat
Saat Home menampilkan periode yang sudah lewat, `History ›` SHALL membuka History dengan rentang periode itu. Pada pilihan periode lain tautan SHALL membuka History tanpa mengubah rentangnya.

#### Scenario: Periode lewat
- **GIVEN** Home menampilkan periode 27 Nov sampai 25 Des yang sudah lewat
- **WHEN** pengguna menekan `History ›`
- **THEN** History terbuka dengan pemilih `Period` dan rentang `27 Nov – 25 Dec`

#### Scenario: Periode berjalan
- **GIVEN** rentang History masih bawaannya
- **WHEN** pengguna menekan `History ›` dari periode berjalan
- **THEN** History terbuka pada hari ini

## MODIFIED Requirements

### Requirement: Hero terbuka tanpa kartu
Hero SHALL tampil langsung di atas kanvas tanpa permukaan kartu. Baris pertama berisi judul mode di kiri dan `Day N / M` di kanan (hanya untuk periode berjalan). Baris kedua berisi nominal besar dengan tombol mata di sisi kanannya, lalu subline, lalu bar hari. Judul memakai huruf kalimat, misalnya `Today's allowance`, `Daily allowance`, `Period result`, `Over budget`, atau `Balance · all periods`.

#### Scenario: Periode berjalan
- **GIVEN** hari ke-13 dari 30, sisa per hari Rp 362.111, 18 hari tersisa, sisa Rp 6.518.000
- **WHEN** Home ditampilkan dengan saldo terbuka
- **THEN** hero menampilkan `Today's allowance` dan `Day 13 / 30` pada baris pertama
- **AND** nominal `Rp 362.111 / day` dengan tombol mata di kanannya
- **AND** subline `18 days left · Rp 6.518.000 left`

#### Scenario: Tanpa permukaan kartu
- **WHEN** Home ditampilkan
- **THEN** hero tidak memiliki warna latar kartu maupun garis tepi

#### Scenario: Mode selain periode berjalan
- **GIVEN** filter memilih periode yang sudah lewat
- **WHEN** Home ditampilkan
- **THEN** hero menampilkan judul `Period result` dengan `Ended` di kanan, tanpa `Day N / M` dan tanpa bar hari

#### Scenario: Tanpa periode untuk hari ini
- **GIVEN** tidak ada periode gaji yang mencakup hari ini
- **WHEN** Home ditampilkan
- **THEN** hero tetap menampilkan ajakan membuat periode dengan tombol menuju Settings, tanpa permukaan kartu
