# pin-lock-screen Specification

## Purpose
Mengatur tampilan dan perilaku layar PIN lokal (buka kunci, buat PIN, reset PIN): slot dan keypad, penanda salah PIN, pembatasan percobaan dengan hitung mundur, aturan tampilnya tautan bantuan, dan konfirmasi reset yang berpagar.

## Requirements

### Requirement: Identitas dan prompt di layar PIN
Layar buka kunci dan buat PIN SHALL menampilkan mark pixel `~$_` (tanda `~` berwarna terang dan `$_` berwarna aksen), judul `Coinsole`, dan satu baris prompt di bawahnya. Warna mark SHALL tetap utuh pada semua keadaan, termasuk saat salah PIN dan saat terkunci. Layar SHALL NOT menampilkan efek garis pindai (scanline).

#### Scenario: Keadaan awal buka kunci
- **WHEN** layar buka kunci dibuka dan belum ada PIN salah
- **THEN** mark `~$_`, judul `Coinsole`, dan prompt `Enter 4-digit PIN` tampil

#### Scenario: Mark saat salah PIN
- **GIVEN** pengguna baru saja salah memasukkan PIN
- **WHEN** layar menampilkan keadaan error
- **THEN** warna mark tidak berubah menjadi warna error

### Requirement: Slot PIN
Layar SHALL menampilkan empat slot PIN. Slot yang sudah terisi SHALL menampilkan penanda terisi tanpa membocorkan digit, slot yang sedang menunggu digit berikutnya SHALL menampilkan kursor dan berbeda dari slot kosong, dan slot setelahnya SHALL tampil kosong. Satu digit SHALL mengisi tepat satu slot.

#### Scenario: Dua digit terisi
- **WHEN** pengguna mengetik dua digit
- **THEN** dua slot pertama tampil terisi, slot ketiga menampilkan kursor, dan slot keempat kosong

#### Scenario: Digit tidak terbaca
- **WHEN** pengguna mengetik digit
- **THEN** angka yang diketik tidak tampil sebagai teks pada layar

### Requirement: Keypad
Keypad SHALL berupa grid 3 kolom x 4 baris berisi digit 1-9, 0, dan tombol hapus; sel kiri-bawah SHALL kosong. Setiap tombol SHALL berukuran sentuh minimal 44 x 44 piksel logis dan memberi umpan balik saat ditekan. Tombol hapus SHALL berwarna netral, bukan warna error, dan terbaca sebagai "Delete" oleh layanan aksesibilitas. Menekan hapus SHALL menghapus digit terakhir yang diketik.

#### Scenario: Menghapus digit
- **GIVEN** pengguna telah mengetik `1`, `2`
- **WHEN** pengguna menekan hapus lalu mengetik `3`, `4`, `5`
- **THEN** PIN yang diverifikasi adalah `1345`

#### Scenario: Sel kiri-bawah kosong
- **WHEN** keypad dirender
- **THEN** sel kiri-bawah tidak berisi tombol apa pun

### Requirement: Verifikasi otomatis di digit keempat
Layar buka kunci SHALL memverifikasi PIN segera setelah digit keempat diketik, tanpa tombol konfirmasi. PIN yang benar SHALL membuka kunci. Selama verifikasi berjalan, digit tambahan SHALL diabaikan.

#### Scenario: PIN benar
- **WHEN** pengguna mengetik PIN yang benar
- **THEN** aplikasi terbuka kuncinya

#### Scenario: Digit saat verifikasi
- **GIVEN** empat digit sudah diketik dan verifikasi sedang berjalan
- **WHEN** pengguna menekan digit lain
- **THEN** digit itu tidak ditambahkan

### Requirement: Salah PIN
PIN yang salah SHALL menampilkan prompt `Wrong PIN · N attempts left` (`1 attempt left` untuk satu sisa), memberi tanda error pada keempat slot (warna dan border error), menggetarkan slot, dan memberi umpan balik haptic. Slot SHALL dikosongkan, dan penanda error SHALL hilang saat pengguna mulai mengetik lagi. Batas percobaan SHALL enam kali berturut-turut.

#### Scenario: Salah satu kali
- **WHEN** pengguna memasukkan PIN yang salah satu kali
- **THEN** prompt menampilkan `Wrong PIN · 5 attempts left`, slot ditandai error lalu dikosongkan

#### Scenario: Percobaan terakhir
- **GIVEN** pengguna sudah salah lima kali
- **WHEN** layar menampilkan sisa percobaan
- **THEN** prompt menampilkan `1 attempt left` dalam bentuk tunggal

#### Scenario: Mengetik setelah salah
- **GIVEN** slot sedang ditandai error
- **WHEN** pengguna mengetik digit baru
- **THEN** tanda error hilang

### Requirement: Lockout dengan hitung mundur
Setelah enam kali salah, layar SHALL terkunci selama 30 detik: slot digantikan bar dither berwarna error yang menyusut sesuai sisa waktu, prompt menampilkan `Too many attempts · Wait Ns` dengan N yang berkurang tiap detik, dan keypad SHALL nonaktif serta tampil redup. Setelah 30 detik, layar SHALL kembali ke keadaan awal dengan hitungan salah direset ke nol.

