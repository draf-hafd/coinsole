# salary-period-management Specification

## Purpose

Mengatur cara pengguna melihat periode gaji yang sedang aktif, menelusuri periode lain per tahun, serta menambah, mengubah, dan menghapus periode dari sub-view Salary Periods di Settings.

## Requirements

### Requirement: Penentuan periode aktif
Periode aktif SHALL adalah periode yang rentang tanggalnya (tanggal mulai dan akhir inklusif) memuat tanggal hari ini. Bila lebih dari satu periode memuat hari ini, periode dengan tanggal mulai paling akhir SHALL dipilih. Bila tidak ada, tidak ada periode aktif. Aturan ini SHALL sama untuk layar Salary Periods dan ringkasan `Salary Periods` di hub Settings.

#### Scenario: Hari ini di dalam satu periode
- **GIVEN** periode `December 2026` berlaku 25 Nov 2026 sampai 24 Dec 2026 dan hari ini 17 Dec 2026
- **WHEN** periode aktif ditentukan
- **THEN** hasilnya `December 2026`

#### Scenario: Hari ini tepat di tanggal akhir
- **GIVEN** periode berlaku 25 Nov 2026 sampai 24 Dec 2026 dan hari ini 24 Dec 2026
- **WHEN** periode aktif ditentukan
- **THEN** periode itu aktif

#### Scenario: Periode tumpang tindih
- **GIVEN** periode A berlaku 1 Dec sampai 31 Dec 2026, periode B berlaku 10 Dec 2026 sampai 9 Jan 2027, dan hari ini 15 Dec 2026
- **WHEN** periode aktif ditentukan
- **THEN** hasilnya periode B

#### Scenario: Tidak ada periode yang memuat hari ini
- **GIVEN** semua periode berakhir sebelum hari ini
- **WHEN** periode aktif ditentukan
- **THEN** tidak ada periode aktif dan hub menampilkan `No active period · n total`

### Requirement: Sorotan periode aktif
Bila ada periode aktif, layar Salary Periods SHALL menampilkan seksi `ACTIVE PERIOD` di atas daftar, berisi satu kartu berbingkai emas dengan nama periode berwarna emas, badge `ACTIVE`, penanda `›`, rentang tanggal dengan jumlah hari (contoh `25 Nov – 24 Dec · 30 days`, jumlah hari inklusif), dan nominal gaji di kanan (contoh `Rp 12.500.000`, atau `—` bila tidak diisi). Periode aktif SHALL NOT tampil lagi di grup tahun. Bila tidak ada periode aktif, seksi ini SHALL NOT ditampilkan.

#### Scenario: Kartu periode aktif
- **GIVEN** periode aktif `December 2026` berlaku 25 Nov sampai 24 Dec 2026 dengan gaji 12.500.000
- **WHEN** layar Salary Periods dibuka
- **THEN** kartu `ACTIVE PERIOD` menampilkan `December 2026`, badge `ACTIVE`, `25 Nov – 24 Dec · 30 days`, dan `Rp 12.500.000`

#### Scenario: Tanpa periode aktif
- **GIVEN** tidak ada periode yang memuat hari ini
- **WHEN** layar Salary Periods dibuka
- **THEN** seksi `ACTIVE PERIOD` tidak tampil dan semua periode tampil di grup tahun

### Requirement: Pengelompokan periode per tahun
Periode selain periode aktif SHALL dikelompokkan berdasarkan tahun tanggal akhirnya, dengan tahun terbaru lebih dulu. Di dalam grup, periode SHALL diurutkan dari tanggal mulai terbaru.

#### Scenario: Urutan grup dan isi
- **GIVEN** ada periode di 2025 dan 2026
- **WHEN** layar Salary Periods dibuka
- **THEN** grup 2026 tampil di atas grup 2025 dan `November 2026` tampil di atas `October 2026`

### Requirement: Tampilan grup tahun
Grup terbuka SHALL menampilkan header `<tahun> · n past` (atau `<tahun> · n periods` bila ada periode yang belum berakhir) dengan chevron atas, diikuti kartu berisi baris dua lapis: nama, rentang tanggal di bawahnya, serta nominal gaji (atau `—`) dan `›` di kanan. Grup terlipat SHALL tampil sebagai satu kartu `<tahun>` dengan `n periods` dan chevron bawah.

#### Scenario: Grup terbuka
- **GIVEN** tahun 2026 berisi 11 periode yang sudah berakhir selain periode aktif
- **WHEN** grup 2026 terbuka
- **THEN** header menampilkan `2026 · 11 past` dan kartu berisi 11 baris, misalnya `November 2026` / `25 Oct – 24 Nov` / `Rp 12.500.000`

#### Scenario: Periode tanpa gaji
- **GIVEN** periode `July 2026` tidak memiliki nominal gaji
- **WHEN** grupnya terbuka
- **THEN** barisnya menampilkan `—` di posisi nominal

#### Scenario: Grup terlipat
- **GIVEN** tahun 2025 berisi 12 periode
- **WHEN** grup 2025 terlipat
- **THEN** tampil satu kartu `2025` dengan `12 periods` dan chevron bawah, tanpa baris periode

### Requirement: Buka dan lipat grup tahun
Saat layar dibuka, grup tahun berjalan SHALL terbuka dan grup lain SHALL terlipat. Bila tidak ada grup untuk tahun berjalan, grup tahun terbaru SHALL terbuka. Mengetuk header grup terbuka atau kartu grup terlipat SHALL membalik keadaannya. Keadaan buka-lipat SHALL bertahan selama layar terbuka, termasuk setelah daftar dimuat ulang karena tambah, ubah, atau hapus.

#### Scenario: Keadaan awal
- **GIVEN** hari ini tahun 2026 dan ada periode di 2026 dan 2025
- **WHEN** layar dibuka
- **THEN** grup 2026 terbuka dan grup 2025 terlipat

#### Scenario: Tidak ada periode tahun berjalan
- **GIVEN** hari ini tahun 2027 dan periode hanya ada di 2026 dan 2025
- **WHEN** layar dibuka
- **THEN** grup 2026 terbuka dan grup 2025 terlipat

#### Scenario: Membuka grup terlipat
- **WHEN** pengguna mengetuk kartu `2025`
- **THEN** grup 2025 terbuka dan menampilkan periodenya

#### Scenario: Keadaan bertahan setelah ubah data
- **GIVEN** pengguna membuka grup 2025
- **WHEN** pengguna mengubah salah satu periode lalu menyimpan
- **THEN** grup 2025 tetap terbuka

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
