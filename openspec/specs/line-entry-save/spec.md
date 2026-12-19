# line-entry-save Specification

## Purpose
Menyimpan semua baris entri yang siap dalam satu operasi atomik, termasuk transfer dengan biaya admin tertaut, lalu memperbarui data turunan dan menandai pencadangan otomatis sekali per sesi.

## Requirements

### Requirement: Simpan baris siap
Menyimpan sesi SHALL menyimpan semua baris siap dalam satu operasi atomik: bila satu baris gagal disimpan, tidak ada baris yang tersimpan. Entri disimpan sebagai transaksi expense atau income dengan tanggal, nominal, deskripsi, rekening, dan kategori dari hasil penentuan; transfer disimpan sebagai transfer dengan biaya admin tertaut bila ada. Baris yang belum siap SHALL tidak disimpan dan SHALL tetap tersedia untuk diperbaiki.

#### Scenario: Semua baris siap
- **GIVEN** tiga baris siap: `kopi 18 gopay`, `+ gaji 5jt bca`, `bca > jago 500`
- **WHEN** sesi disimpan
- **THEN** tiga transaksi baru tercatat dengan tanggal blok masing-masing
- **AND** hasil penyimpanan melaporkan 3 tersimpan dan 0 tersisa

#### Scenario: Sebagian siap
- **GIVEN** tiga baris siap dan dua baris perlu diperbaiki
- **WHEN** sesi disimpan
- **THEN** hanya tiga transaksi tersimpan
- **AND** hasil melaporkan dua baris tersisa beserta statusnya

#### Scenario: Tidak ada baris siap
- **GIVEN** semua baris perlu diperbaiki
- **WHEN** sesi disimpan
- **THEN** tidak ada transaksi tersimpan

#### Scenario: Gagal di tengah
- **GIVEN** penyimpanan baris kedua dari tiga gagal
- **WHEN** sesi disimpan
- **THEN** tidak ada transaksi yang tersimpan dan hasil melaporkan kegagalan

### Requirement: Transfer dengan biaya admin
Transfer yang disimpan SHALL mengikuti aturan transfer yang sudah ada: transaksi transfer dari rekening asal ke tujuan, dan bila biaya admin lebih dari nol, satu transaksi expense kategori Admin Fee tertaut ke transfer itu.

#### Scenario: Dengan biaya admin
- **WHEN** `bca > gopay 100 adm 2,5` disimpan
- **THEN** tercatat satu transfer Rp 100.000 dan satu expense Admin Fee Rp 2.500 tertaut padanya

#### Scenario: Tanpa biaya admin
- **WHEN** `bca > gopay 100` disimpan
- **THEN** tercatat satu transfer dan tidak ada transaksi biaya admin

### Requirement: Setelah menyimpan
Setelah penyimpanan berhasil dengan minimal satu baris tersimpan, data turunan (daftar transaksi, saldo, ringkasan, budget) SHALL diperbarui dan pencadangan otomatis SHALL ditandai perlu dijalankan satu kali untuk seluruh sesi. Kategori dari baris yang tersimpan SHALL otomatis menjadi saran untuk nama barang yang sama pada sesi berikutnya.

#### Scenario: Data diperbarui
- **WHEN** tiga baris tersimpan
- **THEN** Home dan History menampilkan transaksi baru tanpa muat ulang manual

#### Scenario: Ingatan kategori
- **GIVEN** `nasi uduk 25` disimpan dengan kategori Meal
- **WHEN** baris `nasi uduk 30` diselesaikan pada sesi berikutnya
- **THEN** kategori yang disarankan adalah Meal

#### Scenario: Pencadangan
- **WHEN** sesi berhasil menyimpan lima baris
- **THEN** pencadangan otomatis ditandai satu kali
