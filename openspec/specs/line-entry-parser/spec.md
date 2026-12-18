# line-entry-parser Specification

## Purpose
Membaca satu baris teks entri menjadi struktur bertipe (baris kosong, judul tanggal, entri pengeluaran/pemasukan, atau transfer) beserta nominal, rekening, biaya admin, dan masalah per baris, tanpa bergantung pada UI atau database.

## Requirements

### Requirement: Jenis baris
Pembaca baris SHALL mengklasifikasikan setiap baris sebagai kosong, judul tanggal, transfer, atau entri (pengeluaran atau pemasukan). Baris yang hanya berisi tanggal atau angka tunggal SHALL dibaca sebagai judul tanggal, bukan harga.

#### Scenario: Baris kosong
- **WHEN** baris berisi spasi atau kosong
- **THEN** baris dikenali sebagai kosong dan tidak dihitung

#### Scenario: Angka tunggal
- **WHEN** baris hanya berisi `18`
- **THEN** baris dibaca sebagai judul tanggal tanggal 18, bukan harga

#### Scenario: Entri biasa
- **WHEN** baris berisi `kopi 18 gopay`
- **THEN** baris dikenali sebagai entri pengeluaran

### Requirement: Format tanggal
Judul tanggal SHALL menerima `D`, `D/M`, `D/M/YY`, dan `D/M/YYYY`. Bagian yang hilang diisi dari hari ini (bulan dan tahun), dan `YY` dibaca sebagai 20YY. Tanggal yang tidak ada di kalender SHALL ditandai masalah `tanggal tidak valid`.

#### Scenario: Hanya tanggal
- **GIVEN** hari ini 18 Desember 2026
- **WHEN** baris berisi `11`
- **THEN** tanggal terbaca 11 Desember 2026

#### Scenario: Tanggal dan bulan
- **WHEN** baris berisi `11/06`
- **THEN** tanggal terbaca 11 Juni tahun ini

#### Scenario: Dengan tahun
- **WHEN** baris berisi `11/01/27` atau `11/01/2027`
- **THEN** keduanya terbaca 11 Januari 2027

#### Scenario: Tidak valid
- **WHEN** baris berisi `31/06` atau `45`
- **THEN** baris ditandai `tanggal tidak valid`

### Requirement: Penanda jenis
Baris entri SHALL berjenis pemasukan bila diawali `+`, pengeluaran bila diawali `-`, dan pengeluaran bila tanpa penanda. Spasi setelah penanda SHALL diabaikan, dan penanda tidak menjadi bagian deskripsi.

#### Scenario: Pemasukan
- **WHEN** baris berisi `+ gaji 5jt bca`
- **THEN** jenis pemasukan dengan deskripsi `gaji`

#### Scenario: Pengeluaran eksplisit
- **WHEN** baris berisi `- kopi 18 gopay`
- **THEN** jenis pengeluaran dengan deskripsi `kopi`

#### Scenario: Penanda menempel
- **WHEN** baris berisi `+gaji 5jt`
- **THEN** jenis pemasukan dengan deskripsi `gaji`

### Requirement: Nominal
Nominal SHALL dibaca dari angka paling kanan di baris entri. Akhiran `k` mengalikan 1.000 dan `jt` mengalikan 1.000.000 (desimal boleh dengan koma atau titik). Tanpa akhiran, angka dengan titik pemisah ribuan (`18.500`, `1.500.000`) dibaca apa adanya, dan angka di bawah 1.000 dikalikan 1.000. Nominal nol atau tanpa angka SHALL ditandai `tanpa harga`.

#### Scenario: Tanpa akhiran
- **WHEN** nominal `18`, `150`, atau `2,5`
- **THEN** hasilnya Rp 18.000, Rp 150.000, dan Rp 2.500

#### Scenario: Dengan akhiran
- **WHEN** nominal `18k`, `5jt`, `1,5jt`, atau `1.5jt`
- **THEN** hasilnya Rp 18.000, Rp 5.000.000, Rp 1.500.000, dan Rp 1.500.000

