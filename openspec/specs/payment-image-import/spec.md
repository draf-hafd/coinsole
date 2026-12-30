# payment-image-import Specification

## Purpose
Mempermudah pencatatan dengan membaca bukti pembayaran digital dari galeri dan mengubahnya menjadi baris entri yang diperiksa pengguna sebelum disimpan, seluruhnya di perangkat.

## Requirements

### Requirement: Memilih gambar dari galeri
Pengguna SHALL dapat memilih satu sampai sepuluh gambar sekaligus dari galeri tanpa memberi aplikasi akses ke seluruh galeri. Membatalkan pemilihan SHALL mengembalikan pengguna ke layar sebelumnya tanpa perubahan.

#### Scenario: Beberapa gambar
- **WHEN** pengguna memilih tiga gambar
- **THEN** ketiganya dibaca dan masing-masing tampil sebagai hasil terpisah

#### Scenario: Dibatalkan
- **GIVEN** `new entries` berisi dua baris
- **WHEN** pengguna membuka pemilih gambar lalu membatalkannya
- **THEN** kedua baris tidak berubah dan tidak ada pesan galat

### Requirement: Gambar tetap di perangkat
Pembacaan teks SHALL berjalan tanpa koneksi internet sejak pertama kali dipakai. Gambar dan teks hasil bacanya SHALL NOT dikirim ke luar perangkat, disimpan di database, atau ikut backup, dan salinan sementara gambar SHALL dihapus begitu sheet hasil ditutup, dengan cara apa pun.

#### Scenario: Mode pesawat
- **GIVEN** aplikasi baru dipasang dan perangkat dalam mode pesawat
- **WHEN** pengguna memindai screenshot Jago
- **THEN** hasilnya terbaca

#### Scenario: Salinan sementara
- **WHEN** sheet hasil ditutup, baik lewat tombol utama, dibatalkan, maupun saat gambar masih dibaca
- **THEN** salinan sementara gambar tidak lagi ada di penyimpanan aplikasi dan gambar asli di galeri tidak berubah

#### Scenario: Satu gambar gagal diambil dari galeri
- **GIVEN** pengguna memilih dua gambar dan salah satunya tidak dapat dibuka oleh sistem
- **WHEN** pemilih gambar mengembalikan kegagalan
- **THEN** pesan `Couldn't load one of the images` tampil, tidak ada salinan yang tertinggal, isi sesi tidak berubah, dan pengguna dapat memilih ulang

### Requirement: Status pembayaran Bank Jago
Screenshot status pembayaran berhasil Bank Jago SHALL menghasilkan satu pengeluaran berisi nama merchant, nominal, dan tanggal. Kode toko di depan nama, kota, inisial, dan teks notifikasi yang menutupi bagian atas layar SHALL NOT ikut ke keterangan.

#### Scenario: Contoh QRIS Jago
- **GIVEN** screenshot memuat `HC42 MPM ALFAMART MANGKAN`, `SEMARANG`, `Rp3.500`, dan `Sabtu, 19 Desember 2026`
- **WHEN** gambar dibaca
- **THEN** hasilnya satu pengeluaran `alfamart mangkan`, nominal 3.500, tanggal 19 Desember 2026

#### Scenario: Tertutup notifikasi
- **GIVEN** notifikasi berisi nominal dan nama merchant yang terpotong menutupi bagian atas layar
- **WHEN** gambar dibaca
- **THEN** hasilnya sama seperti tanpa notifikasi

### Requirement: Struk Alfamart per item
Struk digital Alfamart SHALL menghasilkan satu pengeluaran per baris item dengan nama item seperti tertulis dan nominal dari kolom jumlah harga. Item berjumlah lebih dari satu SHALL tetap satu baris dengan penanda `xN`. Tanggal SHALL diambil dari baris `Tgl.`. Baris total, pembayaran, kembalian, PPN, poin, dan nomor kontak SHALL NOT menjadi item.

#### Scenario: Contoh dua item
- **GIVEN** struk memuat `SEDAAP AYMBWG5S 1 15,500 15,500` dan `TEBS COOL 330ML 1 6,200 6,200` dengan `Tgl. 23-12-2026`
- **WHEN** gambar dibaca
- **THEN** hasilnya dua pengeluaran bertanggal 23 Desember 2026: `sedaap aymbwg5s` 15.500 dan `tebs cool 330ml` 6.200

