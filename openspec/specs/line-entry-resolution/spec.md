# line-entry-resolution Specification

## Purpose
Menentukan hasil akhir tiap baris dalam satu sesi entri: tanggal dari judul blok, rekening bawaan, saran kategori dari riwayat transaksi, status baris, hitungan siap/perlu diperbaiki, dan net sesi.

## Requirements

### Requirement: Tanggal blok
Setiap baris SHALL mewarisi tanggal judul tanggal terakhir di atasnya. Baris di atas judul tanggal pertama, atau semua baris bila tidak ada judul, SHALL memakai tanggal awal sesi (hari ini secara bawaan). Judul tanggal tidak valid SHALL membuat baris di bawahnya tetap memakai tanggal valid terakhir sebelumnya.

#### Scenario: Dua blok
- **GIVEN** baris `kopi 18`, `11/06`, `gaji 5jt`, `12/06`, `ramen 67`
- **WHEN** sesi diselesaikan pada 18 Des 2026
- **THEN** `kopi` bertanggal 18 Des 2026, `gaji` 11 Juni 2026, dan `ramen` 12 Juni 2026

#### Scenario: Tanggal awal sesi
- **GIVEN** sesi dibuka dengan tanggal awal 5 Des 2026
- **WHEN** baris pertama `kopi 18` tanpa judul tanggal
- **THEN** `kopi` bertanggal 5 Des 2026

#### Scenario: Judul tidak valid
- **GIVEN** judul `11/06`, entri, lalu judul `31/06`, lalu entri lain
- **WHEN** sesi diselesaikan
- **THEN** entri terakhir tetap bertanggal 11 Juni 2026 dan judul `31/06` ditandai tidak valid

### Requirement: Rekening bawaan
Entri tanpa rekening SHALL memakai rekening entri sebelumnya di sesi yang sama; bila tidak ada, rekening aktif dari transaksi non-transfer terbaru; bila tidak ada, rekening aktif pertama menurut urutan. Bila tidak ada rekening aktif, baris ditandai `perlu rekening`.

#### Scenario: Mengikuti baris sebelumnya
- **GIVEN** `kopi 18 gopay` lalu `ramen 67`
- **WHEN** sesi diselesaikan
- **THEN** `ramen` memakai rekening GoPay

#### Scenario: Dari riwayat
- **GIVEN** transaksi non-transfer terbaru memakai rekening DANA dan `kopi 18` adalah baris pertama
- **WHEN** sesi diselesaikan
- **THEN** `kopi` memakai rekening DANA

#### Scenario: Rekening terbaru diarsipkan
- **GIVEN** rekening transaksi terbaru sudah diarsipkan
- **WHEN** sesi diselesaikan
- **THEN** dipakai rekening aktif pertama menurut urutan

#### Scenario: Tidak ada rekening
- **GIVEN** tidak ada rekening aktif
- **WHEN** baris `kopi 18` diselesaikan
- **THEN** baris ditandai `perlu rekening`

### Requirement: Saran kategori dari riwayat
Entri SHALL disarankan kategori dari transaksi terbaru (menurut urutan dibuat) yang non-biaya-admin dengan jenis sama dan deskripsi sama tanpa memperhatikan huruf besar/kecil serta spasi ganda. Transaksi berkategori arsip SHALL dilewati. Saran hanya berlaku bila kategori masih ada, tidak bernama Admin Fee, dan jenisnya cocok (pengeluaran: expense atau both; pemasukan: income atau both). Kategori pilihan pengguna SHALL menimpa saran.

#### Scenario: Nama barang dikenal
- **GIVEN** transaksi expense `Kopi` berkategori Coffee sudah ada
- **WHEN** baris `kopi 18` diselesaikan
- **THEN** kategori yang disarankan adalah Coffee dan baris berstatus `ok`

#### Scenario: Pilihan terakhir menang
- **GIVEN** `kopi` pernah disimpan sebagai Coffee lalu terakhir sebagai Meal
- **WHEN** baris `kopi 18` diselesaikan
- **THEN** kategori yang disarankan adalah Meal

