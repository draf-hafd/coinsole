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
Mengetuk pemilih rentang SHALL membuka dropdown kecil yang menempel di bawahnya berisi Day, Week, Month, Year, All, dan Period; chevron SHALL berbalik arah selama dropdown terbuka dan label pemilih SHALL menampilkan pilihan aktif. Memilih satu SHALL menerapkan rentang itu dengan jangkar hari ini (Period = periode gaji berjalan) dan menutup dropdown. Bawaan layar SHALL Period; bila tidak ada periode yang mencakup hari ini, bawaannya Month.

#### Scenario: Bawaan
- **GIVEN** ada periode gaji yang mencakup hari ini
- **WHEN** layar History dibuka pertama kali
- **THEN** pemilih menampilkan `Period` dan daftar memuat transaksi periode itu

#### Scenario: Tanpa periode
- **GIVEN** tidak ada periode yang mencakup hari ini
- **WHEN** layar History dibuka pertama kali
- **THEN** pemilih menampilkan `Month` dan daftar memuat bulan berjalan

#### Scenario: Mengganti rentang
- **WHEN** pengguna membuka dropdown dan memilih `Week`
- **THEN** daftar memuat minggu berjalan dan pemilih menampilkan `Week`

#### Scenario: Chevron
- **WHEN** dropdown terbuka
- **THEN** chevron di pemilih berbalik arah dan kembali saat dropdown menutup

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