#### Scenario: Jumlah lebih dari satu
- **GIVEN** struk memuat item `INDOMIE GORENG 3 3,100 9,300`
- **WHEN** gambar dibaca
- **THEN** hasilnya satu pengeluaran `indomie goreng x3` bernominal 9.300

#### Scenario: Kolom jumlah tidak terbaca
- **GIVEN** pembaca teks hanya menghasilkan `INDOMIE GORENG`, `3,100`, dan `9,300`
- **WHEN** gambar dibaca
- **THEN** hasilnya tetap `indomie goreng x3` bernominal 9.300

#### Scenario: Jumlah tidak dapat dipastikan
- **GIVEN** kolom jumlah tidak terbaca dan jumlah harga bukan kelipatan bulat harga satuan
- **WHEN** gambar dibaca
- **THEN** itemnya tetap menjadi satu pengeluaran sebesar jumlah harga, tanpa penanda `xN`

#### Scenario: Tanggal lain di struk
- **GIVEN** struk memuat tanggal kedaluwarsa poin `29-Feb-2028`
- **WHEN** gambar dibaca
- **THEN** tanggal hasil tetap dari baris `Tgl.`

### Requirement: Total only
Hasil struk SHALL tampil per item sejak awal dan menyediakan pilihan `Total only` yang menggantinya dengan satu pengeluaran `alfamart` sebesar total struk. Pilihan ini SHALL dapat dibatalkan sebelum hasil ditambahkan, dan SHALL NOT tersedia bila total tidak terbaca.

#### Scenario: Memilih total
- **GIVEN** struk dua item dengan total 21.700
- **WHEN** pengguna mengaktifkan `Total only`
- **THEN** hasil menjadi satu pengeluaran `alfamart` bernominal 21.700

#### Scenario: Kembali per item
- **GIVEN** `Total only` aktif
- **WHEN** pengguna mematikannya
- **THEN** hasil kembali dua pengeluaran

### Requirement: Status berhasil dari app lain
Gambar lain yang memuat keterangan transaksi berhasil dan nominal rupiah SHALL menghasilkan satu pengeluaran. Nominal SHALL diambil dari total berlabel bila ada, selain itu dari nominal rupiah dengan tulisan terbesar; saldo, biaya admin, poin, dan cashback SHALL NOT dipilih. Merchant dan tanggal SHALL diisi hanya bila terbaca.

#### Scenario: Merchant tidak terbaca
- **GIVEN** screenshot memuat `Transaksi Berhasil`, `Rp25.000`, dan tanggal, tanpa label merchant yang dikenal
- **WHEN** gambar dibaca
- **THEN** hasilnya satu pengeluaran 25.000 tanpa keterangan disertai peringatan `Merchant not found`

#### Scenario: Ada saldo dan biaya admin
- **GIVEN** screenshot memuat nominal Rp50.000, biaya admin Rp2.500, total Rp52.500, dan sisa saldo Rp900.000
- **WHEN** gambar dibaca
- **THEN** nominal hasil 52.500

### Requirement: Gambar yang tidak dapat dipakai
Gambar tanpa bukti transaksi yang dikenali SHALL tampil sebagai `Couldn't read this image`, dan status gagal, dibatalkan, tertunda, atau masih diproses SHALL tampil sebagai `Payment not completed`. Keduanya SHALL NOT menghasilkan baris dan SHALL NOT menghalangi gambar lain dalam pemilihan yang sama.

#### Scenario: Foto biasa
- **WHEN** pengguna memilih satu foto pemandangan
- **THEN** pesan `Couldn't read this image` tampil dan tidak ada baris yang dapat ditambahkan

#### Scenario: Sebagian terbaca
- **GIVEN** pengguna memilih satu screenshot Jago dan satu foto biasa
- **WHEN** pembacaan selesai
- **THEN** hasil Jago dapat ditambahkan dan foto biasa ditandai tidak terbaca

#### Scenario: Pembayaran tertunda
- **GIVEN** screenshot memuat `Transaksi sedang diproses` dan `Rp25.000`
- **WHEN** gambar dibaca
- **THEN** `Payment not completed` tampil tanpa baris

#### Scenario: Pembatalan yang berhasil
- **GIVEN** screenshot memuat `Transaksi berhasil dibatalkan` atau `Pembatalan Berhasil` beserta `Rp25.000`
- **WHEN** gambar dibaca
- **THEN** `Payment not completed` tampil tanpa baris

