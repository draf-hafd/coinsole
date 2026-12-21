## ADDED Requirements

### Requirement: Tombol tambah mengambang
Aksi tambah di sub-view SHALL berupa tombol persegi 48x48 berwarna aksen emas dengan ikon plus gelap, sudut 4 piksel, dan border 1 piksel emas tua, melayang di kanan bawah (20 piksel dari kanan, 24 piksel dari bawah di atas area aman). Tombol SHALL memanggil callback saat disentuh dan terbaca oleh layanan aksesibilitas sebagai tombol `Add`.

#### Scenario: Posisi dan ukuran
- **WHEN** sub-view dirender
- **THEN** tombol tambah berukuran 48x48 dan menempel di kanan bawah dengan jarak 20 dari kanan dan 24 dari bawah

#### Scenario: Ditekan
- **WHEN** pengguna menyentuh tombol tambah
- **THEN** callback dipanggil satu kali

### Requirement: Kerangka sub-view
Kerangka sub-view SHALL menampilkan top bar 50 piksel berisi tombol kembali berbingkai 32x32 dan judul, tanpa slot aksi di sisi kanan. Isi daftar SHALL diberi ruang kosong 84 piksel di bagian bawah (di atas area aman) supaya baris terakhir dapat digulir melewati tombol tambah.

#### Scenario: Top bar bersih
- **WHEN** sub-view dirender
- **THEN** top bar hanya berisi tombol kembali dan judul

#### Scenario: Baris terakhir tidak tertutup
- **GIVEN** daftar yang lebih panjang dari layar
- **WHEN** pengguna menggulir sampai akhir
- **THEN** baris terakhir berhenti di atas tombol tambah, tidak tertutup olehnya

### Requirement: Sheet form docked
Sheet form SHALL dapat tampil dalam varian `docked`: menempel di tepi bawah selebar layar, sudut atas membulat 14 piksel, border atas 1,5 piksel warna border standar, berlatar kanvas, dengan pegangan kecil di atas. Headernya SHALL berisi tombol tutup `[x]` berbingkai di kiri, judul huruf biasa di tengah, dan aksi opsional di kanan (hapus, berwarna merah). Papan ketik SHALL mendorong isi ke atas. Sheet yang tidak memilih varian ini SHALL tampil seperti sebelumnya.

#### Scenario: Tampilan docked
- **WHEN** sheet form dibuka dengan varian `docked`
- **THEN** sheet menempel di dasar layar selebar layar dengan sudut atas bulat dan header `[x]`, judul, dan aksi opsional

#### Scenario: Menutup
- **WHEN** pengguna menekan `[x]`
- **THEN** sheet menutup tanpa menyimpan

#### Scenario: Sheet lain tidak berubah
- **WHEN** sheet transaksi dibuka
- **THEN** sheet tetap tampil sebagai kartu melayang seperti sebelumnya

#### Scenario: Aksi hapus opsional
- **GIVEN** sheet dibuka tanpa aksi hapus
- **WHEN** sheet dirender
- **THEN** sisi kanan header kosong

### Requirement: Tombol utama sheet docked
Sheet `docked` SHALL menampilkan satu tombol utama emas selebar penuh setinggi 44 piksel dengan label huruf biasa di bagian bawah, tanpa tombol batal terpisah; menutup sheet dilakukan lewat `[x]`.

#### Scenario: Tombol utama
- **WHEN** sheet `docked` dirender
- **THEN** tombol utama emas setinggi 44 selebar isi tampil dengan label huruf biasa dan tidak ada tombol `Cancel`
