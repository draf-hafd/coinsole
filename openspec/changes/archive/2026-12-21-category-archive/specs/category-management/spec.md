# Spec Delta

## MODIFIED Requirements

### Requirement: Hapus kategori dengan geser
Menggeser baris kategori ke kiri SHALL menampilkan dialog konfirmasi. Bila kategori belum dipakai transaksi, dialog SHALL berupa hapus; setelah dikonfirmasi kategori SHALL dihapus dan pesan `Category deleted` SHALL muncul. Bila dibatalkan, baris SHALL kembali ke tempatnya tanpa perubahan data. Layar SHALL menampilkan teks bantuan `Tap to edit · swipe left to archive or delete`.

#### Scenario: Konfirmasi hapus
- **GIVEN** `Coffee` belum dipakai transaksi
- **WHEN** pengguna menggeser baris `Coffee` ke kiri lalu menekan `Delete`
- **THEN** `Coffee` hilang dari daftar, jumlah pada label dan filter berkurang satu, dan pesan `Category deleted` muncul

#### Scenario: Batal hapus
- **WHEN** pengguna menggeser baris `Coffee` ke kiri lalu membatalkan dialog
- **THEN** `Coffee` tetap tampil di daftar

#### Scenario: Hapus gagal
- **GIVEN** penghapusan di penyimpanan gagal
- **WHEN** pengguna mengonfirmasi hapus
- **THEN** pesan galat `Failed to delete` muncul dan kategori tetap tampil setelah daftar dimuat ulang

## ADDED Requirements

### Requirement: Kategori terpakai diarsipkan
Menghapus kategori yang dipakai minimal satu transaksi, lewat geser atau tombol hapus di sheet ubah, SHALL mengarsipkannya. Dialog SHALL berjudul `Archive category?` dengan tombol `Archive` dan menjelaskan bahwa riwayat tetap tersimpan. Setelahnya pesan `Category archived` SHALL muncul.

#### Scenario: Mengarsipkan
- **GIVEN** `Coffee` dipakai oleh transaksi
- **WHEN** pengguna menggeser `Coffee` lalu menekan `Archive`
- **THEN** `Coffee` pindah ke bagian arsip dan pesan `Category archived` muncul

#### Scenario: Batal mengarsipkan
- **GIVEN** `Coffee` dipakai oleh transaksi
- **WHEN** pengguna membatalkan dialog
- **THEN** `Coffee` tetap aktif

### Requirement: Bagian arsip dan pemulihan
Layar Categories SHALL menampilkan bagian `ARCHIVED · n` di bawah kategori aktif bila ada kategori arsip sesuai filter. Tiap baris SHALL punya tombol `Restore` yang, setelah dikonfirmasi, mengaktifkan kategori kembali dan menampilkan `Category restored`. Kartu jenis dan angka filter SHALL hanya menghitung kategori aktif.

#### Scenario: Memulihkan
- **GIVEN** `Coffee` diarsipkan
- **WHEN** pengguna menekan `Restore` lalu mengonfirmasi
- **THEN** `Coffee` kembali ke kartu jenisnya dan pesan `Category restored` muncul

#### Scenario: Tanpa arsip
- **WHEN** tidak ada kategori arsip
- **THEN** bagian `ARCHIVED` tidak tampil

#### Scenario: Angka filter
- **GIVEN** 9 kategori expense dengan 1 di antaranya diarsipkan
- **WHEN** layar dibuka
- **THEN** filter menampilkan `Expense (8)`

### Requirement: Nama kategori arsip tidak dapat dipakai ulang
Menyimpan kategori baru, atau mengganti nama kategori, menjadi nama kategori arsip SHALL ditolak tanpa memperhatikan huruf besar/kecil dan spasi tepi, apa pun jenisnya, dengan pesan yang meminta pengguna memulihkan kategori arsip tersebut.

#### Scenario: Membuat nama yang diarsipkan
- **GIVEN** `Coffee` diarsipkan
- **WHEN** pengguna membuat kategori `coffee`
- **THEN** penyimpanan ditolak dengan pesan untuk memulihkan `Coffee` dan sheet tetap terbuka

### Requirement: Riwayat kategori arsip tetap utuh
Transaksi berkategori arsip SHALL tetap menampilkan nama dan warna kategorinya dan tetap dihitung di Home, History, dan Chart.

#### Scenario: Melihat riwayat
- **GIVEN** `Coffee` diarsipkan dan punya transaksi bulan ini
- **WHEN** pengguna membuka History dan Chart
- **THEN** transaksi itu tetap bernama dan berwarna `Coffee`

### Requirement: Data lama dan backup mengikuti status arsip
Pembaruan aplikasi dan restore SHALL mengosongkan kategori pada transaksi yang menunjuk kategori yang tidak ada. Backup SHALL menyimpan status arsip kategori, dan backup tanpa status itu SHALL dapat di-restore dengan semua kategori aktif.

#### Scenario: Transaksi dengan kategori hilang
- **GIVEN** sebuah transaksi menunjuk kategori yang sudah dihapus
- **WHEN** aplikasi diperbarui
- **THEN** transaksi itu tanpa kategori dan nominalnya tidak berubah

#### Scenario: Restore backup lama
- **GIVEN** backup dibuat sebelum ada arsip kategori
- **WHEN** pengguna me-restore
- **THEN** semua kategori aktif

#### Scenario: Arsip ikut ter-restore
- **GIVEN** backup berisi kategori arsip
- **WHEN** pengguna me-restore
- **THEN** kategori itu tetap diarsipkan