### Requirement: Pembacaan angka dan tanggal
Pemisah ribuan titik maupun koma SHALL dibaca sebagai ribuan, dan dua angka desimal di belakangnya SHALL diabaikan. Nama bulan Indonesia dan Inggris, lengkap maupun singkat, SHALL dikenali. Tanggal setelah hari ini SHALL dianggap tidak terbaca.

#### Scenario: Ribuan dengan koma
- **WHEN** teks `21,700` dibaca sebagai nominal
- **THEN** nilainya 21.700 rupiah, bukan 21,7

#### Scenario: Dengan desimal
- **WHEN** teks `Rp18.000,00` atau `Rp 18,000.00` dibaca sebagai nominal
- **THEN** nilainya 18.000 rupiah

#### Scenario: Bulan disingkat
- **WHEN** teks `19 Des 2026` atau `19 Dec 2026` dibaca sebagai tanggal
- **THEN** tanggalnya 19 Desember 2026

### Requirement: Huruf O yang terbaca di dalam angka
Huruf `O` di dalam nominal SHALL dibaca sebagai nol. Di nama item, huruf `O` SHALL menjadi nol hanya bila didahului angka dan diikuti angka atau satuan `ML`, `L`, `G`, `GR`, atau `KG`; huruf `O` lain SHALL NOT berubah.

#### Scenario: Ukuran kemasan
- **WHEN** nama item terbaca `TEBS COOL 33OML`
- **THEN** keterangannya `tebs cool 330ml`

#### Scenario: Nominal
- **WHEN** nominal terbaca `Rp3.50O`
- **THEN** nilainya 3.500 rupiah

#### Scenario: Satuan ons
- **WHEN** nama item terbaca `KOPI 16OZ`
- **THEN** keterangannya tetap `kopi 16oz`

### Requirement: Memeriksa hasil scan
Setelah pembacaan, sheet hasil SHALL menampilkan per gambar: jenisnya, ringkasan (keterangan, nominal, dan tanggal; untuk struk juga daftar item), pilihan rekening, dan peringatan. Tiap hasil SHALL dapat dikeluarkan. Tombol utama SHALL menyebut jumlah baris yang akan ditambahkan, dan menutup sheet SHALL NOT mengubah `new entries`.

#### Scenario: Menambahkan hasil
- **GIVEN** struk dua item dan satu screenshot Jago terbaca
- **WHEN** sheet hasil tampil
- **THEN** tombol utama bertuliskan `Add 3 lines`

#### Scenario: Mengeluarkan satu hasil
- **WHEN** pengguna mengeluarkan hasil Jago dari pemilihan itu
- **THEN** tombol utama menjadi `Add 2 lines`

#### Scenario: Menutup sheet
- **WHEN** pengguna menutup sheet tanpa menekan tombol utama
- **THEN** isi `new entries` tidak berubah

### Requirement: Melihat gambar asli
Tiap hasil di sheet, termasuk gambar yang tidak terbaca atau pembayarannya tidak selesai, SHALL menampilkan gambar kecil dari gambar aslinya. Mengetuknya SHALL membuka gambar utuh di layar penuh yang dapat diperbesar dan digeser, dan menutupnya SHALL mengembalikan pengguna ke sheet dengan pilihan yang tidak berubah.

#### Scenario: Membandingkan hasil
- **GIVEN** struk Alfamart terbaca, rekening Jago dipilih, dan `Total only` aktif
- **WHEN** pengguna mengetuk gambar kecilnya, memperbesar, lalu menutupnya
- **THEN** sheet hasil tampil lagi dengan rekening Jago dan `Total only` tetap aktif

#### Scenario: Gambar tidak terbaca
- **GIVEN** tiga gambar dipilih dan satu tidak terbaca
- **WHEN** sheet hasil tampil
- **THEN** kartu `Couldn't read this image` menampilkan gambar kecil dari gambar yang gagal itu

#### Scenario: Gambar tidak dapat ditampilkan
- **WHEN** berkas gambar tidak dapat ditampilkan
- **THEN** kotak pengganti tampil di tempatnya dan hasil bacanya tetap dapat ditambahkan

