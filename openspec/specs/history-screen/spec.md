# history-screen Specification

## Purpose
Layar History: header dengan pemilih rentang, baris navigasi rentang dan net, kartu hari bergaya struk, mode pencarian dengan filter jenis, geser untuk menghapus, dan konfirmasi hapus dengan mini struk.

## Requirements

### Requirement: Header History
Header History SHALL tampil di atas kanvas tanpa kartu atau garis: judul `History` di kiri, dan di kanan ikon cari 34 x 34 berlatar kartu diikuti pemilih rentang terbuka (`Period ▾`, teks emas dengan chevron emas). Area ketuk ikon dan pemilih minimal 44 poin.

#### Scenario: Header normal
- **WHEN** layar History ditampilkan
- **THEN** judul `History` di kiri, ikon cari dan `Period ▾` di kanan, tanpa kolom pencarian atau baris chip rentang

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

### Requirement: Navigasi rentang dan net
Di bawah header SHALL tampil satu baris tipis: kiri `‹ rentang ›` (misalnya `25 Nov – 24 Dec`) dengan panah untuk berpindah ke rentang sebelumnya atau berikutnya, kanan net rentang bertanda (pemasukan dikurangi pengeluaran, transfer tidak dihitung). Net SHALL dihitung dari seluruh transaksi dalam rentang, bukan hanya halaman yang termuat. Untuk All, panah tidak tampil.

#### Scenario: Periode
- **GIVEN** periode 25 Nov sampai 24 Des dengan pemasukan Rp 12.500.000 dan pengeluaran Rp 4.982.000
- **WHEN** layar ditampilkan
- **THEN** baris menampilkan `‹ 25 Nov – 24 Dec ›` dan net `+7,5jt`

#### Scenario: Berpindah rentang
- **WHEN** pengguna menekan panah kiri
- **THEN** rentang dan net berpindah ke rentang sebelumnya

#### Scenario: Semua waktu
- **WHEN** pengguna memilih All
- **THEN** baris menampilkan `All time` dan net seluruh transaksi tanpa panah

### Requirement: Kartu hari bergaya struk
Transaksi SHALL dikelompokkan per tanggal; tiap hari satu kartu permukaan datar tanpa garis tepi. Judul hari `TODAY · 6 DEC`, `YESTERDAY · 6 DEC`, atau `5 DEC 2026` berada di kiri (emas pada kelompok terbaru, abu pada lainnya) dengan total harian di kanan, dipisah garis putus-putus dari baris-barisnya. Total harian SHALL mencakup seluruh transaksi hari itu walau daftar dimuat bertahap.

#### Scenario: Judul hari
- **GIVEN** kemarin bertanggal 6 Desember dan ada transaksi tanggal 5 Desember
- **WHEN** daftar ditampilkan
- **THEN** kartu pertama berjudul `YESTERDAY · 6 DEC` berwarna emas dan kartu berikutnya `5 DEC 2026` berwarna abu

#### Scenario: Total harian penuh
- **GIVEN** satu hari punya 14 transaksi sedangkan halaman pertama baru memuat 10
- **WHEN** kartu hari itu ditampilkan
- **THEN** total harian menghitung seluruh 14 transaksi

### Requirement: Baris transaksi
Setiap baris SHALL berisi titik persegi 6 x 6 berwarna kategori, judul (deskripsi atau nama kategori; transfer `Asal → Tujuan`), subjudul `Kategori · Rekening` redup, dan nominal bertanda tanpa `Rp` rata kanan berwarna netral (`-118.000`, `+5.000.000`, `→ 500.000`). Tanggal tidak diulang di tiap baris. Mengetuk baris SHALL membuka sheet edit seperti sebelumnya.

#### Scenario: Pengeluaran
- **GIVEN** pengeluaran `Ramen` kategori Meal dari GoPay sebesar Rp 67.000
- **WHEN** baris ditampilkan
- **THEN** baris memuat titik warna Meal, judul `Ramen`, subjudul `Meal · GoPay`, dan nominal `-67.000`

#### Scenario: Transfer
- **GIVEN** transfer BCA ke Jago sebesar Rp 500.000
- **WHEN** baris ditampilkan
- **THEN** judul `BCA → Jago` dan nominal `→ 500.000`

#### Scenario: Membuka edit
- **WHEN** pengguna mengetuk baris
- **THEN** sheet edit transaksi terbuka

