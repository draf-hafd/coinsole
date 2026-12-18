## MODIFIED Requirements

### Requirement: Kartu BUDGET di Home
Kartu BUDGET SHALL menggantikan EXPENSES BY CATEGORY dan menampilkan expense periode terpilih per kategori dalam dua bagian: kategori ber-budget di atas, diurutkan dari persentase terpakai tertinggi, dan kategori tanpa budget di bagian OTHER SPENDING dengan nominal dan porsi dari total expense. Menekan baris mana pun SHALL membuka daftar transaksi kategori itu.

#### Scenario: Periode dengan budget
- **GIVEN** periode terpilih punya budget Meal (72% terpakai) dan Coffee (41% terpakai), dan ada expense Transport tanpa budget
- **WHEN** Home ditampilkan
- **THEN** Meal tampil di atas Coffee pada bagian budget
- **AND** Transport tampil di OTHER SPENDING

#### Scenario: Periode tanpa budget
- **GIVEN** periode terpilih tidak punya budget
- **WHEN** Home ditampilkan
- **THEN** kartu menampilkan tombol SET BUDGET di atas daftar expense per kategori

#### Scenario: Semua periode
- **WHEN** filter memilih All Periods
- **THEN** kartu tidak menampilkan bagian budget maupun tautan Edit atau tombol SET BUDGET
- **AND** tetap menampilkan expense per kategori

### Requirement: Bar budget dan penanda pace
Setiap kategori ber-budget SHALL menampilkan bar dither expense terhadap budget berwarna kategori. Penanda pace SHALL tampil hanya untuk budget berpace Daily atau Weekly, di periode berjalan, selama terpakai di bawah 100%. Kategori yang melewati budget SHALL tampil dengan warna peringatan dan selisihnya, apa pun pace-nya.

#### Scenario: Pace None
- **GIVEN** periode berjalan di hari ke-5 dari 30 dan Coffee berpace None terpakai 75% dari budget
- **WHEN** Home ditampilkan
- **THEN** bar Coffee terisi 75% tanpa penanda

#### Scenario: Pace Daily lebih cepat dari jadwal
- **GIVEN** periode berjalan di hari ke-10 dari 30 dan Meal berpace Daily terpakai 60% dari budget
- **WHEN** Home ditampilkan
- **THEN** bar Meal terisi 60% dengan penanda di sekitar 33%

#### Scenario: Pace pada periode yang tidak berjalan
- **GIVEN** filter memilih periode yang sudah lewat atau belum mulai, dengan Meal berpace Daily
- **WHEN** Home ditampilkan
- **THEN** bar Meal tampil tanpa penanda

#### Scenario: Melewati budget
- **GIVEN** Meal punya budget Rp 900.000 berpace Daily dan expense Meal Rp 1.000.000
- **WHEN** Home ditampilkan
- **THEN** bar Meal penuh dalam warna peringatan dan menampilkan lewat Rp 100.000
- **AND** penanda pace tidak tampil di bar Meal

### Requirement: Mengatur budget dari Home
Tautan Edit atau tombol SET BUDGET di kartu BUDGET SHALL membuka sheet budget untuk periode yang sedang dipilih di pemilih periode, berisi semua kategori expense dengan kolom nominal. Kategori yang sudah ber-budget SHALL tampil lebih dulu.

#### Scenario: Mengatur budget periode depan
- **GIVEN** periode Desember sudah dibuat tapi belum mulai
- **WHEN** pengguna memilih Desember di pemilih periode lalu menekan Edit
- **THEN** sheet budget menampilkan budget Desember dan menyimpan perubahan ke Desember

### Requirement: Kartu ACCOUNTS terlipat
Kartu ACCOUNTS di Home SHALL tampil terlipat secara default dengan baris judul berisi jumlah rekening aktif dan total saldo, serta satu baris chip rekening di bawahnya. Menekan kartu SHALL membuka atau menutup daftar rekening. Status terakhir SHALL diingat saat app dibuka lagi. Total saldo SHALL mengikuti tombol samarkan saldo.

#### Scenario: Pertama kali membuka Home
- **GIVEN** ada 5 rekening aktif
- **WHEN** Home ditampilkan untuk pertama kali setelah update
- **THEN** kartu ACCOUNTS tampil terlipat dengan judul berisi angka 5 dan total, serta lima chip rekening

#### Scenario: Status buka diingat
- **GIVEN** pengguna membuka daftar rekening
- **WHEN** app ditutup lalu dibuka lagi
- **THEN** daftar rekening tetap terbuka

### Requirement: RECENT menampilkan tiga transaksi
Bagian RECENT di Home SHALL menampilkan paling banyak 3 transaksi terbaru dari periode terpilih.

#### Scenario: Periode dengan banyak transaksi
- **GIVEN** periode terpilih punya 40 transaksi
- **WHEN** Home ditampilkan
- **THEN** RECENT menampilkan 3 transaksi terbaru dan tautan History