### Requirement: Rekening per gambar
Pengguna SHALL dapat memilih satu rekening aktif untuk tiap gambar, yang berlaku bagi semua baris dari gambar itu. Rekening SHALL terisi awal hanya bila app sumbernya dikenali dan tepat satu rekening aktif bernama sesuai. Teks metode bayar di struk SHALL NOT dipakai untuk menebak rekening. Rekening boleh dibiarkan kosong.

#### Scenario: Jago dikenali
- **GIVEN** hanya satu rekening aktif yang namanya memuat `Jago`
- **WHEN** screenshot Jago terbaca
- **THEN** rekening itu terisi dan dapat diganti

#### Scenario: Tulisan bank di struk
- **GIVEN** struk Alfamart memuat `QRIS CPM BCA` dan ada rekening BCA
- **WHEN** struk terbaca
- **THEN** rekening kosong dengan petunjuk `Choose account`

#### Scenario: Keterangan memuat nama rekening
- **GIVEN** ada rekening BCA dan hasil dengan merchant `WARUNG BCA`
- **WHEN** hasil ditambahkan tanpa memilih rekening
- **THEN** kata `bca` dikenali dan diwarnai sebagai rekening, sama seperti bila baris itu diketik

#### Scenario: Dibiarkan kosong
- **GIVEN** keterangan hasil tidak memuat nama rekening
- **WHEN** pengguna menambahkan hasil tanpa memilih rekening
- **THEN** barisnya masuk ke `new entries` dengan status `needs account`

### Requirement: Peringatan hasil baca
Sheet hasil SHALL memperingatkan bila jumlah item berbeda dari total struk (dengan menyebut kedua angka), total struk tidak terbaca, tanggal tidak terbaca, atau merchant tidak terbaca. Peringatan SHALL NOT menghalangi hasil ditambahkan.

#### Scenario: Jumlah berbeda
- **GIVEN** item terbaca berjumlah 24.700 dan total struk 21.700
- **WHEN** sheet hasil tampil
- **THEN** peringatan `Items 24.700 ≠ total 21.700` tampil dan `Total only` tersedia

#### Scenario: Tanggal tidak terbaca
- **WHEN** gambar tidak memuat tanggal yang dikenal
- **THEN** peringatan `Date not found, using today` tampil dan barisnya bertanggal hari ini

### Requirement: Peringatan kemungkinan dobel
Sheet hasil SHALL menandai `Possible duplicate` bila pengeluaran atau transfer dengan tanggal dan nominal yang sama sudah tersimpan, sudah ada di sesi `new entries`, atau ada di gambar lain pada pemilihan yang sama. Untuk struk, nominal tiap item dan totalnya SHALL ikut dibandingkan. Hasil SHALL tetap dapat ditambahkan. Requirement ini berlaku untuk bukti pembayaran dan struk; baris riwayat ditandai per baris.

#### Scenario: Sudah tercatat
- **GIVEN** pengeluaran 3.500 pada 19 Desember 2026 sudah tersimpan
- **WHEN** screenshot Jago 3.500 bertanggal sama terbaca
- **THEN** hasilnya bertanda `Possible duplicate`

#### Scenario: Struk dan bukti bayar yang sama
- **GIVEN** struk bertotal 21.700 dan status pembayaran 21.700 bertanggal sama dipilih bersamaan
- **WHEN** sheet hasil tampil
- **THEN** keduanya bertanda `Possible duplicate`

#### Scenario: Tetap ditambahkan
- **WHEN** pengguna menekan tombol utama dengan hasil yang bertanda
- **THEN** barisnya tetap ditambahkan

### Requirement: Hasil menjadi baris teks
Tiap pengeluaran SHALL menjadi baris teks biasa berawalan `-`, dan tiap pemasukan berawalan `+`, berisi keterangan, nominal, nama rekening bila dipilih, dan nama kategori bila keterangan yang sama pernah dicatat dengan kategori yang masih aktif. Transfer SHALL menjadi baris `Asal > Tujuan nominal`. Baris SHALL terbaca dengan jenis, nominal, dan rekening yang sama seperti di sheet hasil, dan SHALL dapat disunting seperti baris yang diketik.

#### Scenario: Struk dengan rekening
- **GIVEN** struk dua item dengan rekening Jago dan tanpa riwayat kategori
- **WHEN** hasil ditambahkan
- **THEN** barisnya `- sedaap aymbwg5s 15.500 Jago` dan `- tebs cool 330ml 6.200 Jago`, keduanya berstatus `pick cat`