#### Scenario: Masuk lockout
- **WHEN** pengguna salah memasukkan PIN untuk keenam kali
- **THEN** bar dither penuh dan `Wait 30s` tampil, dan penekanan digit tidak menambah slot

#### Scenario: Hitung mundur
- **GIVEN** layar sedang terkunci
- **WHEN** satu detik berlalu
- **THEN** prompt menampilkan `Wait 29s` dan bar dither menyusut

#### Scenario: Lockout berakhir
- **GIVEN** layar sedang terkunci
- **WHEN** 30 detik berlalu
- **THEN** keypad aktif kembali, prompt kembali `Enter 4-digit PIN`, dan penghitung salah nol

### Requirement: Tautan bantuan mengikuti jumlah salah
Pada keadaan awal tanpa PIN salah, layar SHALL NOT menampilkan tautan bantuan. Setelah minimal satu kali salah, layar SHALL menampilkan tautan `Forgot PIN?` di bawah slot dan SHALL tetap menampilkannya selama layar yang sama terbuka, termasuk setelah lockout berakhir. Saat terkunci, tautan SHALL tampil sebagai ajakan beraksen `Reset PIN`. Keduanya SHALL membuka layar reset PIN.

#### Scenario: Belum pernah salah
- **WHEN** layar buka kunci dibuka
- **THEN** tidak ada tautan `Forgot PIN?` maupun `Reset PIN`

#### Scenario: Setelah satu kali salah
- **WHEN** pengguna salah memasukkan PIN satu kali
- **THEN** tautan `Forgot PIN?` tampil dan membuka layar reset PIN bila diketuk

#### Scenario: Setelah lockout berakhir
- **GIVEN** pengguna pernah salah dan lockout sudah berakhir
- **WHEN** layar kembali ke keadaan awal
- **THEN** tautan `Forgot PIN?` masih tampil

#### Scenario: Saat terkunci
- **GIVEN** layar sedang terkunci
- **WHEN** pengguna mengetuk `Reset PIN`
- **THEN** layar reset PIN terbuka

### Requirement: Alur buat PIN
Layar buat PIN SHALL memakai slot dan keypad yang sama. Setelah empat digit pertama, layar SHALL meminta PIN yang sama diketik ulang (`Re-enter PIN to confirm`). Konfirmasi yang cocok SHALL menyimpan PIN dan menyelesaikan alur; konfirmasi yang tidak cocok SHALL menampilkan pesan tidak cocok, menandai error, dan mengulang dari awal tanpa menyimpan apa pun.

#### Scenario: Langkah konfirmasi
- **WHEN** pengguna mengetik empat digit pertama
- **THEN** slot dikosongkan dan prompt meminta PIN diketik ulang

#### Scenario: Konfirmasi cocok
- **WHEN** pengguna mengetik ulang PIN yang sama
- **THEN** PIN tersimpan dan alur buat PIN selesai

#### Scenario: Konfirmasi tidak cocok
- **WHEN** pengguna mengetik ulang PIN yang berbeda
- **THEN** pesan tidak cocok tampil, PIN tidak tersimpan, dan layar kembali ke langkah pertama

### Requirement: Peringatan sebelum reset PIN
Layar reset PIN SHALL menampilkan peringatan bahwa data lokal akan dihapus permanen beserta daftar akibatnya: semua transaksi, akun, budget, dan periode lokal terhapus; PIN dihapus untuk dibuat baru; backup Google Sheets diputus sementara file di Drive tetap aman. Layar SHALL menyediakan tombol batal yang mempertahankan data.

#### Scenario: Daftar akibat tampil
- **WHEN** layar reset PIN dibuka
- **THEN** peringatan dan tiga poin akibat tampil bersama tombol batal

#### Scenario: Batal
- **WHEN** pengguna menekan tombol batal
- **THEN** layar kembali tanpa menghapus data apa pun

### Requirement: Reset PIN berpagar kata DELETE
Tombol hapus-dan-reset SHALL nonaktif sampai pengguna mengetik persis `DELETE` pada kolom konfirmasi. Reset yang gagal SHALL menampilkan pesan galat dan membiarkan pengguna mencoba lagi.

#### Scenario: Tombol terkunci
- **WHEN** kolom konfirmasi kosong atau berisi selain `DELETE`
- **THEN** tombol hapus-dan-reset nonaktif

#### Scenario: Tombol aktif
- **WHEN** pengguna mengetik `DELETE`
- **THEN** tombol aktif dan menjalankan reset bila ditekan

#### Scenario: Reset gagal
- **GIVEN** `DELETE` sudah diketik
- **WHEN** proses reset gagal
- **THEN** pesan galat tampil dan pengguna dapat mencoba lagi

### Requirement: Layar PIN dapat diakses
Setiap tombol digit SHALL terbaca sebagai tombol berlabel angkanya. Slot PIN SHALL terbaca sebagai satu elemen yang menyebutkan jumlah digit terisi dari empat tanpa menyebut nilainya. Prompt dan pesan error SHALL terbaca oleh layanan aksesibilitas saat berubah.

#### Scenario: Pembaca layar pada slot
- **GIVEN** pengguna telah mengetik dua digit
- **WHEN** layanan aksesibilitas membaca slot PIN
- **THEN** terbaca "2 of 4 digits entered" tanpa menyebut digitnya
