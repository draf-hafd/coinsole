# shared-ui Specification

## Purpose

Mengatur perilaku dan tampilan dasar komponen yang dipakai lintas layar Coinsole (font, keterbacaan teks, toggle, dialog konfirmasi, dan bar progres dither), supaya semua layar tampil seragam dan app tetap berfungsi penuh tanpa internet.

## Requirements

### Requirement: Font dibundel dan tidak diunduh saat runtime
App SHALL menampilkan seluruh teks dengan IBM Plex Mono yang dibundel di dalam app (bobot Regular, Medium, SemiBold, dan Bold), dan SHALL NOT mengunduh font dari jaringan saat runtime.

#### Scenario: Instalasi pertama tanpa internet
- **GIVEN** perangkat tidak punya koneksi internet dan app baru saja diinstal
- **WHEN** pengguna membuka app untuk pertama kali
- **THEN** semua teks tampil dengan IBM Plex Mono, bukan font bawaan sistem

#### Scenario: Tidak ada permintaan jaringan untuk font
- **WHEN** layar apa pun dirender
- **THEN** app tidak melakukan permintaan jaringan untuk mengambil file font

### Requirement: Teks utama memenuhi kontras WCAG AA
Warna teks primer, sekunder, dan muted SHALL memiliki rasio kontras minimal 4,5:1 terhadap latar kanvas dan permukaan kartu, supaya tetap terbaca di tema gelap.

#### Scenario: Teks primer di atas kanvas
- **WHEN** teks primer ditampilkan di atas latar kanvas
- **THEN** rasio kontrasnya minimal 4,5:1

#### Scenario: Teks muted di atas kartu
- **WHEN** teks muted ditampilkan di atas permukaan kartu
- **THEN** rasio kontrasnya minimal 4,5:1

### Requirement: Angka memakai lebar tabular
Gaya teks yang disediakan untuk nominal uang, persentase, tanggal, dan penghitung SHALL memakai angka berlebar tabular, supaya angka pada baris yang berbeda tersusun sejajar.

#### Scenario: Dua nominal ditampilkan bersusun
- **WHEN** dua nominal dengan jumlah digit sama ditampilkan pada dua baris berurutan dengan gaya teks nominal
- **THEN** setiap digit menempati lebar yang sama sehingga kolomnya sejajar

### Requirement: Toggle on/off
Kontrol toggle SHALL menampilkan keadaan nyala atau mati sesuai nilainya, SHALL memanggil callback dengan nilai kebalikan saat disentuh, dan SHALL mengabaikan sentuhan saat tidak ada callback (nonaktif). Area sentuhnya SHALL minimal 44 x 44 piksel logis. Toggle SHALL mengabarkan keadaan nyala atau mati ke layanan aksesibilitas.

#### Scenario: Menyalakan toggle
- **GIVEN** toggle dalam keadaan mati
- **WHEN** pengguna menyentuhnya
- **THEN** callback dipanggil dengan nilai `true`

#### Scenario: Mematikan toggle
- **GIVEN** toggle dalam keadaan nyala
- **WHEN** pengguna menyentuhnya
- **THEN** callback dipanggil dengan nilai `false`

#### Scenario: Toggle nonaktif
- **GIVEN** toggle tidak memiliki callback
- **WHEN** pengguna menyentuhnya
- **THEN** keadaannya tidak berubah

#### Scenario: Pembaca layar
- **GIVEN** toggle dalam keadaan nyala
- **WHEN** layanan aksesibilitas membaca toggle itu
- **THEN** toggle terbaca sebagai kontrol yang sedang menyala

### Requirement: Dialog konfirmasi dengan pratinjau opsional
Dialog konfirmasi SHALL tetap menampilkan judul, pesan, serta tombol batal dan konfirmasi dengan hasil boolean seperti sebelumnya, dan SHALL dapat menampilkan satu blok pratinjau opsional di antara pesan dan tombol. Tanpa pratinjau, isi dialog SHALL tidak berubah.

#### Scenario: Dialog tanpa pratinjau
- **WHEN** dialog konfirmasi dipanggil tanpa pratinjau
- **THEN** dialog hanya menampilkan judul, pesan, dan tombol, dan menghasilkan `true` saat dikonfirmasi serta `false` saat dibatalkan