#### Scenario: Pernah dicatat
- **GIVEN** `tebs cool 330ml` pernah disimpan dengan kategori Snack
- **WHEN** hasil ditambahkan dengan rekening Jago
- **THEN** barisnya `- tebs cool 330ml 6.200 Jago Snack` dan berstatus siap

#### Scenario: Merchant berawalan nama rekening
- **GIVEN** ada rekening BCA
- **WHEN** hasil dengan merchant `BCA EXPO` ditambahkan
- **THEN** barisnya terbaca pengeluaran, bukan transfer

#### Scenario: Pemasukan dari riwayat
- **WHEN** pemasukan `budi santoso` 14.000 dengan rekening Jago ditambahkan
- **THEN** barisnya `+ budi santoso 14.000 Jago` dan terbaca pemasukan

#### Scenario: Transfer dari riwayat
- **WHEN** top up 200.000 dari Jago ke GoPay ditambahkan
- **THEN** barisnya `Jago > GoPay 200.000` dan terbaca transfer

### Requirement: Riwayat transaksi Bank Jago
Screenshot layar riwayat Bank Jago SHALL menghasilkan satu baris per transaksi berisi keterangan, nominal, tanggal, dan arah dari tanda `-` atau `+`. Inisial di lingkaran, judul layar, kolom pencarian, dan waktu pembaruan SHALL NOT ikut terbaca sebagai transaksi. Pembacaan bukti pembayaran dan struk SHALL tidak berubah.

#### Scenario: Satu layar penuh
- **GIVEN** screenshot riwayat memuat 11 transaksi lengkap
- **WHEN** gambar dibaca
- **THEN** hasilnya 11 baris dengan tanggalnya masing-masing

#### Scenario: Satu transaksi
- **GIVEN** baris riwayat memuat `WARUNG SAYUR MAJU`, `-Rp8.000`, `24 Des 2026`, dan `Belanja`
- **WHEN** gambar dibaca
- **THEN** hasilnya pengeluaran `warung sayur maju` 8.000 bertanggal 24 Desember 2026

#### Scenario: Nama memuat kata status
- **GIVEN** salah satu nama di riwayat memuat kata `pending` atau `berhasil`
- **WHEN** gambar dibaca
- **THEN** gambar tetap terbaca sebagai riwayat

#### Scenario: Judul tidak terlihat
- **GIVEN** screenshot riwayat digulir sehingga judul `Aktivitas` tidak ada, dengan beberapa transaksi lengkap
- **WHEN** gambar dibaca
- **THEN** transaksinya tetap terbaca

#### Scenario: Riwayat app lain
- **GIVEN** screenshot riwayat app lain berjudul `Aktivitas` tanpa label jenis yang dipakai Bank Jago
- **WHEN** gambar dibaca
- **THEN** gambar tidak dianggap riwayat Bank Jago dan rekening Jago tidak terisi

### Requirement: Baris riwayat yang terpotong
Transaksi yang keterangan, nominal, atau tanggalnya tidak terlihat SHALL NOT ditambahkan maupun diisi dari baris tetangga, dan kartu SHALL memberi tahu `Some rows were cut off`.

#### Scenario: Terpotong di bawah
- **GIVEN** transaksi terakhir hanya memperlihatkan nama dan nominal
- **WHEN** gambar dibaca
- **THEN** transaksi itu tidak ada di daftar dan `Some rows were cut off` tampil

### Requirement: Memilih baris riwayat
Kartu riwayat SHALL menampilkan tiap transaksi dengan kotak centang, jumlah yang ditemukan, dan jumlah yang dipilih, serta aksi `Select all` atau `Clear all`. Hanya baris tercentang yang SHALL ditambahkan dan dihitung tombol utama. Transaksi tanpa tanda `-` atau `+` SHALL tidak tercentang sejak awal.

#### Scenario: Melepas centang
- **GIVEN** 8 dari 11 baris tercentang
- **WHEN** pengguna melepas satu centang
- **THEN** kartu menampilkan `11 found · 7 selected` dan tombol utama `Add 7 lines`

#### Scenario: Nominal tanpa tanda
- **GIVEN** riwayat memuat `Pencairan Dana` dengan `Rp200.000` tanpa tanda
- **WHEN** sheet hasil tampil
- **THEN** barisnya terlihat tanpa centang, nominalnya tanpa tanda, memuat petunjuk `Check type`, dan dapat dicentang

