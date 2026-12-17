# category-management Specification

## Purpose

Mengatur cara pengguna melihat, memfilter, menambah, mengubah, dan menghapus kategori pengeluaran dan pemasukan dari sub-view Categories di Settings, termasuk perlindungan kategori sistem.

## Requirements

### Requirement: Kategori dikelompokkan per jenis
Layar Categories SHALL menampilkan kategori dalam kartu terpisah per jenis dengan label `EXPENSE · n` dan `INCOME · n`, dengan n adalah jumlah kategori jenis itu. Kartu jenis `both` berlabel `BOTH · n` SHALL tampil hanya bila ada kategori berjenis `both`. Tiap baris SHALL menampilkan kotak warna kategori, nama kategori, dan penanda `›`. Kartu tanpa isi SHALL NOT ditampilkan.

#### Scenario: Kategori bawaan
- **GIVEN** ada 9 kategori expense dan 3 kategori income
- **WHEN** layar Categories dibuka
- **THEN** tampil kartu `EXPENSE · 9` berisi 9 baris dan kartu `INCOME · 3` berisi 3 baris, tanpa kartu `BOTH`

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
Menggeser baris kategori ke kiri SHALL menampilkan dialog konfirmasi hapus. Bila dikonfirmasi, kategori SHALL dihapus dan pesan `Category deleted` SHALL muncul. Bila dibatalkan, baris SHALL kembali ke tempatnya tanpa perubahan data. Layar SHALL menampilkan teks bantuan `Tap to edit · swipe left to delete`.

#### Scenario: Konfirmasi hapus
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
