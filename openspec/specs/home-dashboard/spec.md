# home-dashboard Specification

## Purpose

Mengatur tata letak Home yang terbuka: header dengan brand dan pemilih periode, hero sisa per hari tanpa kartu dengan bar hari berdither, baris ringkasan In/Out/Saved, serta margin Home.

## Requirements

### Requirement: Header Home dengan brand dan pemilih periode
Header Home SHALL tampil langsung di atas kanvas tanpa kartu atau garis: label brand `~$ coinsole.log` di kiri dalam satu baris, dan pemilih periode di kanan. Header SHALL NOT memuat tombol kunci; mengunci aplikasi tersedia di Settings dan di grid bento.

#### Scenario: Header normal
- **WHEN** Home ditampilkan
- **THEN** kiri header berisi teks `~$ coinsole.log` huruf kecil dalam satu baris
- **AND** kanan header berisi pemilih periode
- **AND** tidak ada tombol kunci di header

#### Scenario: Layar sempit
- **GIVEN** lebar layar 320 poin
- **WHEN** Home ditampilkan
- **THEN** label brand tetap satu baris dan pemilih periode tidak terpotong

### Requirement: Pemilih periode terbuka
Pemilih periode SHALL menampilkan nama periode terpilih berwarna emas di atas rentang tanggal berwarna redup rata kanan, diikuti chevron emas, tanpa kotak atau garis. Menekannya SHALL membuka sheet pilihan periode yang sudah ada, dan chevron SHALL berbalik arah selama sheet terbuka. Untuk All Periods, rentang tanggal SHALL tidak tampil. Area ketuk SHALL minimal 44 poin tinggi.

#### Scenario: Periode berjalan
- **GIVEN** periode otomatis memilih periode Desember 2026 yang berjalan 25 Nov sampai 24 Des
- **WHEN** Home ditampilkan
- **THEN** pemilih menampilkan `December 2026` dengan rentang `25 Nov - 24 Dec` di bawahnya

#### Scenario: Semua periode
- **WHEN** filter memilih All Periods
- **THEN** pemilih menampilkan `All Periods` tanpa rentang tanggal

#### Scenario: Membuka sheet
- **WHEN** pengguna menekan pemilih periode
- **THEN** sheet pilihan periode terbuka dengan isi dan perilaku yang sama seperti sebelumnya
- **AND** chevron berbalik arah sampai sheet ditutup

#### Scenario: Kartu PERIOD lama
- **WHEN** Home ditampilkan
- **THEN** tidak ada kartu atau baris `PERIOD` penuh lebar di bawah header

### Requirement: Hero terbuka tanpa kartu
Hero SHALL tampil langsung di atas kanvas tanpa permukaan kartu. Baris pertama berisi judul mode di kiri dan `Day N / M` di kanan (hanya untuk periode berjalan). Baris kedua berisi nominal besar dengan tombol mata di sisi kanannya, lalu subline, lalu bar hari. Judul memakai huruf kalimat, misalnya `Today's allowance`, `Daily allowance`, `Average spending`, `Over budget`, atau `Balance · all periods`.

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
- **THEN** hero menampilkan judul `Average spending` tanpa `Day N / M` dan tanpa bar hari

#### Scenario: Tanpa periode untuk hari ini
- **GIVEN** tidak ada periode gaji yang mencakup hari ini
- **WHEN** Home ditampilkan
- **THEN** hero tetap menampilkan ajakan membuat periode dengan tombol menuju Settings, tanpa permukaan kartu

### Requirement: Bar hari berdither
Pada periode berjalan, hero SHALL menampilkan bar progres hari berdither setinggi 8 poin dengan isi emas sebanding dengan hari yang sudah berjalan terhadap panjang periode. Bar SHALL tidak tampil pada mode lain.

#### Scenario: Pertengahan periode
- **GIVEN** hari ke-13 dari 30
- **WHEN** Home ditampilkan
- **THEN** bar terisi sekitar 43 persen, dengan titik transisi dither di ujung isi

