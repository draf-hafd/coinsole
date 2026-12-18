## ADDED Requirements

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