#### Scenario: Dialog dengan pratinjau
- **WHEN** dialog konfirmasi dipanggil dengan pratinjau (misalnya ringkasan transaksi yang akan dihapus)
- **THEN** pratinjau tampil di antara pesan dan tombol, dan hasil konfirmasi tetap `true` atau `false`

### Requirement: Bar progres dither
Bar progres dither SHALL memiliki tinggi 8 piksel dan menggambar proporsi terisi sebagai blok padat dari tepi kiri sampai lebar yang dibulatkan ke kelipatan 4 piksel terdekat, diikuti jeda kosong 2 piksel, lalu transisi lima kolom dari titik-titik 2 x 2 piksel pada tiga baris (y = 0, 3, 6) yang opasitasnya menurun, lalu sisa jalur berupa titik-titik jalur yang berulang tiap 4 piksel. Bar SHALL NOT menggambar di luar lebarnya.

#### Scenario: Transisi lima kolom
- **GIVEN** blok padat selebar `w`
- **WHEN** bar digambar
- **THEN** kolom transisi berada di `w+2` (ketiga baris, opasitas 0,95), `w+6` (baris 0 dan 6, opasitas 0,72), `w+10` (baris 3 opasitas 0,72 dan baris 6 opasitas 0,45), `w+14` (baris 0, opasitas 0,45), dan `w+18` (baris 3, opasitas 0,24)
- **AND** posisi lain pada kolom-kolom itu memakai warna titik jalur

#### Scenario: Jalur kosong setelah transisi
- **WHEN** bar digambar dengan blok padat selebar `w`
- **THEN** mulai `x = w+22` setiap 4 piksel ketiga baris digambar dengan warna titik jalur

#### Scenario: Proporsi dibulatkan ke grid
- **GIVEN** proporsi terisi yang setara 41 piksel pada bar selebar 120 piksel
- **WHEN** bar digambar
- **THEN** lebar blok padat adalah 40 piksel

#### Scenario: Bar kosong
- **GIVEN** proporsi terisi 0
- **WHEN** bar digambar
- **THEN** tidak ada blok padat dan jeda serta transisi dimulai dari tepi kiri

#### Scenario: Tidak keluar dari lebar bar
- **GIVEN** proporsi terisi mendekati penuh
- **WHEN** bar digambar
- **THEN** tidak ada elemen yang digambar di luar lebar bar

### Requirement: Kartu datar tanpa border
Kartu bersama SHALL tampil sebagai permukaan datar (warna permukaan kartu) tanpa border secara default, bersudut sesuai radius kartu. Kartu SHALL dapat diminta berborder secara eksplisit untuk kasus ketika tepinya harus terbaca di atas permukaan selain kanvas. Pemisah antar-baris di dalam kartu SHALL berupa garis tipis yang inset, bukan border kartu.

#### Scenario: Kartu di atas kanvas
- **WHEN** kartu ditampilkan langsung di atas latar kanvas tanpa opsi border
- **THEN** kartu tidak memiliki border dan hanya dibedakan oleh warna permukaannya

#### Scenario: Kartu berborder eksplisit
- **WHEN** kartu diminta berborder
- **THEN** kartu menampilkan border tipis dengan warna border standar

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
Sheet form SHALL dapat tampil dalam varian `docked`: menempel di tepi bawah selebar layar, sudut atas membulat 14 piksel, border atas 1,5 piksel warna border standar, berlatar kanvas, dengan pegangan kecil di atas. Headernya SHALL berisi tombol tutup `[x]` berbingkai di kiri, judul huruf biasa tepat di tengah, dan aksi opsional di kanan (hapus berwarna merah, atau tautan teks seperti `Manage`). Papan ketik SHALL mendorong isi ke atas. Sheet yang tidak memilih varian ini SHALL tampil seperti sebelumnya.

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

#### Scenario: Aksi tautan teks
- **GIVEN** sheet dibuka dengan aksi kanan berupa tautan teks `Manage`
- **WHEN** header dirender
- **THEN** tautan tampil utuh di kanan tanpa dipotong
- **AND** judul tetap berada di tengah header

### Requirement: Tombol utama sheet docked
Sheet `docked` yang berisi form SHALL menampilkan satu tombol utama emas selebar penuh setinggi 44 piksel dengan label huruf biasa di bagian bawah, tanpa tombol batal terpisah; menutup sheet dilakukan lewat `[x]`. Sheet `docked` yang berisi pilihan yang langsung berlaku saat dipilih SHALL NOT menampilkan tombol utama.

