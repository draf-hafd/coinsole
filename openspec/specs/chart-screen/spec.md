# chart-screen Specification

## Purpose
Layar Chart: header dengan pemilih rentang, hero Net Cashflow dengan persentase tabungan, kartu grafik pemasukan dan pengeluaran per bucket (Line atau Bar) dengan inspect strip dan seleksi bucket, serta rincian pengeluaran per rekening atau kategori.

## Requirements

### Requirement: Header dan pemilih rentang Chart
Header Chart SHALL tampil di atas kanvas tanpa kartu atau garis: judul `Chart` di kiri dan pemilih rentang terbuka di kanan (teks emas dengan chevron emas). Mengetuk pemilih SHALL membuka dropdown kecil yang menempel di bawahnya berisi Week, Month, Year, dan Period; chevron berbalik arah selama dropdown terbuka. Bawaan SHALL Period (periode gaji berjalan), atau Month bila tidak ada periode yang mencakup hari ini.

#### Scenario: Bawaan
- **GIVEN** ada periode yang mencakup hari ini
- **WHEN** layar Chart dibuka pertama kali
- **THEN** pemilih menampilkan `Period` dan data periode itu tampil

#### Scenario: Mengganti rentang
- **WHEN** pengguna membuka dropdown dan memilih `Year`
- **THEN** pemilih menampilkan `Year` dan seluruh isi layar mengikuti tahun berjalan

#### Scenario: Chevron
- **WHEN** dropdown terbuka
- **THEN** chevron berbalik arah dan kembali saat dropdown menutup

### Requirement: Berpindah periode
Pada rentang Period, label rentang di hero SHALL diapit panah kecil `‹` dan `›` untuk berpindah ke periode sebelumnya atau berikutnya; panah tidak aktif di ujung daftar periode. Pada Week, Month, dan Year, panah tidak tampil dan data selalu rentang berjalan.

#### Scenario: Periode sebelumnya
- **GIVEN** rentang Period dan ada periode sebelumnya
- **WHEN** pengguna menekan `‹`
- **THEN** hero, grafik, dan rincian berpindah ke periode sebelumnya

#### Scenario: Tanpa panah
- **WHEN** rentang Month dipilih
- **THEN** tidak ada panah di label hero

### Requirement: Hero Net Cashflow
Di bawah header SHALL tampil hero terbuka tanpa kartu: baris label `NET CASHFLOW · <rentang>` (`2026` untuk Year, `25 NOV - 24 DEC` untuk Period) di kiri dan persentase tabungan di kanan, nominal net bertanda besar (`+Rp 57.416.000`), garis putus-putus, lalu dua baris ledger `■ Income` (hijau) dan `■ Expense` (merah) dengan nominal penuh bertanda (`+Rp 170.920.000`, `-Rp 113.504.000`). Net adalah pemasukan dikurangi pengeluaran rentang; transfer tidak dihitung.

#### Scenario: Periode
- **GIVEN** pemasukan Rp 12.500.000 dan pengeluaran Rp 4.982.000 pada periode 25 Nov sampai 24 Des
- **WHEN** hero ditampilkan
- **THEN** label `NET CASHFLOW · 25 NOV - 24 DEC`, nominal `+Rp 7.518.000`, `Income` `+Rp 12.500.000`, dan `Expense` `-Rp 4.982.000`

#### Scenario: Net negatif
- **GIVEN** pengeluaran lebih besar dari pemasukan
- **WHEN** hero ditampilkan
- **THEN** nominal net bertanda minus berwarna merah

### Requirement: Persentase tabungan
Di kanan baris label hero SHALL tampil persentase tabungan = net dibagi pemasukan, dibulatkan (`34% saved`), berwarna hijau, bila pemasukan lebih dari nol dan net tidak negatif. Bila net negatif dan pemasukan lebih dari nol SHALL tampil `overspent` berwarna merah, dan bila pemasukan nol tidak ada label di kanan.

