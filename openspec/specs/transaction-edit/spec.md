# transaction-edit Specification

## Purpose
Mengatur sheet edit transaksi: nominal dan keterangan terbuka, kartu ledger berpemisah tipis, penyuntingan langsung dengan numpad, serta simpan dan hapus dari header, supaya transaksi yang sudah ada dapat dikoreksi tanpa meninggalkan daftar History.

## Requirements

### Requirement: Sheet edit transaksi
Mengedit transaksi dari History atau detail rekening SHALL membuka sheet `docked` bertinggi sekitar dua pertiga layar di atas daftar yang diredupkan, dengan header berisi tombol tutup `[×]`, judul `Edit entry` (entri) atau `Edit transfer` (transfer), dan ikon hapus berwarna merah di kanan. Sheet SHALL hanya dipakai untuk mengedit transaksi yang sudah ada.

#### Scenario: Mengedit pengeluaran
- **WHEN** pengguna mengetuk transaksi pengeluaran di History
- **THEN** sheet terbuka dengan judul `Edit entry` dan ikon hapus di kanan

#### Scenario: Mengedit transfer
- **WHEN** pengguna mengetuk transfer di History
- **THEN** sheet terbuka dengan judul `Edit transfer`

#### Scenario: Biaya admin
- **WHEN** pengguna mengetuk baris biaya admin tertaut
- **THEN** sheet terbuka untuk transfer induknya

### Requirement: Nominal dan keterangan terbuka
Di bawah header SHALL tampil nominal besar terbuka tanpa kotak: `− Rp 67.000` untuk pengeluaran, `+ Rp ...` untuk pemasukan, dan `→ Rp 500.000` untuk transfer, dengan keterangan transaksi di bawahnya (`Add description...` redup bila kosong). Mengetuk nominal atau keterangan SHALL menyuntingnya di tempat.

#### Scenario: Pengeluaran
- **GIVEN** pengeluaran Rp 67.000 berketerangan `Ramen`
- **WHEN** sheet terbuka
- **THEN** nominal `− Rp 67.000` dan keterangan `Ramen` tampil di bawahnya

#### Scenario: Keterangan kosong
- **GIVEN** transaksi tanpa keterangan
- **WHEN** sheet terbuka
- **THEN** keterangan menampilkan `Add description...` redup

### Requirement: Kartu ledger
Di bawah nominal SHALL tampil satu kartu berpemisah tipis. Untuk entri: `Type` (Expense atau Income), `Account` (nama rekening), `Category` (nama kategori), dan `Date`. Untuk transfer: `From`, `To`, `Admin fee` (nominal atau `—`), dan `Date`. Nama rekening dan kategori tampil dalam warnanya sebagai teks.

#### Scenario: Entri
- **GIVEN** pengeluaran dari GoPay berkategori Meal pada 6 Desember 2026
- **WHEN** sheet terbuka
- **THEN** ledger memuat baris `Type` `Expense`, `Account` `gopay`, `Category` `Meal`, dan `Date` `6 Dec 2026`

#### Scenario: Transfer
- **GIVEN** transfer BCA ke Jago dengan biaya admin Rp 2.500 pada 11 Juni 2026
- **WHEN** sheet terbuka
- **THEN** ledger memuat `From` `bca`, `To` `jago`, `Admin fee` `Rp 2.500`, dan `Date` `11 Jun 2026`

#### Scenario: Tanpa biaya admin
- **GIVEN** transfer tanpa biaya admin
- **WHEN** sheet terbuka
- **THEN** baris `Admin fee` menampilkan `—`

### Requirement: Mengubah jenis
Mengetuk `Type` pada entri SHALL membuka dropdown kecil yang menempel di baris itu (bukan sheet) berisi Expense dan Income, masing-masing dengan kotak kecil berwarna (merah untuk Expense, hijau untuk Income); nilai `Type` di ledger juga ditampilkan dengan kotak berwarna yang sama. Mengganti jenis mengosongkan kategori. Jenis transfer SHALL tidak dapat diubah, begitu pula entri tidak dapat menjadi transfer.

#### Scenario: Mengganti jenis
- **GIVEN** pengeluaran berkategori Meal
- **WHEN** pengguna mengganti `Type` ke Income
- **THEN** kategori dikosongkan dan harus dipilih ulang dari kategori pemasukan

#### Scenario: Dropdown jenis
- **WHEN** pengguna mengetuk baris `Type`
- **THEN** dropdown kecil terbuka di bawah baris itu berisi Expense (kotak merah) dan Income (kotak hijau), tanpa sheet baru
- **AND** memilih satu menutup dropdown dan memperbarui nilai `Type`

#### Scenario: Chevron berbalik
- **WHEN** dropdown `Type` terbuka
- **THEN** chevron di baris `Type` berbalik arah ke atas
- **AND** kembali ke bawah saat dropdown menutup, baik setelah memilih maupun mengetuk di luar

#### Scenario: Warna jenis
- **GIVEN** pengeluaran
- **WHEN** ledger ditampilkan
- **THEN** nilai `Type` menampilkan kotak merah diikuti `Expense`, dan untuk pemasukan kotak hijau diikuti `Income`

#### Scenario: Transfer tidak dapat diganti jenis
- **WHEN** pengguna membuka sheet transfer
- **THEN** baris `Type` tidak tersedia

### Requirement: Mengubah rekening, kategori, dan tanggal
Mengetuk `Account`, `From`, `To`, atau `Category` SHALL membuka daftar pilihan (kategori hanya yang aktif dan cocok dengan jenis, rekening aktif beserta rekening arsip yang sedang dipakai transaksi itu). Mengetuk `Date` SHALL membuka pemilih tanggal.

#### Scenario: Memilih rekening
- **WHEN** pengguna mengetuk `Account` dan memilih BCA
- **THEN** baris `Account` menampilkan `bca`