#### Scenario: Pemisah ribuan
- **WHEN** nominal `18.500` atau `1.500.000`
- **THEN** hasilnya Rp 18.500 dan Rp 1.500.000

#### Scenario: Angka seribu ke atas
- **WHEN** nominal `1500`
- **THEN** hasilnya Rp 1.500 tanpa dikalikan

#### Scenario: Banyak angka
- **WHEN** baris berisi `kopi 2 gelas 18 gopay`
- **THEN** nominal adalah 18.000 dan deskripsi `kopi 2 gelas`

#### Scenario: Tanpa harga
- **WHEN** baris berisi `ramen dana` atau `ramen 0`
- **THEN** baris ditandai `tanpa harga`

### Requirement: Mengenali rekening
Sebuah kata atau urutan kata SHALL dikenali sebagai rekening bila sama dengan nama rekening aktif tanpa memperhatikan huruf besar/kecil, atau sama dengan salah satu kata nama rekening yang unik di antara rekening aktif (`jago` untuk `Bank Jago`). Pada entri, rekening adalah kecocokan paling kanan yang bukan kata pertama baris; kata yang dikenali dibuang dari deskripsi.

#### Scenario: Rekening di akhir
- **GIVEN** rekening aktif GoPay
- **WHEN** baris berisi `kopi 18 gopay`
- **THEN** rekening GoPay dan deskripsi `kopi`

#### Scenario: Kata unik nama rekening
- **GIVEN** rekening aktif Bank Jago dan tidak ada rekening lain yang memuat kata `jago`
- **WHEN** baris berisi `groceries 215 jago`
- **THEN** rekening Bank Jago

#### Scenario: Kata ambigu
- **GIVEN** rekening Bank Jago dan Bank BCA
- **WHEN** baris berisi `makan 20 bank`
- **THEN** `bank` tidak dikenali sebagai rekening dan tetap menjadi deskripsi

#### Scenario: Tanpa rekening
- **WHEN** baris berisi `kopi 18`
- **THEN** rekening tidak ditentukan oleh pembaca (diisi tahap berikutnya)

### Requirement: Transfer
Baris tanpa penanda yang diawali nama rekening SHALL dibaca transfer: rekening itu adalah asal, `>` memisahkan asal dari tujuan, angka berikutnya nominal, dan `adm` diikuti nominal adalah biaya admin (aturan nominal yang sama). Transfer tanpa `>` dan tujuan SHALL ditandai `perlu tujuan`, dan transfer dengan asal sama dengan tujuan SHALL ditandai `rekening sama`. Penanda `-` di awal memaksa baris dibaca pengeluaran biasa.

#### Scenario: Transfer lengkap
- **WHEN** baris berisi `bca > gopay 100`
- **THEN** transfer BCA ke GoPay Rp 100.000 tanpa biaya admin

#### Scenario: Dengan biaya admin
- **WHEN** baris berisi `bca > gopay 100 adm 2,5`
- **THEN** transfer Rp 100.000 dengan biaya admin Rp 2.500

#### Scenario: Tanda lebih besar menempel
- **WHEN** baris berisi `bca>gopay 100`
- **THEN** hasilnya sama dengan `bca > gopay 100`

#### Scenario: Tanpa tujuan
- **WHEN** baris berisi `bca 100`
- **THEN** baris ditandai `perlu tujuan`

#### Scenario: Rekening sama
- **WHEN** baris berisi `bca > bca 100`
- **THEN** baris ditandai `rekening sama`

#### Scenario: Dipaksa pengeluaran
- **WHEN** baris berisi `- cash 50 gopay`
- **THEN** pengeluaran dengan deskripsi `cash`, rekening GoPay, dan nominal Rp 50.000

#### Scenario: Biaya admin di luar transfer
- **WHEN** baris entri biasa memuat kata `adm`
- **THEN** `adm` diperlakukan sebagai bagian deskripsi