#### Scenario: Menabung
- **GIVEN** pemasukan Rp 12.500.000 dan net Rp 7.518.000
- **WHEN** hero ditampilkan
- **THEN** label kanan `60% saved` berwarna hijau

#### Scenario: Boros
- **GIVEN** pemasukan Rp 1.000.000 dan pengeluaran Rp 1.200.000
- **WHEN** hero ditampilkan
- **THEN** label kanan `overspent` berwarna merah

#### Scenario: Tanpa pemasukan
- **GIVEN** pemasukan nol
- **WHEN** hero ditampilkan
- **THEN** tidak ada label di kanan

### Requirement: Kartu grafik Income vs Expense
Kartu datar SHALL berisi di atas: legenda `■ In` (hijau) dan `■ Out` (merah) di kiri dan toggle `Line | Bar` di kanan (aktif berlatar emas). Pilihan `Line` atau `Bar` SHALL diingat selama aplikasi berjalan. Di bawahnya SHALL tampil inspect strip dan plot grafik pemasukan dan pengeluaran per bucket.

#### Scenario: Mengganti tampilan
- **WHEN** pengguna menekan `Bar`
- **THEN** plot berganti menjadi batang hijau dan merah berpasangan per bucket dan `Bar` menjadi aktif

#### Scenario: Line
- **WHEN** `Line` aktif
- **THEN** plot menampilkan dua garis (hijau dan merah) dengan titik persegi pada tiap bucket

### Requirement: Bucket grafik
Bucket SHALL mengikuti rentang: Week per hari (`Mon` sampai `Sun`), Month dan Period per minggu sejak tanggal awal rentang (`W1`, `W2`, ..., tiap bucket 7 hari, bucket terakhir dipotong di akhir rentang), dan Year per bulan (`Jan` sampai `Dec`). Setiap bucket SHALL punya keterangan rentang untuk inspect strip (`2–8 Dec`, `Nov 2026`, `Thu, 18 Dec`).

#### Scenario: Period
- **GIVEN** periode 25 Nov sampai 24 Des
- **WHEN** grafik ditampilkan
- **THEN** bucket `W1` mencakup 25 Nov–1 Des dan `W2` mencakup 2–8 Des dan seterusnya

#### Scenario: Year
- **WHEN** rentang Year dipilih
- **THEN** grafik memuat dua belas bucket bulan Januari sampai Desember

#### Scenario: Week
- **WHEN** rentang Week dipilih
- **THEN** grafik memuat tujuh bucket hari Senin sampai Minggu

### Requirement: Inspect strip dan pilihan bucket
Inspect strip satu baris (latar `#222225`) SHALL menampilkan bucket terpilih di kiri (`Nov 2026`, atau `W2 · 2–8 Dec`) dan angka masuk serta keluar di kanan (`+24,8jt · -14,2jt`, hijau dan merah, penulisan ringkas tanpa `Rp`). Mengetuk titik atau batang SHALL memilih bucket itu, dengan sorotan vertikal tipis atau kotak emas redup pada kolomnya dan label sumbu X-nya berwarna emas. Bucket awal SHALL yang memuat hari ini, atau bucket terakhir bila hari ini di luar rentang.

#### Scenario: Pilihan awal
- **GIVEN** hari ini 18 Desember dan rentang Period 25 Nov sampai 24 Des
- **WHEN** grafik pertama kali ditampilkan
- **THEN** bucket yang memuat 18 Desember terpilih dan inspect strip menampilkan angkanya

#### Scenario: Mengetuk bucket
- **WHEN** pengguna mengetuk batang `W2`
- **THEN** inspect strip menampilkan `W2 · 2–8 Dec` dengan angka `W2` dan kolom itu tersorot

#### Scenario: Rentang berganti
- **WHEN** pengguna mengganti rentang
- **THEN** pilihan bucket diatur ulang ke aturan bucket awal

