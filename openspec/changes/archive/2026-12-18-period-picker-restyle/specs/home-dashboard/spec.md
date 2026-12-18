## MODIFIED Requirements

### Requirement: Pemilih periode terbuka
Pemilih periode SHALL menampilkan nama periode terpilih berwarna emas di atas rentang tanggal berwarna redup rata kanan, diikuti chevron emas, tanpa kotak atau garis. Menekannya SHALL membuka sheet pilihan periode, dan chevron SHALL berbalik arah selama sheet terbuka. Untuk All Periods, rentang tanggal SHALL tidak tampil. Area ketuk SHALL minimal 44 poin tinggi.

#### Scenario: Periode berjalan
- **GIVEN** periode otomatis memilih periode Desember 2026 yang berjalan 25 Nov sampai 24 Des
- **WHEN** Home ditampilkan
- **THEN** pemilih menampilkan `December 2026` dengan rentang `25 Nov - 24 Dec` di bawahnya

#### Scenario: Semua periode
- **WHEN** filter memilih All Periods
- **THEN** pemilih menampilkan `All Periods` tanpa rentang tanggal

#### Scenario: Membuka sheet
- **WHEN** pengguna menekan pemilih periode
- **THEN** sheet pilihan periode terbuka
- **AND** chevron berbalik arah sampai sheet ditutup

#### Scenario: Kartu PERIOD lama
- **WHEN** Home ditampilkan
- **THEN** tidak ada kartu atau baris `PERIOD` penuh lebar di bawah header

## ADDED Requirements

### Requirement: Sheet pilihan periode
Sheet pilihan periode SHALL tampil dalam varian `docked` dengan header `[×]`, judul `Select period`, dan tautan `Manage` di kanan, di atas Home yang diredupkan. Isinya berurutan: kartu mode cepat (`Current Period` dan `All Periods`), chip tahun dari yang terbaru, lalu daftar periode tahun terpilih dari yang terbaru. Baris terpilih SHALL bernuansa emas redup dengan centang emas, dan memilih baris SHALL langsung menerapkan pilihan serta menutup sheet.

#### Scenario: Isi default
- **GIVEN** periode otomatis aktif dan ada periode tahun 2026, 2025, dan 2024
- **WHEN** sheet dibuka
- **THEN** `Current Period` bernuansa emas dengan centang
- **AND** chip tahun tampil `2026`, `2025`, `2024` dengan `2026` aktif
- **AND** daftar menampilkan periode 2026 dari Desember ke bawah

#### Scenario: Sublabel mode cepat
- **WHEN** sheet dibuka
- **THEN** `Current Period` bersublabel `Auto · matches today's date`
- **AND** `All Periods` bersublabel `Combined across all periods`

#### Scenario: Memilih All Periods
- **WHEN** pengguna menekan `All Periods`
- **THEN** pilihan diterapkan, sheet menutup, dan pemilih periode di header menampilkan `All Periods`

#### Scenario: Memilih periode spesifik
- **WHEN** pengguna menekan baris `October 2026`
- **THEN** Home menampilkan periode itu dan sheet menutup
- **AND** saat sheet dibuka lagi baris `October 2026` bernuansa emas dengan centang

#### Scenario: Berganti tahun
- **WHEN** pengguna menekan chip `2025`
- **THEN** daftar menampilkan periode 2025 dari yang terbaru dan chip `2025` menjadi aktif

#### Scenario: Tahun awal mengikuti pilihan
- **GIVEN** periode spesifik tahun 2025 sedang dipilih
- **WHEN** sheet dibuka
- **THEN** chip `2025` aktif dan daftar menampilkan periode 2025

### Requirement: Baris periode pada sheet
Setiap baris periode SHALL menampilkan nama periode, rentang tanggal `25 Nov – 24 Dec` di bawahnya dengan warna redup, dan gaji periode dalam penulisan ringkas dengan awalan `Rp` (`Rp 12,5jt`) rata kanan, atau `—` bila gaji kosong. Periode yang mencakup hari ini SHALL diberi lencana `CURRENT` di samping nama.

#### Scenario: Periode berjalan dengan gaji
- **GIVEN** periode Desember 2026 berjalan 25 Nov sampai 24 Des dengan gaji Rp 12.500.000
- **WHEN** sheet menampilkan periode itu
- **THEN** baris memuat `December 2026`, lencana `CURRENT`, `25 Nov – 24 Dec`, dan `Rp 12,5jt`

#### Scenario: Gaji bulat
- **GIVEN** periode dengan gaji Rp 12.000.000
- **WHEN** sheet menampilkan periode itu
- **THEN** nominal tampil `Rp 12jt`

#### Scenario: Tanpa gaji
- **GIVEN** periode tanpa Salary Amount
- **WHEN** sheet menampilkan periode itu
- **THEN** sisi kanan baris menampilkan `—`

#### Scenario: Tahun tanpa periode
- **GIVEN** tahun terpilih tidak punya periode
- **WHEN** sheet dibuka pada tahun itu
- **THEN** daftar menampilkan pesan bahwa tidak ada periode untuk tahun itu

### Requirement: Manage dari sheet pilihan periode
Menekan `Manage` di header sheet SHALL menutup sheet lalu membuka sub-view Salary Periods, dengan tombol kembali menuju Home.

#### Scenario: Membuka pengelolaan periode
- **WHEN** pengguna menekan `Manage`
- **THEN** sheet menutup dan sub-view Salary Periods terbuka
- **AND** tombol kembali mengembalikan pengguna ke Home

### Requirement: Keadaan memuat dan gagal pada sheet
Selama daftar periode dimuat, sheet SHALL menampilkan indikator memuat; bila gagal, sheet SHALL menampilkan pesan gagal dengan tombol `Try Again` yang memuat ulang.

#### Scenario: Gagal memuat
- **GIVEN** pemuatan periode gagal
- **WHEN** sheet dibuka
- **THEN** pesan gagal dan tombol `Try Again` tampil
- **AND** menekan `Try Again` memuat ulang daftar periode

### Requirement: Chip rekening rata kiri
Baris chip pada kartu Accounts terlipat SHALL rata kiri, dimulai dari tepi kiri isi kartu sejajar dengan teks judul `Accounts · N`, dan chip yang turun ke baris berikutnya SHALL mulai dari tepi kiri yang sama.

#### Scenario: Satu baris chip
- **GIVEN** lima rekening aktif pada lebar layar 390 poin
- **WHEN** kartu Accounts terlipat ditampilkan
- **THEN** tepi kiri chip pertama sejajar dengan tepi kiri teks `Accounts · 5`
- **AND** sisa ruang kosong berada di sisi kanan baris, bukan di kiri

#### Scenario: Chip turun baris
- **GIVEN** chip tidak muat satu baris pada lebar 320 poin
- **WHEN** kartu Accounts terlipat ditampilkan
- **THEN** chip pertama di baris kedua sejajar dengan chip pertama di baris pertama
