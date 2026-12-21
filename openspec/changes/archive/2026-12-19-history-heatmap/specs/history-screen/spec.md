## ADDED Requirements

### Requirement: Kartu spend intensity
Antara header dan baris navigasi, History SHALL menampilkan kartu datar `SPEND INTENSITY` (label `16 weeks` di kanan) berisi grid 7 baris (Senin sampai Minggu) dan 16 kolom minggu, label hari `M`, `W`, `F`, `S` di kiri, dan label bulan singkat di atas kolom tempat bulan dimulai. Hari setelah hari ini tidak digambar.

#### Scenario: Struktur kartu
- **WHEN** History ditampilkan
- **THEN** kartu `SPEND INTENSITY` tampil di antara header dan baris navigasi dengan grid 7 baris dan label `M`, `W`, `F`, `S`

### Requirement: Jendela heatmap
Jendela heatmap SHALL tetap 16 minggu yang berakhir pada minggu hari ini dan tidak berubah mengikuti pemilih rentang. Ukuran kotak SHALL menyesuaikan lebar layar (14 poin pada lebar 390) dengan jarak 4 poin sehingga seluruh 16 kolom selalu terlihat.

#### Scenario: Jendela
- **GIVEN** hari ini Kamis 18 Desember 2026
- **WHEN** kartu ditampilkan
- **THEN** kolom terakhir adalah minggu yang memuat 18 Desember dan hanya sampai hari ini, dan kolom pertama berawal 15 minggu sebelumnya

#### Scenario: Tidak mengikuti rentang
- **WHEN** pengguna mengganti rentang dari Period ke Year
- **THEN** isi heatmap tidak berubah

#### Scenario: Layar sempit
- **GIVEN** lebar layar 320 poin
- **WHEN** kartu ditampilkan
- **THEN** seluruh 16 kolom tetap terlihat dengan kotak yang lebih kecil tanpa overflow

### Requirement: Level intensitas
Setiap hari SHALL diberi level 0 sampai 4 menurut pengeluaran hari itu (expense saja, tanpa transfer dan adjustment) terhadap rata-rata belanja per hari belanja pada jendela (total pengeluaran dibagi jumlah hari yang punya pengeluaran lebih dari nol): level 0 untuk Rp 0, 1 di bawah 50% rata-rata, 2 untuk 50% sampai di bawah 100%, 3 untuk 100% sampai 200%, dan 4 di atas 200%. Bila tidak ada hari belanja, semua hari level 0.

#### Scenario: Pembagian level
- **GIVEN** rata-rata per hari belanja Rp 100.000
- **WHEN** hari-hari dengan pengeluaran Rp 0, 40.000, 80.000, 150.000, dan 250.000 diberi level
- **THEN** levelnya berturut-turut 0, 1, 2, 3, dan 4

#### Scenario: Batas
- **GIVEN** rata-rata Rp 100.000
- **WHEN** pengeluaran harian tepat Rp 50.000, Rp 100.000, dan Rp 200.000
- **THEN** levelnya berturut-turut 2, 3, dan 3

#### Scenario: Hari tanpa belanja tidak menurunkan rata-rata
- **GIVEN** jendela 112 hari dengan hanya 28 hari belanja masing-masing Rp 600.000
- **WHEN** rata-rata dihitung
- **THEN** rata-rata Rp 600.000 dan setiap hari belanja bernilai 1× sehingga level 3, bukan 4

#### Scenario: Transfer tidak dihitung
- **GIVEN** satu hari hanya punya transfer
- **WHEN** hari itu diberi level
- **THEN** level 0

#### Scenario: Tanpa data
- **GIVEN** tidak ada pengeluaran di jendela
- **WHEN** kartu ditampilkan
- **THEN** semua hari level 0 dan legenda `Avg 0/spend day`

### Requirement: Warna level
Level 0 sampai 4 SHALL berwarna `#1F1F23`, `#164A2C`, `#2EA043`, `#C94145`, dan `#F06464` berturut-turut, digambar sebagai kotak dengan sudut 1 poin.

