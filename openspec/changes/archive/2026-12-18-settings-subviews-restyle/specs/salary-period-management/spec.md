## ADDED Requirements

### Requirement: Sheet New dan Edit salary period
Form periode SHALL tampil sebagai sheet `docked` berjudul `New salary period` atau `Edit salary period`. Isinya SHALL berupa `NAME` (fokus awal pada periode baru, placeholder `e.g. January 2027`), dua kolom sejajar `START DATE` dan `END DATE` masing-masing berikon kalender, dan `SALARY AMOUNT (OPTIONAL)`. Aturan validasi tanggal dan simpan SHALL tetap seperti sebelumnya.

#### Scenario: Isi sheet
- **WHEN** sheet `New salary period` dibuka
- **THEN** tampil `NAME`, `START DATE` dan `END DATE` bersisian, dan `SALARY AMOUNT (OPTIONAL)`

#### Scenario: Periode baru
- **WHEN** pengguna menekan tombol tambah, mengisi form, lalu menekan `Save period`
- **THEN** periode tersimpan, sheet menutup, dan pesan `Period created` muncul

### Requirement: Label jumlah hari
Di sebelah kanan label `SALARY AMOUNT (OPTIONAL)`, sheet periode SHALL menampilkan jumlah hari periode (`31 days`), ditambah ` · active` berwarna emas bila periode mencakup hari ini. Label SHALL berubah saat tanggal diganti.

#### Scenario: Label jumlah hari
- **WHEN** pengguna mengatur `START DATE` 25 Nov 2026 dan `END DATE` 24 Dec 2026
- **THEN** label menampilkan `30 days`, dan `30 days · active` bila hari ini berada di rentang itu

### Requirement: Tombol aksi sheet periode
Tombol utama sheet periode SHALL berlabel `Save period` (baru) atau `Save changes` (ubah). Mode ubah SHALL menampilkan tombol hapus merah di header yang menjalankan konfirmasi hapus yang sama dengan geser.

#### Scenario: Hapus dari sheet ubah
- **WHEN** pengguna membuka `Edit salary period`, menekan tombol hapus, dan mengonfirmasi
- **THEN** periode terhapus, sheet menutup, dan pesan `Salary period deleted` muncul

## MODIFIED Requirements

### Requirement: Tambah, ubah, dan hapus periode
Tombol tambah mengambang SHALL membuka form periode baru. Mengetuk kartu periode aktif atau baris periode SHALL membuka form ubah untuk periode itu. Menggeser kartu periode aktif atau baris periode ke kiri SHALL menampilkan dialog konfirmasi hapus; bila dikonfirmasi, periode SHALL dihapus dan pesan `Salary period deleted` SHALL muncul, dan bila dibatalkan, data SHALL tidak berubah. Layar SHALL menampilkan teks bantuan `Tap to edit · swipe left to delete`.

#### Scenario: Menambah periode
- **WHEN** pengguna menekan tombol tambah, mengisi form, lalu menyimpan
- **THEN** periode baru tampil di tempat yang sesuai aturan aktif dan grup tahun, dan pesan `Period created` muncul

#### Scenario: Mengubah periode aktif
- **WHEN** pengguna mengetuk kartu periode aktif, mengganti nominal gaji, lalu menyimpan
- **THEN** kartu menampilkan nominal baru dan pesan `Period updated` muncul

#### Scenario: Menghapus periode
- **WHEN** pengguna menggeser baris `July 2026` ke kiri lalu menekan `Delete`
- **THEN** `July 2026` hilang, jumlah pada header grup berkurang satu, dan pesan `Salary period deleted` muncul

#### Scenario: Batal hapus
- **WHEN** pengguna menggeser baris periode lalu membatalkan dialog
- **THEN** periode tetap tampil

### Requirement: Keadaan kosong dan galat periode
Bila belum ada periode, layar SHALL menampilkan petunjuk `No salary periods yet`. Bila pemuatan gagal, layar SHALL menampilkan keadaan galat dengan tombol coba lagi. Tombol tambah mengambang SHALL tetap tersedia di kedua keadaan.

#### Scenario: Belum ada periode
- **GIVEN** tidak ada periode
- **WHEN** layar dibuka
- **THEN** tampil `No salary periods yet` dan tombol tambah

#### Scenario: Gagal memuat
- **GIVEN** pemuatan periode gagal
- **WHEN** layar dibuka
- **THEN** tampil keadaan galat dengan tombol coba lagi
