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
