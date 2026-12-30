# Spec Delta

## ADDED Requirements

### Requirement: Rentang pencarian dari Day
Membuka pencarian saat rentang `Day` SHALL memindahkan rentang ke periode gaji berjalan, atau Month bila tidak ada periode yang mencakup hari ini. Menutup pencarian SHALL mengembalikan hari yang tadi dibuka, kecuali pengguna mengganti rentang selama mencari. Rentang selain `Day` SHALL NOT berubah saat pencarian dibuka atau ditutup.

#### Scenario: Mencari dari hari ini
- **GIVEN** History menampilkan hari ini dan ada tiga transaksi `coffee` pada hari lain dalam periode berjalan
- **WHEN** pengguna membuka pencarian dan mengetik `coffee`
- **THEN** ketiganya tampil dengan ringkasan `3 matches in Period`

#### Scenario: Menutup pencarian
- **GIVEN** pencarian dibuka saat History menampilkan 6 Desember
- **WHEN** pencarian ditutup
- **THEN** History kembali menampilkan 6 Desember

#### Scenario: Mengganti rentang saat mencari
- **GIVEN** pencarian dibuka dari `Day`
- **WHEN** pengguna memilih `Year` lalu menutup pencarian
- **THEN** pemilih tetap menampilkan `Year`

## MODIFIED Requirements

### Requirement: Pemilih rentang
Mengetuk pemilih rentang SHALL membuka dropdown kecil yang menempel di bawahnya berisi Day, Week, Month, Year, All, dan Period; chevron SHALL berbalik arah selama dropdown terbuka dan label pemilih SHALL menampilkan pilihan aktif. Memilih satu SHALL menerapkan rentang itu dengan jangkar hari ini (Period = periode gaji berjalan) dan menutup dropdown. Bawaan layar SHALL Day pada hari ini, ada atau tidak ada periode gaji. Bila hari berganti saat rentang masih bawaan itu, rentang SHALL pindah ke hari yang baru.

#### Scenario: Bawaan
- **WHEN** layar History dibuka pertama kali
- **THEN** pemilih menampilkan `Day` dan daftar hanya memuat transaksi hari ini

#### Scenario: Tanpa periode
- **GIVEN** tidak ada periode yang mencakup hari ini
- **WHEN** layar History dibuka pertama kali
- **THEN** pemilih tetap menampilkan `Day`

#### Scenario: Mengganti rentang
- **WHEN** pengguna membuka dropdown dan memilih `Week`
- **THEN** daftar memuat minggu berjalan dan pemilih menampilkan `Week`

#### Scenario: Chevron
- **WHEN** dropdown terbuka
- **THEN** chevron di pemilih berbalik arah dan kembali saat dropdown menutup

#### Scenario: Hari berganti
- **GIVEN** History menampilkan hari ini, 26 Desember, dan aplikasi ditinggalkan di latar belakang
- **WHEN** aplikasi dibuka lagi pada 27 Desember
- **THEN** History menampilkan 27 Desember

#### Scenario: Melewati tengah malam tanpa menutup aplikasi
- **GIVEN** aplikasi tetap terbuka di History dari 26 Desember pukul 23.50 sampai 27 Desember pukul 00.05
- **WHEN** pengguna menekan tombol tambah transaksi atau berpindah tab
- **THEN** tanggal awal transaksi baru dan rentang History adalah 27 Desember

#### Scenario: Hari berganti dengan rentang pilihan
- **GIVEN** pengguna memilih `Month`
- **WHEN** aplikasi dibuka lagi keesokan harinya
- **THEN** pemilih tetap menampilkan `Month`