#### Scenario: Tombol utama
- **WHEN** sheet `docked` berisi form dirender
- **THEN** tombol utama emas setinggi 44 selebar isi tampil dengan label huruf biasa dan tidak ada tombol `Cancel`

#### Scenario: Sheet pilihan
- **WHEN** sheet `docked` berisi daftar pilihan dirender
- **THEN** tidak ada tombol utama dan memilih satu baris langsung menutup sheet

### Requirement: Penanda pada bar dither
Bar progres dither SHALL menerima posisi penanda opsional (0 sampai 1). Bila diberikan, bar menggambar garis tegak berwarna teks utama selebar 2 poin dan setinggi 12 poin yang berpusat vertikal pada bar, di posisi proporsional terhadap lebar bar, dijepit agar tidak keluar dari lebar bar. Tanpa penanda, tampilan bar tidak berubah.

#### Scenario: Dengan penanda
- **GIVEN** bar selebar 200 poin dan penanda di 0,5
- **WHEN** bar digambar
- **THEN** garis penanda 2 x 12 poin berada di sekitar x = 100 dan melewati bar 2 poin di atas dan bawah

#### Scenario: Penanda di tepi
- **GIVEN** penanda di 1,0
- **WHEN** bar digambar
- **THEN** seluruh garis penanda tetap berada di dalam lebar bar

#### Scenario: Tanpa penanda
- **WHEN** bar digambar tanpa penanda
- **THEN** geometri bar sama seperti sebelum penanda ada

### Requirement: Numpad gelap
Aplikasi SHALL menyediakan numpad gelap sebagai komponen bersama: baris utilitas `000`, `k`, `jt` di kiri dan tombol `Done` emas di kanan, di atas keypad 3×4 berisi `1` sampai `9`, `00`, `0`, dan hapus mundur. Setiap tombol SHALL berarea sentuh minimal 44 poin tinggi dan berlabel aksesibilitas. `000` menambahkan tiga nol, `k` mengalikan nominal dengan 1.000, `jt` mengalikan dengan 1.000.000, dan hapus mundur membuang satu digit.

#### Scenario: Mengetik digit
- **WHEN** pengguna menekan `7` lalu `5`
- **THEN** nominal terikat berisi 75

#### Scenario: Utilitas
- **GIVEN** nominal 75
- **WHEN** pengguna menekan `000`
- **THEN** nominal menjadi 75.000

#### Scenario: Pengali
- **GIVEN** nominal 5
- **WHEN** pengguna menekan `jt`
- **THEN** nominal menjadi 5.000.000

#### Scenario: Hapus mundur
- **GIVEN** nominal 75.000
- **WHEN** pengguna menekan hapus mundur
- **THEN** nominal menjadi 7.500

#### Scenario: Batas digit
- **GIVEN** nominal sudah mencapai batas digit
- **WHEN** pengguna menekan digit lagi
- **THEN** nominal tidak berubah

#### Scenario: Done
- **WHEN** pengguna menekan `Done`
- **THEN** callback selesai dipanggil

### Requirement: Umpan balik tekan tanpa percikan
Menekan elemen interaktif SHALL NOT memunculkan percikan, lingkaran, atau kotak sorotan di belakangnya, termasuk di dialog dan kalender. Elemen yang sebelumnya memakai efek itu SHALL meredupkan isinya selama ditekan dan mengembalikannya saat dilepas, juga pada ketukan cepat. Elemen nonaktif SHALL NOT bereaksi. Tombol yang sudah punya warna tekan sendiri SHALL tidak berubah, dan sel kalender hanya kehilangan percikannya. Ukuran area ketuk dan label aksesibilitas SHALL tidak berubah.

#### Scenario: Ikon mata
- **WHEN** pengguna menekan ikon mata di Home
- **THEN** ikonnya meredup tanpa kotak atau percikan putih, dan pulih setelah dilepas

#### Scenario: Panah History
- **WHEN** pengguna menekan `‹` atau `›` di baris navigasi History
- **THEN** panahnya meredup tanpa kotak atau percikan putih

#### Scenario: Elemen nonaktif
- **GIVEN** panah yang tidak dapat dipakai karena tidak ada periode berikutnya
- **WHEN** pengguna menekannya
- **THEN** tampilannya tidak berubah
