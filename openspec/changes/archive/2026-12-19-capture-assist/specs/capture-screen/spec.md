## ADDED Requirements

### Requirement: Tempel banyak baris
Menempelkan teks yang berisi karakter baris baru SHALL memecahnya menjadi satu entri per baris: baris tempelan pertama bergabung dengan teks sebelum kursor di baris aktif, baris terakhir bergabung dengan teks setelah kursor, dan baris di antaranya menjadi entri baru di bawah baris aktif. Baris kosong pada tempelan SHALL dibuang, dan fokus SHALL berada di akhir baris terakhir yang disisipkan. Teks satu baris tanpa karakter baris baru SHALL tetap disisipkan seperti biasa.

#### Scenario: Tempel tiga baris di baris kosong
- **GIVEN** satu baris kosong berfokus
- **WHEN** pengguna menempelkan `kopi 18k gopay`, `+ gaji 5jt bca`, dan `bca > jago 500k` yang dipisah baris baru
- **THEN** editor berisi tiga entri terpisah dengan warna dan status masing-masing
- **AND** fokus berada di akhir entri ketiga

#### Scenario: Baris tanggal dalam tempelan
- **WHEN** pengguna menempelkan `11/06`, `kopi 18k gopay`, `12/06`, dan `ramen 67k dana` yang dipisah baris baru
- **THEN** `11/06` dan `12/06` menjadi judul tanggal dan `kopi` bertanggal 11 Juni sedangkan `ramen` bertanggal 12 Juni

#### Scenario: Baris kosong dibuang
- **WHEN** tempelan berisi dua baris teks dipisah dua baris baru berturut-turut
- **THEN** hanya dua entri yang dibuat tanpa baris kosong di antaranya

#### Scenario: Tempel di tengah teks
- **GIVEN** baris `kopi |gopay` dengan kursor di antara `kopi ` dan `gopay`
- **WHEN** pengguna menempelkan `18k` lalu baris baru lalu `ramen 67k`
- **THEN** baris aktif menjadi `kopi 18k` dan entri berikutnya menjadi `ramen 67k gopay`

#### Scenario: Tempel satu baris
- **WHEN** pengguna menempelkan `kopi 18k` tanpa karakter baris baru
- **THEN** teks disisipkan di posisi kursor dan tidak ada entri baru

#### Scenario: Langsung diurai
- **WHEN** pengguna menempelkan beberapa baris
- **THEN** seluruh baris hasil langsung diurai (warna, status, preview, hitungan `OK`/`!FIX`)

#### Scenario: Windows dan Mac
- **WHEN** tempelan memakai pemisah baris `\r\n` atau `\r`
- **THEN** hasilnya sama seperti pemisah `\n`

### Requirement: Petunjuk kontekstual
Satu baris petunjuk redup SHALL tampil tepat di bawah baris yang berfokus sesuai kondisinya: `Tap > to transfer · prefix - for normal expense` bila baris hanya berisi nama rekening, `Tap category to pick · or type its name` bila berstatus `pick cat`, dan `Tap account to pick · or type its name` bila berstatus `needs account`. Baris tanpa masalah, baris kosong, dan baris tanggal SHALL tidak punya petunjuk, dan petunjuk SHALL hilang begitu masalahnya teratasi.

#### Scenario: Rekening saja
- **GIVEN** fokus di baris yang hanya berisi `bca`
- **WHEN** editor ditampilkan
- **THEN** petunjuk `Tap > to transfer · prefix - for normal expense` tampil di bawah baris itu

#### Scenario: Perlu kategori
- **GIVEN** fokus di baris `nasi uduk 25k cash` yang belum berkategori
- **WHEN** editor ditampilkan
- **THEN** petunjuk `Tap category to pick · or type its name` tampil

#### Scenario: Perlu rekening
- **GIVEN** fokus di baris `kopi 18k` tanpa rekening
- **WHEN** editor ditampilkan
- **THEN** petunjuk `Tap account to pick · or type its name` tampil

#### Scenario: Masalah teratasi
- **GIVEN** petunjuk `Tap category to pick · or type its name` sedang tampil
- **WHEN** pengguna memilih kategori
- **THEN** petunjuk hilang

#### Scenario: Pindah fokus
- **WHEN** fokus berpindah ke baris lain
- **THEN** petunjuk mengikuti kondisi baris yang baru berfokus

#### Scenario: Layar sempit
- **GIVEN** lebar layar 320 poin
- **WHEN** petunjuk tampil
- **THEN** teks membungkus atau dipotong tanpa overflow
