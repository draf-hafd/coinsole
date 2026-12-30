# Spec Delta

## ADDED Requirements

### Requirement: Baris scan di kartu input
Bagian bawah kartu `~$ INPUT` SHALL memuat satu baris tetap berisi keterangan `Offline OCR · max 10 imgs` di kiri dan tombol `Scan receipt` berikon di kanan (area ketuk minimal 44 poin). Baris ini SHALL NOT ikut bergulir bersama baris entri dan SHALL tetap tampil saat keyboard terbuka. Header layar SHALL NOT memuat tombol scan.

#### Scenario: Tombol scan
- **WHEN** pengguna mengetuk `Scan receipt`
- **THEN** pemilih gambar terbuka

#### Scenario: Banyak baris
- **GIVEN** sesi berisi lebih banyak baris daripada yang muat di layar
- **WHEN** pengguna menggulir baris entri dengan keyboard terbuka
- **THEN** baris scan tetap di tempatnya

#### Scenario: Layar sempit
- **GIVEN** lebar layar 320 poin
- **WHEN** baris scan ditampilkan
- **THEN** tombol tampil utuh dan keterangannya dipotong dengan elipsis bila tidak muat

### Requirement: Preview mengalah pada area ketik
Saat ruang tidak cukup, misalnya ketika keyboard terbuka, panel `LIVE RECEIPT PREVIEW` SHALL mengecil bertahap (tiga baris, dua, satu, hanya judul dan net, lalu hilang) sampai area ketik muat dua baris entri, atau minimal satu baris di layar terkecil. Baris yang tampil SHALL yang terbaru. Panel SHALL kembali seperti semula begitu ruangnya cukup. Tata letak SHALL NOT overflow.

#### Scenario: HP biasa setelah tiga entri
- **GIVEN** layar 390 x 844 dengan keyboard 336 poin dan tiga entri bernominal
- **WHEN** layar ditampilkan
- **THEN** area ketik setinggi minimal dua baris dan preview menampilkan entri terbaru yang masih muat

#### Scenario: Layar terkecil
- **GIVEN** layar 320 x 568 dengan keyboard 253 poin
- **WHEN** layar ditampilkan
- **THEN** preview hilang, area ketik muat minimal satu baris, dan baris scan tetap tampil tanpa overflow

#### Scenario: Keyboard ditutup
- **GIVEN** preview sedang mengecil karena keyboard
- **WHEN** keyboard ditutup
- **THEN** preview kembali menampilkan sampai tiga baris

### Requirement: Tombol bawah di atas navigasi sistem
Saat keyboard tertutup, seluruh baris tombol bawah `new entries` SHALL berada di atas bar navigasi sistem dan dapat diketuk. Saat keyboard terbuka, SHALL NOT ada jarak tambahan antara tombol dan keyboard.

#### Scenario: Navigasi tiga tombol
- **GIVEN** perangkat memakai navigasi tiga tombol
- **WHEN** keyboard ditutup
- **THEN** baris `+ - +date > adm k jt TAB ⌫` tampil utuh di atas bar navigasi

### Requirement: Baris hasil scan masuk ke sesi
Baris hasil scan SHALL ditambahkan di akhir sesi, terurut dari tanggal terlama, dengan judul tanggal `dd/MM/yyyy` di depan tiap tanggal yang berbeda dari tanggal yang sedang berlaku. Baris yang sudah ada SHALL NOT berubah teks maupun tanggalnya, dan baris kosong di akhir sesi SHALL dipakai lebih dulu. Fokus SHALL berpindah ke baris hasil pertama yang perlu diperbaiki, atau baris terakhir bila semuanya siap.

#### Scenario: Sesi kosong
- **GIVEN** `new entries` baru dibuka pada 24 Desember 2026
- **WHEN** hasil bertanggal 19 dan 23 Desember 2026 ditambahkan
- **THEN** sesi berisi `19/12/2026` beserta barisnya lalu `23/12/2026` beserta barisnya, tanpa baris kosong di awal

#### Scenario: Sesi berisi
- **GIVEN** sesi sudah berisi `kopi 18k gopay` bertanggal hari ini
- **WHEN** hasil bertanggal kemarin ditambahkan
- **THEN** `kopi 18k gopay` tetap di tempatnya dan bertanggal hari ini, dan hasilnya berada di bawah judul tanggal kemarin

#### Scenario: Tanggal yang sama
- **GIVEN** tanggal yang berlaku di akhir sesi adalah hari ini
- **WHEN** hasil bertanggal hari ini ditambahkan
- **THEN** tidak ada judul tanggal baru

#### Scenario: Menutup setelah scan
- **GIVEN** baris hasil scan belum disimpan
- **WHEN** pengguna menekan `×`
- **THEN** dialog `Close without saving?` tampil