#### Scenario: Tujuan tidak boleh sama dengan asal
- **GIVEN** transfer dengan `From` BCA
- **WHEN** pengguna membuka daftar `To`
- **THEN** BCA tidak ada dalam daftar

#### Scenario: Transaksi berkategori arsip
- **GIVEN** transaksi berkategori Coffee yang sudah diarsipkan
- **WHEN** pengguna mengubah nominalnya lalu menyimpan
- **THEN** kategori tetap Coffee, dan daftar `Category` tidak memuat Coffee

### Requirement: Menyunting nominal langsung
Mengetuk nominal SHALL memfokuskannya (garis emas, kursor blok emas, tombol hapus `×`), meredupkan ledger, dan menampilkan numpad gelap di dasar sheet dengan baris utilitas `000`, `k`, `jt`, tombol `Done` emas, dan keypad 3×4. `Done` SHALL menutup numpad dan mengembalikan tampilan. Mengetuk `Admin fee` SHALL menyunting biaya admin dengan numpad yang sama.

#### Scenario: Mengetik nominal
- **GIVEN** nominal awal Rp 67.000
- **WHEN** pengguna mengetuk nominal lalu menekan `7`, `5`, lalu `000`
- **THEN** nominal menjadi `Rp 75.000`

#### Scenario: Digit pertama mengganti nilai lama
- **GIVEN** nominal awal Rp 67.000
- **WHEN** pengguna mengetuk nominal lalu menekan `9`
- **THEN** nominal menjadi `Rp 9` dan digit berikutnya menambah ke belakangnya

#### Scenario: Utilitas bekerja pada nilai saat ini
- **GIVEN** nominal awal Rp 67.000 dan belum ada digit yang ditekan
- **WHEN** pengguna menekan `000`
- **THEN** nominal menjadi `Rp 67.000.000`

#### Scenario: Mengosongkan
- **WHEN** pengguna menekan `×` pada nominal
- **THEN** nominal menjadi kosong dan digit berikutnya menjadi nilai baru

#### Scenario: Utilitas k dan jt
- **GIVEN** nominal sedang disunting berisi `75`
- **WHEN** pengguna menekan `k`
- **THEN** nominal menjadi `Rp 75.000`

#### Scenario: Selesai
- **WHEN** pengguna menekan `Done`
- **THEN** numpad menutup dan ledger kembali penuh

#### Scenario: Biaya admin
- **GIVEN** transfer tanpa biaya admin
- **WHEN** pengguna mengetuk `Admin fee` dan mengetik `2500` lalu `Done`
- **THEN** baris `Admin fee` menampilkan `Rp 2.500`

### Requirement: Menyunting keterangan langsung
Mengetuk keterangan SHALL memfokuskannya dengan garis emas dan kursor blok, meredupkan nominal dan ledger, dan menampilkan keyboard sistem dengan tombol `Done`. `Done` SHALL menutup keyboard dan menyimpan teks di dalam sheet (tersimpan ke transaksi saat `Save Changes`).

#### Scenario: Mengubah keterangan
- **WHEN** pengguna mengetuk keterangan, mengetik `Ramen pedas level 2`, lalu `Done`
- **THEN** keterangan menampilkan `Ramen pedas level 2`

### Requirement: Menyimpan perubahan
Tombol `Save Changes` emas selebar penuh SHALL menyimpan perubahan lewat penyuntingan transaksi atau transfer yang sudah ada dan menutup sheet bila berhasil. Penyimpanan SHALL ditolak dengan pesan bila nominal nol, kategori kosong pada entri, rekening kosong bila ada rekening aktif (kecuali transaksi lama tanpa rekening), atau asal/tujuan transfer kosong atau sama. Kegagalan simpan SHALL menampilkan pesan dan sheet tetap terbuka.

#### Scenario: Menyimpan
- **GIVEN** nominal diubah menjadi Rp 75.000
- **WHEN** pengguna menekan `Save Changes`
- **THEN** transaksi tersimpan dan sheet menutup

#### Scenario: Nominal nol
- **GIVEN** nominal dikosongkan
- **WHEN** pengguna menekan `Save Changes`
- **THEN** muncul pesan nominal tidak valid dan sheet tetap terbuka

#### Scenario: Kategori kosong
- **GIVEN** jenis diganti sehingga kategori kosong
- **WHEN** pengguna menekan `Save Changes`
- **THEN** muncul pesan memilih kategori dan sheet tetap terbuka

#### Scenario: Gagal menyimpan
- **GIVEN** penyimpanan gagal
- **WHEN** pengguna menekan `Save Changes`
- **THEN** pesan kegagalan tampil dan sheet tetap terbuka dengan isi yang sama

### Requirement: Menghapus dari sheet
Ikon hapus di header SHALL meminta konfirmasi `Delete transaction?` dengan tombol `Delete` merah. Bila dikonfirmasi, transaksi (beserta biaya admin tertaut pada transfer) SHALL dihapus, sheet menutup, dan snackbar `Transaction deleted` tampil. Membatalkan konfirmasi SHALL membiarkan sheet tetap terbuka.

#### Scenario: Hapus dikonfirmasi
- **WHEN** pengguna menekan ikon hapus lalu `Delete`
- **THEN** transaksi terhapus, sheet menutup, dan snackbar `Transaction deleted` tampil

#### Scenario: Hapus dibatalkan
- **WHEN** pengguna menekan ikon hapus lalu membatalkan
- **THEN** sheet tetap terbuka tanpa perubahan

#### Scenario: Gagal menghapus
- **GIVEN** penghapusan gagal
- **WHEN** pengguna mengonfirmasi hapus
- **THEN** pesan kegagalan tampil dan sheet tetap terbuka