### Requirement: Pencarian
Mengetuk ikon cari SHALL membuka bar pencarian bergaya terminal (`$ ▮ kopi`, berbingkai emas, dengan tombol hapus `×`) di bawah header, disertai chip jenis `All`, `Expense`, `Income`, dan `Transfer`. Pencarian SHALL mencocokkan deskripsi atau nama kategori di seluruh rentang aktif. Mengetuk ikon cari lagi SHALL menutup mode pencarian dan mengembalikan daftar normal.

#### Scenario: Mencari
- **GIVEN** tiga transaksi berdeskripsi mengandung `coffee` dalam periode aktif
- **WHEN** pengguna membuka pencarian dan mengetik `coffee`
- **THEN** ringkasan `3 matches in Period` dengan total hasil tampil dan tiga baris berisi tanggal singkat di judulnya

#### Scenario: Filter jenis
- **WHEN** pengguna memilih chip `Expense`
- **THEN** hasil hanya memuat pengeluaran dan ringkasan ikut berubah

#### Scenario: Menutup pencarian
- **WHEN** pengguna menekan ikon cari saat pencarian terbuka
- **THEN** bar pencarian menutup dan daftar normal kembali

#### Scenario: Tanpa hasil
- **WHEN** tidak ada transaksi yang cocok
- **THEN** ringkasan `0 matches in Period` dan pesan kosong tampil

### Requirement: Hasil pencarian
Dalam mode pencarian SHALL tampil ringkasan `N matches in <rentang>` dengan total hasil di kanan, dan hasil dalam satu kartu `SEARCH RESULTS · "kata"` lintas tanggal. Judul baris hasil SHALL memuat tanggal singkat (`Iced coffee · 6 Dec`), dan memilih chip jenis SHALL menyaring hasil serta memperbarui ringkasan.

#### Scenario: Ringkasan hasil
- **GIVEN** tiga hasil dengan total -82.000 dalam periode aktif
- **WHEN** hasil ditampilkan
- **THEN** ringkasan `3 matches in Period` dengan `-82.000` di kanan tampil

### Requirement: Geser untuk menghapus
Menggeser baris ke kiri SHALL mengangkat baris (latar sedikit lebih terang, bingkai tipis, sudut kecil) dan menyingkap slot aksi merah tua `Delete` berukuran sekitar 78 x 44 dengan ikon tempat sampah, di dalam kartu tanpa menabrak struktur struk. Melepas geseran melewati ambang SHALL membuka konfirmasi hapus; melepas sebelum ambang mengembalikan baris.

#### Scenario: Menyingkap slot
- **WHEN** pengguna menggeser baris ke kiri
- **THEN** slot `Delete` merah tua tampil di kanan baris yang terangkat

#### Scenario: Melewati ambang
- **WHEN** pengguna melepas geseran melewati ambang
- **THEN** dialog konfirmasi hapus terbuka

#### Scenario: Sebelum ambang
- **WHEN** pengguna melepas geseran sebelum ambang
- **THEN** baris kembali ke posisi semula tanpa dialog

### Requirement: Konfirmasi hapus
Konfirmasi hapus SHALL berupa dialog `Delete transaction?` dengan mini struk transaksi (judul, `Kategori · Rekening · tanggal`, nominal `-Rp 180.000`), pesan `This action cannot be undone.`, dan tombol `Cancel` dan `Delete` merah. Bila dikonfirmasi, transaksi SHALL dihapus dan snackbar `Transaction deleted` tampil; bila dibatalkan, baris kembali. Transaksi `adjustment` tetap langsung meminta konfirmasi saat diketuk.

#### Scenario: Konfirmasi
- **WHEN** pengguna menekan `Delete`
- **THEN** transaksi terhapus dan snackbar `Transaction deleted` tampil

#### Scenario: Batal
- **WHEN** pengguna menekan `Cancel`
- **THEN** dialog menutup dan baris tetap ada

#### Scenario: Mini struk
- **WHEN** dialog terbuka untuk `Supermarket run` Groceries dari Cash tanggal 6 Desember sebesar Rp 180.000
- **THEN** mini struk menampilkan judul, `Groceries · Cash · 6 Dec`, dan `-Rp 180.000`

### Requirement: Keadaan kosong dan memuat
Saat memuat, layar SHALL menampilkan kerangka kartu hari; saat rentang tidak punya transaksi, layar SHALL menampilkan keadaan kosong `No transactions in this range`; saat gagal memuat, layar SHALL menampilkan pesan dengan tombol ulang.

#### Scenario: Kosong
- **WHEN** rentang aktif tidak punya transaksi
- **THEN** pesan `No transactions in this range` tampil

#### Scenario: Gagal memuat
- **GIVEN** pemuatan gagal
- **WHEN** layar ditampilkan
- **THEN** pesan gagal dengan tombol coba lagi tampil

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