#### Scenario: Jenis berbeda
- **GIVEN** `kopi` hanya pernah tercatat sebagai expense
- **WHEN** baris `+ kopi 18` diselesaikan
- **THEN** tidak ada saran dan baris berstatus `perlu kategori`

#### Scenario: Kategori tidak cocok lagi
- **GIVEN** kategori Coffee sekarang bertipe income
- **WHEN** baris pengeluaran `kopi 18` diselesaikan
- **THEN** saran diabaikan dan baris berstatus `perlu kategori`

#### Scenario: Pengguna memilih kategori
- **GIVEN** baris `nasi uduk 25` berstatus `perlu kategori`
- **WHEN** pengguna memilih kategori Meal
- **THEN** baris berstatus `ok` dengan kategori Meal

#### Scenario: Kategori terbaru diarsipkan
- **GIVEN** `kopi` pernah disimpan sebagai Meal lalu terakhir sebagai Coffee, dan Coffee diarsipkan
- **WHEN** baris `kopi 18` diselesaikan
- **THEN** kategori yang disarankan adalah Meal

### Requirement: Status baris
Setiap baris entri SHALL punya satu status: `ok` (siap simpan), `transfer` (siap simpan), atau masalah pertama yang berlaku menurut urutan `tanggal tidak valid`, `tanpa harga`, `perlu tujuan`, `rekening sama`, `perlu rekening`, `perlu kategori`. Baris `ok` dan `transfer` SHALL dihitung siap; baris bermasalah dihitung perlu diperbaiki. Baris kosong dan judul tanggal SHALL tidak dihitung.

#### Scenario: Hitungan sesi
- **GIVEN** `kopi 18 gopay`, `+ gaji 5jt bca`, `bca > jago 500`, `nasi uduk 25 cash`, `ramen dana` dengan hanya tiga yang punya kategori atau transfer
- **WHEN** sesi diselesaikan
- **THEN** siap = 3 dan perlu diperbaiki = 2

#### Scenario: Transfer tidak butuh kategori
- **WHEN** baris `bca > jago 500` diselesaikan
- **THEN** status `transfer` tanpa saran atau pilihan kategori

#### Scenario: Banyak masalah
- **WHEN** baris punya tanpa harga dan perlu kategori sekaligus
- **THEN** status yang dilaporkan `tanpa harga`

### Requirement: Net sesi
Net sesi SHALL dihitung sebagai total pemasukan dikurangi total pengeluaran (termasuk biaya admin transfer) dari semua baris yang punya nominal dan tidak punya masalah tanggal, rekening, tujuan, atau `rekening sama`, termasuk baris yang hanya kurang kategori. Nominal transfer SHALL tidak dihitung.

#### Scenario: Net campuran
- **GIVEN** pengeluaran 18.000, pemasukan 5.000.000, transfer 500.000, dan pengeluaran 25.000 yang kurang kategori
- **WHEN** net dihitung
- **THEN** hasilnya +4.957.000

#### Scenario: Dengan biaya admin
- **GIVEN** transfer 100.000 dengan biaya admin 2.500 dan tidak ada baris lain
- **WHEN** net dihitung
- **THEN** hasilnya -2.500

### Requirement: Kategori yang diketik
Kategori yang dikenali pada teks baris SHALL dipakai sebagai kategori baris itu dan menimpa saran dari riwayat. Dalam mode eksplisit (rekening bawaan dan saran kategori tidak diterapkan otomatis), kategori hanya berasal dari kata yang dikenali di teks baris.

#### Scenario: Kategori dari teks menimpa saran
- **GIVEN** `kopi` pernah disimpan sebagai Coffee dan baris `kopi 18k gopay meal`
- **WHEN** baris diselesaikan
- **THEN** kategori baris adalah Meal

#### Scenario: Mode eksplisit tanpa kata kategori
- **GIVEN** `kopi` pernah disimpan sebagai Coffee dan baris `kopi 18k gopay` dalam mode eksplisit
- **WHEN** baris diselesaikan
- **THEN** baris berstatus `perlu kategori` dan Coffee hanya tersedia sebagai saran