#### Scenario: Mode selain berjalan
- **WHEN** hero menampilkan periode yang sudah lewat, belum mulai, atau All Periods
- **THEN** bar hari tidak tampil

### Requirement: Baris ringkasan In, Out, Saved
Di bawah bar hari, hero SHALL menampilkan satu baris ringkasan: `In` dan `Out` rata kiri, `Saved` rata kanan, masing-masing diawali kotak kecil berwarna (hijau, merah, emas). Nominal memakai penulisan ringkas tanpa `Rp` (`+12,5jt`, `-4,98jt`, `600k/1jt`). `Saved` SHALL tampil hanya bila periode punya target tabungan atau transfer bersih ke tabungan lebih dari nol, tidak untuk All Periods.

#### Scenario: Dengan target tabungan
- **GIVEN** income Rp 12.500.000, expense Rp 4.980.000, transfer bersih Rp 600.000, target Rp 1.000.000
- **WHEN** Home ditampilkan dengan saldo terbuka
- **THEN** baris menampilkan `In +12,5jt`, `Out -4,98jt`, dan `Saved 600k/1jt`

#### Scenario: Tanpa target tapi ada transfer
- **GIVEN** tanpa target tabungan dan transfer bersih Rp 400.000
- **WHEN** Home ditampilkan
- **THEN** `Saved` menampilkan `400k` tanpa target

#### Scenario: Tanpa tabungan
- **GIVEN** tanpa target dan tanpa transfer ke rekening tabungan
- **WHEN** Home ditampilkan
- **THEN** baris hanya berisi `In` dan `Out`

#### Scenario: Target tercapai
- **GIVEN** target Rp 1.000.000 dan transfer bersih Rp 1.000.000
- **WHEN** Home ditampilkan
- **THEN** nominal `Saved` berwarna hijau

#### Scenario: Semua periode
- **WHEN** filter memilih All Periods
- **THEN** baris menampilkan `In` dan `Out` tanpa `Saved`

### Requirement: Penulisan nominal ringkas tanpa Rp
Penulisan ringkas tanpa `Rp` SHALL memakai `jt` untuk jutaan dengan sampai dua desimal tanpa nol di belakang (`12,5jt`, `4,98jt`, `1jt`), `k` untuk ribuan dibulatkan ke ribuan terdekat (`600k`, `362k`), angka biasa di bawah seribu, dan `M` untuk miliaran. Pembulatan yang mencapai batas satuan berikutnya SHALL naik satuan (`999.600` menjadi `1jt`). Penulisan ringkas yang sudah ada dengan `Rp` SHALL tidak berubah.

#### Scenario: Jutaan
- **WHEN** nominal Rp 12.500.000 dan Rp 4.980.000 ditulis ringkas
- **THEN** hasilnya `12,5jt` dan `4,98jt`

#### Scenario: Ribuan
- **WHEN** nominal Rp 600.000 dan Rp 362.111 ditulis ringkas
- **THEN** hasilnya `600k` dan `362k`

#### Scenario: Batas satuan
- **WHEN** nominal Rp 999.600 ditulis ringkas
- **THEN** hasilnya `1jt`

#### Scenario: Penulisan lama
- **WHEN** nominal Rp 362.111 ditulis dengan penulisan ringkas yang sudah ada
- **THEN** hasilnya tetap `Rp 362,1 rb`

### Requirement: Margin dan jarak Home
Isi Home (header, hero, dan kartu di bawahnya) SHALL memakai margin horizontal 22 poin. Margin ini SHALL hanya berlaku di Home; layar lain tidak berubah.

#### Scenario: Margin Home
- **WHEN** Home ditampilkan pada lebar 390 poin
- **THEN** tepi kiri teks brand dan tepi kanan pemilih periode berjarak 22 poin dari tepi layar

#### Scenario: Layar lain
- **WHEN** layar History, Chart, atau Settings ditampilkan
- **THEN** margin horizontalnya tidak berubah dari sebelumnya