#### Scenario: Tidak ada yang dipilih
- **WHEN** semua centang di semua kartu dilepas
- **THEN** tombol utama tidak dapat ditekan

### Requirement: Jenis baris riwayat
Tiap baris riwayat SHALL berjenis pengeluaran, pemasukan, atau transfer: `-` menjadi pengeluaran, `+` menjadi pemasukan, dan `Top up` keluar menjadi transfer bila ada minimal dua rekening aktif. Pengguna SHALL dapat mengganti jenisnya sebelum ditambahkan.

#### Scenario: Mengganti menjadi transfer
- **GIVEN** baris keluar 200.000 terbaca sebagai pengeluaran dan rekening gambar Jago
- **WHEN** pengguna mengganti jenisnya menjadi transfer dan memilih rekening Tabungan
- **THEN** barisnya menjadi transfer dari Jago ke Tabungan

#### Scenario: Transfer masuk
- **GIVEN** baris masuk 200.000 dan rekening gambar Jago
- **WHEN** pengguna mengganti jenisnya menjadi transfer dan memilih rekening GoPay
- **THEN** barisnya menjadi transfer dari GoPay ke Jago

#### Scenario: Satu rekening
- **GIVEN** hanya ada satu rekening aktif
- **WHEN** baris `Top up` terbaca
- **THEN** jenisnya pengeluaran dan pilihan transfer tidak tersedia

### Requirement: Rekening transfer harus lengkap
Selama ada transfer tercentang yang belum punya rekening asal dan tujuan, barisnya SHALL menampilkan `Choose account` dan tombol utama SHALL NOT dapat ditekan. Rekening asal dan tujuan SHALL NOT sama.

#### Scenario: Top up tanpa tujuan
- **GIVEN** baris `Top up` tercentang dan rekening lawannya belum dipilih
- **WHEN** sheet hasil tampil
- **THEN** barisnya memuat `Choose account` dan tombol utama nonaktif

#### Scenario: Melepas centang transfer
- **WHEN** pengguna melepas centang baris itu
- **THEN** tombol utama aktif kembali bila masih ada baris lain yang tercentang

### Requirement: Riwayat yang sudah tercatat
Baris riwayat dengan tanggal, nominal, dan arah yang sama dengan transaksi tersimpan atau baris di sesi `new entries` SHALL ditandai `Already recorded` dan tidak tercentang. Satu transaksi tercatat SHALL menandai paling banyak satu baris. Baris bertanda SHALL tetap dapat dicentang.

#### Scenario: Sudah tersimpan
- **GIVEN** pengeluaran 25.000 pada 21 Desember 2026 sudah tersimpan
- **WHEN** riwayat memuat transaksi keluar 25.000 pada tanggal itu
- **THEN** barisnya bertanda `Already recorded` tanpa centang

#### Scenario: Dua pembelian yang sama
- **GIVEN** riwayat memuat dua transaksi keluar 8.000 pada 24 Desember dan baru satu yang tersimpan
- **WHEN** sheet hasil tampil
- **THEN** hanya satu baris bertanda `Already recorded`

#### Scenario: Arah berbeda
- **GIVEN** pemasukan 14.000 pada 22 Desember sudah tersimpan
- **WHEN** riwayat memuat transaksi keluar 14.000 pada tanggal itu
- **THEN** barisnya tidak ditandai

### Requirement: Riwayat yang tumpang tindih
Bila beberapa gambar dalam satu pemilihan memuat transaksi yang sama, kemunculan berikutnya SHALL ditandai `In another image` dan tidak tercentang. Transaksi kembar di dalam satu gambar SHALL dianggap transaksi berbeda.

#### Scenario: Dua screenshot berurutan
- **GIVEN** dua screenshot riwayat dengan tiga transaksi yang sama
- **WHEN** keduanya dipilih bersamaan
- **THEN** ketiganya tercentang di gambar pertama dan bertanda `In another image` di gambar kedua

#### Scenario: Bukti pembayaran dan riwayat
- **GIVEN** bukti pembayaran Jago 3.500 dan riwayat yang memuat transaksi yang sama dipilih bersamaan
- **WHEN** sheet hasil tampil
- **THEN** bukti pembayarannya tidak ditandai dan baris riwayatnya bertanda `In another image`
