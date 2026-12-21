# Spec Delta

## MODIFIED Requirements

### Requirement: Mengubah rekening, kategori, dan tanggal
Mengetuk `Account`, `From`, `To`, atau `Category` SHALL membuka daftar pilihan (kategori hanya yang aktif dan cocok dengan jenis, rekening aktif beserta rekening arsip yang sedang dipakai transaksi itu). Mengetuk `Date` SHALL membuka pemilih tanggal.

#### Scenario: Memilih rekening
- **WHEN** pengguna mengetuk `Account` dan memilih BCA
- **THEN** baris `Account` menampilkan `bca`

#### Scenario: Tujuan tidak boleh sama dengan asal
- **GIVEN** transfer dengan `From` BCA
- **WHEN** pengguna membuka daftar `To`
- **THEN** BCA tidak ada dalam daftar

#### Scenario: Transaksi berkategori arsip
- **GIVEN** transaksi berkategori Coffee yang sudah diarsipkan
- **WHEN** pengguna mengubah nominalnya lalu menyimpan
- **THEN** kategori tetap Coffee, dan daftar `Category` tidak memuat Coffee
