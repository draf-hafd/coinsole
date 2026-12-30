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

### Requirement: Kartu Home berbentuk panel datar
Kartu Accounts, Budget, dan Recent di Home SHALL berupa panel berwarna permukaan dengan sudut kecil tanpa garis tepi, padding dalam 16 poin, dan jarak 16 poin antarkartu. Judul kartu SHALL berada di dalam kartu, bukan di atasnya.

#### Scenario: Judul di dalam kartu
- **WHEN** Home ditampilkan dengan ketiga kartu
- **THEN** `Accounts · 5`, `Budget · 3`, dan `RECENT` tampil di dalam permukaan masing-masing kartu
- **AND** tidak ada teks judul di antara kartu

#### Scenario: Tanpa garis tepi
- **WHEN** Home ditampilkan
- **THEN** ketiga kartu tidak memiliki garis tepi

### Requirement: Chip rekening pada kartu Accounts terlipat
Kartu Accounts terlipat SHALL menampilkan, di bawah baris judul dan total, satu chip untuk setiap rekening aktif sesuai urutan rekening. Chip memuat nama rekening dalam huruf kecil, setinggi 18 poin, dengan latar warna rekening beropasitas rendah dan teks berwarna rekening. Chip yang tidak muat SHALL turun ke baris berikutnya, dan nama yang terlalu panjang SHALL dipotong dengan elipsis. Rekening yang diarsipkan SHALL NOT tampil.

#### Scenario: Lima rekening aktif
- **GIVEN** rekening aktif BCA, Bank Jago, GoPay, DANA, dan Cash
- **WHEN** Home ditampilkan dengan kartu terlipat
- **THEN** kartu menampilkan lima chip `bca`, `bank jago`, `gopay`, `dana`, `cash` berurutan

#### Scenario: Chip tidak muat satu baris
- **GIVEN** rekening aktif yang namanya tidak muat satu baris
- **WHEN** Home ditampilkan di layar 320 poin
- **THEN** chip yang berlebih turun ke baris berikutnya tanpa overflow

#### Scenario: Rekening diarsipkan
- **GIVEN** satu rekening berstatus arsip
- **WHEN** Home ditampilkan
- **THEN** rekening itu tidak mendapat chip dan tidak dihitung pada angka di judul

### Requirement: Daftar rekening pada kartu Accounts terbuka
Saat terbuka, kartu Accounts SHALL mengganti baris chip dengan satu baris per rekening aktif: kotak penanda warna rekening, nama asli rekening, saldo rata kanan, dan chevron ke kanan, dipisah garis tipis. Chevron di judul SHALL berbalik arah. Menekan baris SHALL membuka detail rekening itu. Total dan saldo SHALL mengikuti tombol samarkan saldo.

#### Scenario: Membuka daftar
- **WHEN** pengguna menekan judul kartu Accounts yang terlipat
- **THEN** chip diganti baris `BCA`, `Bank Jago`, `GoPay`, `DANA`, `Cash` dengan saldonya
- **AND** chevron di judul berbalik arah

#### Scenario: Saldo tersamar
- **GIVEN** saldo dalam keadaan tersamar
- **WHEN** kartu Accounts dibuka
- **THEN** total dan saldo tiap baris tampil tersamar sedangkan nama rekening terlihat

#### Scenario: Membuka detail
- **WHEN** pengguna menekan baris rekening
- **THEN** halaman detail rekening itu terbuka

### Requirement: Baris budget bergaya terminal
Kartu Budget SHALL berjudul `Budget · N` (N = jumlah kategori ber-budget) dengan tautan `Edit ›` berwarna redup di kanan. Setiap baris SHALL menampilkan nama kategori di kiri, `terpakai / budget` dalam penulisan ringkas tanpa `Rp` di kanan, lalu bar dither berwarna kategori dengan persentase terpakai di kanan bar. Nominal tidak memakai penulisan penuh agar baris muat di layar 320 poin.

#### Scenario: Tiga kategori
- **GIVEN** Housing terpakai Rp 2.370.000 dari Rp 2.500.000, Meal Rp 1.120.000 dari Rp 1.500.000, Coffee Rp 335.000 dari Rp 500.000
- **WHEN** Home ditampilkan
- **THEN** judul `Budget · 3` dan baris `2,37jt / 2,5jt` dengan `95%`, `1,12jt / 1,5jt` dengan `75%`, dan `335k / 500k` dengan `67%`

#### Scenario: Layar sempit
- **GIVEN** lebar layar 320 poin dan tiga kategori ber-budget
- **WHEN** Home ditampilkan
- **THEN** tidak ada overflow pada kartu Budget

### Requirement: Baris RECENT gaya struk
Kartu Recent SHALL berjudul `RECENT` dengan tautan `History ›` berwarna redup di kanan, dipisah dari daftar oleh garis putus-putus. Setiap transaksi SHALL tampil dua lapis: baris atas `judul · dd/MM` dan baris bawah `kategori · rekening` berwarna redup, dengan nominal bertanda tanpa `Rp` rata kanan (`-67.000`). Judul adalah deskripsi, atau nama kategori bila deskripsi kosong; transfer memakai `asal → tujuan`. Menekan `History ›` SHALL membuka tab History.

#### Scenario: Pengeluaran dengan deskripsi
- **GIVEN** expense `Ramen` kategori Meal dari rekening DANA bertanggal 12 Juni sebesar Rp 67.000
- **WHEN** Home ditampilkan
- **THEN** baris menampilkan `Ramen · 12/06`, `Meal · DANA`, dan `-67.000`

#### Scenario: Tanpa deskripsi
- **GIVEN** expense kategori Coffee dari GoPay tanpa deskripsi bertanggal 11 Juni
- **WHEN** Home ditampilkan
- **THEN** judul baris `Coffee · 11/06` dan baris bawah `GoPay`

#### Scenario: Transfer
- **GIVEN** transfer BCA ke DANA bertanggal 10 Juni
- **WHEN** Home ditampilkan
- **THEN** judul baris `BCA → DANA · 10/06` dan nominal tanpa tanda positif atau negatif

#### Scenario: Pemasukan
- **GIVEN** income Rp 12.500.000 bertanggal 25 November
- **WHEN** Home ditampilkan
- **THEN** nominal tampil `+12.500.000` berwarna hijau

#### Scenario: Tautan History
- **WHEN** pengguna menekan `History ›`
- **THEN** tab History terbuka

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
