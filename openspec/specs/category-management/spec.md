# category-management Specification

## Purpose

Mengatur cara pengguna melihat, memfilter, menambah, mengubah, dan menghapus kategori pengeluaran dan pemasukan dari sub-view Categories di Settings, termasuk perlindungan kategori sistem.

## Requirements

### Requirement: Kategori dikelompokkan per jenis
Layar Categories SHALL menampilkan kategori dalam kartu terpisah per jenis dengan label `EXPENSE · n` dan `INCOME · n`, dengan n adalah jumlah kategori jenis itu. Kartu jenis `both` berlabel `BOTH · n` SHALL tampil hanya bila ada kategori berjenis `both`. Tiap baris SHALL menampilkan kotak warna kategori, nama kategori, dan penanda `›`. Kartu tanpa isi SHALL NOT ditampilkan.

#### Scenario: Kategori bawaan
- **GIVEN** ada 10 kategori expense dan 2 kategori income
- **WHEN** layar Categories dibuka
- **THEN** tampil kartu `EXPENSE · 10` berisi 10 baris dan kartu `INCOME · 2` berisi 2 baris, tanpa kartu `BOTH`

#### Scenario: Ada kategori both
- **GIVEN** ada 1 kategori berjenis `both`
- **WHEN** layar Categories dibuka dengan filter All
- **THEN** tampil kartu `BOTH · 1` setelah kartu INCOME

#### Scenario: Belum ada kategori
- **GIVEN** tidak ada kategori
- **WHEN** layar Categories dibuka
- **THEN** tampil petunjuk kosong `No categories yet`

### Requirement: Filter jenis kategori
Layar Categories SHALL menampilkan filter tersegmentasi `All (n)`, `Expense (n)`, `Income (n)`, dengan n adalah jumlah kategori yang ditampilkan tab itu (All menghitung semua kategori, termasuk `both`). Filter awal SHALL `All`. Memilih `Expense` atau `Income` SHALL hanya menampilkan kartu jenis tersebut. Pilihan filter SHALL NOT disimpan setelah layar ditutup.

#### Scenario: Filter Expense
- **GIVEN** ada 9 kategori expense dan 3 kategori income
- **WHEN** pengguna memilih `Expense (9)`
- **THEN** hanya kartu `EXPENSE · 9` yang tampil dan tab Expense ditandai aktif

#### Scenario: Filter kembali ke awal
- **GIVEN** pengguna memilih `Income` lalu menutup layar
- **WHEN** layar Categories dibuka lagi
- **THEN** filter yang aktif adalah `All`

### Requirement: Tambah dan ubah kategori
Tombol tambah mengambang SHALL membuka form kategori baru. Mengetuk baris kategori SHALL membuka form ubah untuk kategori itu. Setelah tersimpan, daftar SHALL menampilkan data terbaru dan pesan `Category created` atau `Category updated` SHALL muncul.

#### Scenario: Menambah kategori
- **WHEN** pengguna menekan tombol tambah, mengisi form, lalu menyimpan
- **THEN** kategori baru tampil di kartu jenisnya dan pesan `Category created` muncul

#### Scenario: Mengubah kategori
- **WHEN** pengguna mengetuk baris `Coffee`, mengganti warnanya, lalu menyimpan
- **THEN** baris `Coffee` menampilkan warna baru dan pesan `Category updated` muncul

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

### Requirement: Kategori sistem dilindungi
Kategori sistem (`Admin Fee` berjenis expense) SHALL ditandai dengan tag `system` pada barisnya. Barisnya SHALL NOT dapat digeser untuk dihapus. Form ubahnya SHALL mengunci nama dan jenis, tetapi warna SHALL tetap dapat diubah.

#### Scenario: Tag system
- **WHEN** layar Categories dibuka
- **THEN** baris `Admin Fee` menampilkan tag `system` dan baris lain tidak

#### Scenario: Tidak bisa dihapus
- **WHEN** pengguna menggeser baris `Admin Fee` ke kiri
- **THEN** tidak ada dialog hapus dan kategori tetap ada

#### Scenario: Form ubah terkunci sebagian
- **WHEN** pengguna mengetuk baris `Admin Fee`
- **THEN** form terbuka dengan nama dan jenis tidak dapat diubah, sedangkan pilihan warna tetap dapat diubah dan disimpan

### Requirement: Galat memuat kategori
Bila daftar kategori gagal dimuat, layar SHALL menampilkan keadaan galat dengan tombol coba lagi, dan tombol tambah mengambang SHALL tetap tersedia.

#### Scenario: Gagal lalu coba lagi
- **GIVEN** pemuatan kategori gagal
- **WHEN** pengguna menekan tombol coba lagi dan pemuatan berikutnya berhasil
- **THEN** daftar kategori tampil

### Requirement: Sheet New dan Edit category
Form kategori SHALL tampil sebagai sheet `docked` berjudul `New category` atau `Edit category`. Isinya SHALL berupa `NAME` (fokus awal pada kategori baru, placeholder `e.g. Snacks, Gym...`), `TYPE` berupa tiga pilihan `Expense | Income | Both` dengan pilihan aktif ditandai warna jenisnya, dan `COLOR`. Aturan kunci kategori sistem dan aturan simpan SHALL tetap seperti sebelumnya.

#### Scenario: Kategori baru
- **WHEN** pengguna menekan tombol tambah, mengisi nama, memilih `Income`, lalu menekan `Save category`
- **THEN** kategori tersimpan sebagai income, sheet menutup, dan pesan `Category created` muncul

### Requirement: Tombol aksi sheet kategori
Tombol utama sheet kategori SHALL berlabel `Save category` (baru) atau `Save changes` (ubah). Mode ubah SHALL menampilkan tombol hapus merah di header yang menjalankan konfirmasi hapus yang sama dengan geser, kecuali untuk kategori sistem yang tidak memilikinya.

#### Scenario: Hapus dari sheet ubah
- **WHEN** pengguna membuka `Edit category` untuk `Coffee`, menekan tombol hapus, dan mengonfirmasi
- **THEN** `Coffee` terhapus, sheet menutup, dan pesan `Category deleted` muncul

#### Scenario: Kategori sistem
- **WHEN** pengguna membuka `Edit category` untuk `Admin Fee`
- **THEN** nama dan jenis terkunci, warna dapat diubah, dan header tidak memiliki tombol hapus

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