### Requirement: Sumbu dan plot
Sumbu Y SHALL berupa empat label satu baris (`30jt`, `20jt`, `10jt`, `0`) yang dibulatkan ke kelipatan rapi dari nilai terbesar dan tidak pernah membungkus; sumbu X SHALL memuat label bucket ringkas (menipis menjadi setiap label kedua bila tidak muat). Garis grid tipis berwarna `#222225`; node `Line` berupa kotak persegi dan batang `Bar` bersudut tajam.

#### Scenario: Label sumbu Y
- **GIVEN** nilai terbesar Rp 27.000.000
- **WHEN** plot ditampilkan
- **THEN** label sumbu Y `30jt`, `20jt`, `10jt`, dan `0` masing-masing satu baris

#### Scenario: Label sumbu X sempit
- **GIVEN** lebar layar 320 poin dan dua belas bucket bulan
- **WHEN** plot ditampilkan
- **THEN** label sumbu X tidak saling menimpa dan tidak overflow

### Requirement: Rincian pengeluaran
Kartu `EXPENSE BREAKDOWN` SHALL menampilkan judul di kiri dan toggle `Account | Category` di kanan (aktif berlatar abu `#222225` dengan teks terang, berbeda dari `Line | Bar` yang berlatar emas), lalu satu baris per rekening atau kategori yang punya pengeluaran pada rentang, diurutkan dari terbesar. Transaksi tanpa rekening SHALL dikelompokkan sebagai `No account`.

#### Scenario: Mode Account
- **GIVEN** pengeluaran BCA Rp 57,1jt (50,3%) dan GoPay Rp 21,7jt (19,1%)
- **WHEN** mode `Account` aktif
- **THEN** BCA berada di atas GoPay, dengan nominal `Rp 57,1jt`, bar terisi sekitar setengah, dan `50.3%`

#### Scenario: Mode Category
- **WHEN** pengguna menekan `Category`
- **THEN** baris berganti menjadi kategori (misalnya Housing `Rp 2,37jt` `47.6%`) dengan warna kategori

#### Scenario: Tanpa pengeluaran
- **GIVEN** rentang tanpa pengeluaran
- **WHEN** kartu ditampilkan
- **THEN** kartu rincian tidak tampil atau menampilkan keadaan kosong tanpa baris

### Requirement: Baris rincian
Setiap baris rincian SHALL berisi kotak warna data dan nama di kiri, `Rp` dengan nominal ringkas (`Rp 57,1jt`, `Rp 640k`) di kanan, dan di bawahnya bar dither berwarna data dengan isi sebanding persentase dan persentase satu desimal (`50.3%`) di kanan bar.

#### Scenario: Satu baris
- **GIVEN** BCA dengan pengeluaran Rp 57.100.000 (50,3% dari total)
- **WHEN** baris ditampilkan
- **THEN** kotak biru BCA, nama `BCA`, `Rp 57,1jt`, bar terisi sekitar setengah, dan `50.3%`

#### Scenario: Nominal ribuan
- **GIVEN** kategori Groceries Rp 640.000
- **WHEN** baris ditampilkan
- **THEN** nominal tampil `Rp 640k`

### Requirement: Keadaan memuat, kosong, dan gagal
Saat memuat, layar SHALL menampilkan kerangka hero, grafik, dan rincian; saat rentang tidak punya data, layar SHALL menampilkan `No data for this range.`; saat gagal memuat, layar SHALL menampilkan pesan dengan tombol coba lagi.

#### Scenario: Kosong
- **GIVEN** rentang tanpa transaksi
- **WHEN** layar ditampilkan
- **THEN** pesan `No data for this range.` tampil

#### Scenario: Gagal
- **GIVEN** pemuatan gagal
- **WHEN** layar ditampilkan
- **THEN** pesan gagal dan tombol coba lagi tampil
