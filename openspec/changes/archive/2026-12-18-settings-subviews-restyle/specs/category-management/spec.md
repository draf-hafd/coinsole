## ADDED Requirements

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

## MODIFIED Requirements

### Requirement: Tambah dan ubah kategori
Tombol tambah mengambang SHALL membuka form kategori baru. Mengetuk baris kategori SHALL membuka form ubah untuk kategori itu. Setelah tersimpan, daftar SHALL menampilkan data terbaru dan pesan `Category created` atau `Category updated` SHALL muncul.

#### Scenario: Menambah kategori
- **WHEN** pengguna menekan tombol tambah, mengisi form, lalu menyimpan
- **THEN** kategori baru tampil di kartu jenisnya dan pesan `Category created` muncul

#### Scenario: Mengubah kategori
- **WHEN** pengguna mengetuk baris `Coffee`, mengganti warnanya, lalu menyimpan
- **THEN** baris `Coffee` menampilkan warna baru dan pesan `Category updated` muncul

### Requirement: Galat memuat kategori
Bila daftar kategori gagal dimuat, layar SHALL menampilkan keadaan galat dengan tombol coba lagi, dan tombol tambah mengambang SHALL tetap tersedia.

#### Scenario: Gagal lalu coba lagi
- **GIVEN** pemuatan kategori gagal
- **WHEN** pengguna menekan tombol coba lagi dan pemuatan berikutnya berhasil
- **THEN** daftar kategori tampil
