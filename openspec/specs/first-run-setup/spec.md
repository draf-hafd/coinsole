# first-run-setup Specification

## Purpose

Menyiapkan data awal saat aplikasi mulai dari keadaan kosong, sehingga pengguna baru dapat langsung mencatat transaksi.

## Requirements

### Requirement: Data bawaan hanya untuk data kosong
Data bawaan SHALL dibuat saat aplikasi pertama kali dipasang dan setelah reset PIN mengosongkan data. Data bawaan SHALL NOT ditambahkan pada data yang sudah ada, termasuk saat aplikasi diperbarui, walau pengguna sudah menghapus semua periode atau rekening.

#### Scenario: Pembaruan aplikasi
- **GIVEN** pengguna lama tanpa rekening
- **WHEN** aplikasi diperbarui dan dibuka
- **THEN** tidak ada rekening atau periode yang ditambahkan

#### Scenario: Setelah reset PIN
- **WHEN** pengguna menyelesaikan reset PIN
- **THEN** periode, rekening, dan kategori bawaan tampil tanpa menutup aplikasi

### Requirement: Kategori bawaan
Kategori bawaan SHALL berupa expense `Housing & Household`, `Groceries`, `Meals & Snacks`, `Transport`, `Selfcare & Health`, `Shopping & Hobbies`, `Digital & Subscriptions`, `Family & Social`, `Other`, `Admin Fee`, serta income `Salary` dan `Other Income`. Tiap warnanya SHALL tersedia di pemilih warna, kecuali warna `Admin Fee`.

#### Scenario: Pertama install
- **WHEN** aplikasi pertama kali dibuka
- **THEN** ada 10 kategori expense dan 2 kategori income seperti daftar di atas

### Requirement: Rekening bawaan
Rekening bawaan SHALL berupa `Cash` dan `Bank`, bersaldo awal nol, bukan rekening tabungan, dan dapat diubah atau dihapus seperti rekening lain.

#### Scenario: Siap dipakai
- **WHEN** aplikasi pertama kali dibuka
- **THEN** `Cash` dan `Bank` tersedia untuk transaksi dan transfer

### Requirement: Periode bawaan
Periode bawaan SHALL mencakup tanggal 1 sampai hari terakhir bulan berjalan, bernama singkatan bulan dan tahun dalam bahasa Inggris, tanpa nominal gaji.

#### Scenario: Bulan berjalan
- **GIVEN** hari ini 21 Desember 2026
- **WHEN** data bawaan dibuat
- **THEN** ada periode `Dec 2026` dari 1 sampai 31 Desember 2026 tanpa gaji