#### Scenario: Warna per level
- **WHEN** kartu menampilkan hari-hari level 0 sampai 4
- **THEN** warna kotaknya berturut-turut `#1F1F23`, `#164A2C`, `#2EA043`, `#C94145`, dan `#F06464`

### Requirement: Legenda heatmap
Di dasar kartu SHALL tampil di kiri `Avg -450k/spend day` (rata-rata per hari belanja dalam penulisan ringkas tanpa `Rp`, bertanda minus) dan di kanan `low` diikuti lima kotak level lalu `high`. Dalam Day Mode legenda kiri SHALL berganti menjadi `-600k · 1.3× avg` (pengeluaran hari itu dan kelipatannya terhadap rata-rata per hari belanja, satu desimal) berwarna netral.

#### Scenario: Mode periode
- **GIVEN** rata-rata per hari belanja Rp 450.000
- **WHEN** kartu ditampilkan tanpa Day Mode
- **THEN** legenda kiri `Avg -450k/spend day`

#### Scenario: Day Mode
- **GIVEN** rata-rata per hari belanja Rp 460.000 dan pengeluaran hari terpilih Rp 600.000
- **WHEN** Day Mode aktif
- **THEN** legenda kiri `-600k · 1.3× avg`

### Requirement: Day Mode lewat heatmap
Mengetuk sebuah hari di heatmap SHALL mengaktifkan Day Mode untuk hari itu: pemilih rentang berlabel `Day ▾`, kotak hari itu berbingkai putih 1,5 poin, dan daftar menampilkan hanya transaksi hari itu atau `No-spend day` bila tidak ada. Memilih rentang lain di dropdown SHALL keluar dari Day Mode.

#### Scenario: Mengetuk hari
- **WHEN** pengguna mengetuk kotak 6 Desember
- **THEN** pemilih menampilkan `Day ▾`, kotak itu berbingkai putih, dan baris navigasi menampilkan `‹ Sun, 6 Dec 2026 ›` dengan `5 tx · -477.000`
- **AND** daftar hanya memuat transaksi 6 Desember

#### Scenario: Hari tanpa belanja
- **WHEN** pengguna mengetuk hari tanpa transaksi
- **THEN** daftar menampilkan `No-spend day`

#### Scenario: Keluar dari Day Mode
- **WHEN** pengguna memilih Month di dropdown rentang
- **THEN** Day Mode berakhir, bingkai heatmap hilang, dan daftar memuat bulan itu

### Requirement: Navigasi dalam Day Mode
Dalam Day Mode baris navigasi SHALL menjadi `‹ Sun, 6 Dec 2026 ›` dengan `5 tx · -477.000` di kanan (jumlah transaksi dan total pengeluaran hari itu). Panah SHALL berpindah satu hari dan bingkai heatmap mengikuti selama hari itu masih di dalam jendela.

#### Scenario: Baris navigasi hari
- **WHEN** Day Mode aktif untuk 6 Desember dengan 5 transaksi dan pengeluaran Rp 477.000
- **THEN** baris navigasi menampilkan `‹ Sun, 6 Dec 2026 ›` dan `5 tx · -477.000`

#### Scenario: Berpindah hari
- **GIVEN** Day Mode aktif untuk 6 Desember
- **WHEN** pengguna menekan panah kanan
- **THEN** Day Mode berpindah ke 7 Desember dan bingkai heatmap ikut berpindah

### Requirement: Heatmap dan pembaruan data
Heatmap SHALL diperbarui otomatis saat transaksi ditambah, diubah, atau dihapus, dan SHALL terlipat (tersembunyi) selama mode pencarian aktif lalu tampil kembali saat pencarian ditutup. Saat data memuat, kartu SHALL menampilkan kerangka grid.

#### Scenario: Setelah menambah transaksi
- **WHEN** pengguna menyimpan pengeluaran baru hari ini lewat layar tambah
- **THEN** level kotak hari ini dan legenda rata-rata ikut berubah saat kembali ke History

#### Scenario: Pencarian aktif
- **WHEN** pengguna membuka pencarian
- **THEN** kartu heatmap tidak tampil dan kembali saat pencarian ditutup

#### Scenario: Memuat
- **WHEN** data heatmap belum siap
- **THEN** kartu menampilkan grid kerangka
