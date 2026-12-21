## ADDED Requirements

### Requirement: Daftar Accounts
Layar Accounts SHALL menampilkan petunjuk `Drag ≡ to reorder · tap to edit · swipe to archive`, kartu `ACTIVE · N` berisi satu baris per rekening aktif (kotak warna 8x8, nama, saldo saat ini berwarna redup, dan handle `≡`), lalu kartu `ARCHIVED · N` redup bila ada rekening terarsip. Baris terarsip SHALL berisi kotak warna, nama, subteks `Archived · has transactions`, dan tombol teks emas `Restore`. Bila belum ada rekening aktif, layar SHALL menampilkan `No accounts yet`.

#### Scenario: Rekening aktif dan terarsip
- **GIVEN** ada 5 rekening aktif dan 1 terarsip
- **WHEN** layar Accounts dibuka
- **THEN** tampil kartu `ACTIVE · 5` dengan nama dan saldo tiap rekening, dan kartu `ARCHIVED · 1` dengan `Restore`

#### Scenario: Tanpa rekening terarsip
- **GIVEN** tidak ada rekening terarsip
- **WHEN** layar Accounts dibuka
- **THEN** kartu `ARCHIVED` tidak tampil

#### Scenario: Saldo gagal dimuat
- **GIVEN** pembacaan saldo gagal
- **WHEN** layar Accounts dibuka
- **THEN** daftar tetap tampil dan saldo tiap baris menampilkan `--`

### Requirement: Mengelola rekening dari daftar
Mengetuk baris rekening aktif SHALL membuka sheet ubah rekening. Menyeret handle SHALL mengubah urutan dan urutannya tersimpan. Menggeser baris aktif ke kiri SHALL menampilkan konfirmasi: rekening yang sudah punya transaksi diarsipkan, selain itu dihapus; bila dibatalkan, data tidak berubah.

#### Scenario: Mengubah urutan
- **WHEN** pengguna menyeret `Cash` ke atas `BCA`
- **THEN** `Cash` tampil pertama dan urutan itu bertahan setelah layar dibuka ulang

#### Scenario: Geser rekening bertransaksi
- **GIVEN** rekening `BCA` punya transaksi
- **WHEN** pengguna menggeser barisnya ke kiri dan mengonfirmasi
- **THEN** `BCA` pindah ke kartu `ARCHIVED` dan pesan `Account archived` muncul

#### Scenario: Geser rekening kosong dibatalkan
- **WHEN** pengguna menggeser baris rekening lalu membatalkan dialog
- **THEN** rekening tetap di daftar aktif

#### Scenario: Restore
- **WHEN** pengguna menekan `Restore` pada `OVO` dan mengonfirmasi
- **THEN** `OVO` kembali ke kartu `ACTIVE` dan pesan `Account restored` muncul

### Requirement: Memulihkan rekening terarsip
`Restore` pada baris terarsip SHALL meminta konfirmasi lalu mengembalikan rekening ke daftar aktif. Pesan hasil (`Account created`, `Account updated`, `Account archived`, `Account deleted`, `Account restored`) SHALL muncul seperti sebelumnya.

#### Scenario: Restore dibatalkan
- **WHEN** pengguna menekan `Restore` lalu membatalkan dialog
- **THEN** rekening tetap di kartu `ARCHIVED`

### Requirement: Sheet New dan Edit account
Tombol tambah di layar Accounts SHALL membuka sheet `New account`, dan mengetuk baris SHALL membuka sheet `Edit account`, keduanya memakai varian sheet `docked`. Isinya SHALL berupa `NAME` (fokus awal pada akun baru, placeholder `e.g. SeaBank, OVO...`), `OPENING BALANCE` (boleh negatif), `COLOR`, dan kartu `Savings account`. Aturan simpan SHALL tetap seperti sebelumnya.

#### Scenario: Isi sheet
- **WHEN** sheet `New account` dibuka
- **THEN** tampil `NAME`, `OPENING BALANCE`, `COLOR`, dan kartu `Savings account`

#### Scenario: Akun baru
- **WHEN** pengguna menekan FAB, mengisi nama `SeaBank`, lalu menekan `Save account`
- **THEN** rekening tersimpan, sheet menutup, dan pesan `Account created` muncul

#### Scenario: Warna otomatis
- **GIVEN** warna belum dipilih manual
- **WHEN** pengguna mengetik nama yang dikenali sebagai merek
- **THEN** warna terpilih berganti ke warna merek itu

#### Scenario: Nama kosong
- **WHEN** pengguna menekan `Save account` dengan nama kosong
- **THEN** sheet tetap terbuka dan menampilkan galat `Enter a name`

### Requirement: Warna dan tabungan di sheet account
Pada akun baru, `COLOR` SHALL menampilkan petunjuk `auto-matched from name` dan warna SHALL mengikuti merek yang dikenali dari nama selama belum dipilih manual. Kartu `Savings account` SHALL berisi subteks `Excluded from daily allowance` dan toggle.

#### Scenario: Petunjuk warna
- **WHEN** sheet `New account` dibuka
- **THEN** petunjuk `auto-matched from name` tampil di samping label `COLOR`

#### Scenario: Kartu tabungan
- **WHEN** sheet account dirender
- **THEN** kartu `Savings account` menampilkan subteks `Excluded from daily allowance` dan toggle

### Requirement: Tombol aksi sheet account
Tombol utama sheet account SHALL berlabel `Save account` (baru) atau `Save changes` (ubah). Mode ubah SHALL menampilkan tombol hapus merah di header yang menjalankan alur konfirmasi arsip atau hapus yang sama dengan geser.

#### Scenario: Label tombol
- **WHEN** sheet `Edit account` dibuka
- **THEN** tombol utama berlabel `Save changes`

#### Scenario: Hapus dari sheet ubah
- **GIVEN** sheet `Edit account` untuk rekening yang punya transaksi
- **WHEN** pengguna menekan tombol hapus di header dan mengonfirmasi
- **THEN** rekening diarsipkan, sheet menutup, dan pesan `Account archived` muncul

## MODIFIED Requirements

### Requirement: Sub-view data berada di dalam Settings
Mengetuk baris pada kartu `DATA` SHALL membuka layar sendiri untuk Salary Periods, Categories, atau Accounts, berjudul sesuai barisnya dan bertombol kembali. Isi tiap layar SHALL menyediakan kemampuan yang sama seperti sebelumnya: melihat daftar, menambah, mengubah, dan menghapus atau mengarsipkan (rekening: juga mengurutkan dan memulihkan). Sub-view SHALL tampil di luar shell utama sehingga bar perintah dan grid tidak tampil. Tombol kembali SHALL mengembalikan pengguna ke hub.

#### Scenario: Membuka sub-view
- **WHEN** pengguna mengetuk baris Categories
- **THEN** layar Categories terbuka dengan judul `Categories` dan tombol kembali, dan bar perintah tidak tampil

#### Scenario: Menambah dari sub-view
- **GIVEN** layar Salary Periods terbuka
- **WHEN** pengguna menambah periode baru lewat tombol tambah di layar itu
- **THEN** periode tersimpan dan tampil di daftar

#### Scenario: Kembali ke hub
- **GIVEN** sub-view terbuka
- **WHEN** pengguna menekan tombol kembali
- **THEN** hub Settings tampil dengan bar perintah, dan sublabel mencerminkan perubahan yang baru dibuat
