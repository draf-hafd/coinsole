# Spec Delta

## ADDED Requirements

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

## MODIFIED Requirements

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
