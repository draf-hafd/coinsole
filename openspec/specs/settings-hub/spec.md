# settings-hub Specification

## Purpose
Mengatur layar Settings sebagai hub ringkas: empat kartu (Data, Entry, Backup, Security) yang menampilkan ringkasan kondisi dan menautkan ke layar pengelolaan data, tanpa daftar panjang yang perlu digulir.

## Requirements

### Requirement: Hub Settings berisi empat kartu
Layar Settings SHALL menampilkan header berjudul `Settings` dengan teks `offline` di sisi kanan, diikuti empat kartu berlabel `DATA`, `ENTRY`, `BACKUP`, dan `SECURITY` dengan urutan itu. Layar SHALL NOT menampilkan tombol tambah (`Add ...`) untuk periode, kategori, atau rekening; penambahan dilakukan di sub-view masing-masing.

#### Scenario: Tampilan awal
- **WHEN** pengguna membuka tab Settings
- **THEN** header `Settings` dan kartu `DATA`, `ENTRY`, `BACKUP`, dan `SECURITY` terlihat, dan tidak ada tombol tambah periode, kategori, atau rekening di hub

#### Scenario: Bar perintah tetap ada
- **WHEN** hub Settings tampil
- **THEN** bar perintah tetap tampil di bawah dengan tab Settings ditandai aktif

### Requirement: Kartu Data menautkan ke sub-view
Kartu `DATA` SHALL berisi tiga baris tautan: `Salary Periods`, `Categories`, dan `Accounts`. Setiap baris SHALL menampilkan ringkasan sebagai sublabel yang diperbarui saat datanya berubah, dan bila sumber datanya gagal dimuat atau masih dimuat, sublabel SHALL menampilkan `--`.

#### Scenario: Data gagal dimuat
- **GIVEN** pembacaan data rekening gagal
- **WHEN** hub dibuka
- **THEN** hub tetap tampil dan sublabel Accounts menampilkan `--`

### Requirement: Ringkasan Salary Periods
Sublabel `Salary Periods` SHALL menyebut nama periode yang mencakup hari ini dan jumlah total periode: `<nama> active · N total`, `No active period · N total` bila tidak ada periode yang mencakup hari ini, dan `No periods yet` bila belum ada periode.

#### Scenario: Ringkasan periode
- **GIVEN** ada 12 periode dan periode `Dec 2026` mencakup hari ini
- **WHEN** hub dibuka
- **THEN** baris Salary Periods menampilkan `Dec 2026 active · 12 total`

#### Scenario: Tanpa periode aktif
- **GIVEN** ada 3 periode dan tidak satu pun mencakup hari ini
- **WHEN** hub dibuka
- **THEN** baris Salary Periods menampilkan `No active period · 3 total`

#### Scenario: Belum ada periode
- **GIVEN** belum ada periode
- **WHEN** hub dibuka
- **THEN** baris Salary Periods menampilkan `No periods yet`

### Requirement: Ringkasan Categories
Sublabel `Categories` SHALL berbentuk `N expense · N income` dengan jumlah kategori aktif tiap jenis.

#### Scenario: Ringkasan kategori
- **GIVEN** ada 9 kategori expense dan 3 kategori income
- **WHEN** hub dibuka
- **THEN** baris Categories menampilkan `9 expense · 3 income`

#### Scenario: Arsip tidak dihitung
- **GIVEN** 9 kategori expense dengan 1 diarsipkan dan 3 income
- **WHEN** hub dibuka
- **THEN** baris Categories menampilkan `8 expense · 3 income`

### Requirement: Ringkasan Accounts
Sublabel `Accounts` SHALL berbentuk `N active · N archived`, dengan bagian arsip dihilangkan bila nol, dan SHALL disertai deretan kotak warna rekening aktif.

#### Scenario: Rekening dengan arsip
- **GIVEN** ada 5 rekening aktif dan 1 rekening diarsipkan
- **WHEN** hub dibuka
- **THEN** baris Accounts menampilkan `5 active · 1 archived` dan kotak warna untuk rekening aktif

#### Scenario: Rekening tanpa arsip
- **GIVEN** ada 2 rekening aktif dan tidak ada yang diarsipkan
- **WHEN** hub dibuka
- **THEN** baris Accounts menampilkan `2 active` tanpa bagian arsip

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

### Requirement: Kartu Backup ringkas
Kartu `BACKUP` SHALL menampilkan satu baris `Connect Google Sheets` bila belum terhubung. Bila terhubung, baris pertama SHALL berisi ikon awan hijau, judul `Google Sheets` dengan email akun di bawahnya, dan status sinkron berwarna hijau rata kanan (`Backing up…`, `Changes not backed up yet`, atau `Synced · <waktu relatif>` seperti `2m`, `3h`, `5d`, dan `Never` bila belum pernah), diikuti garis pemisah, baris `Auto-backup` dengan toggle, tombol `Backup Now` dan `Restore` sejajar tanpa ikon, dan tombol `Disconnect` selebar penuh di bagian paling bawah kartu. Keputusan restore setelah menghubungkan, konfirmasi restore, dan perilaku backup SHALL tetap sama seperti sebelumnya.

#### Scenario: Belum terhubung
- **GIVEN** Google Sheets belum terhubung
- **WHEN** hub dibuka
- **THEN** kartu Backup hanya berisi satu baris `Connect Google Sheets`

#### Scenario: Terhubung dan tersinkron
- **GIVEN** Google Sheets terhubung dan backup terakhir berhasil dua menit lalu
- **WHEN** hub dibuka
- **THEN** kartu menampilkan judul `Google Sheets`, email di bawahnya, status `Synced · 2m` di kanan, toggle Auto-backup, serta `Backup Now` dan `Restore`

#### Scenario: Perubahan belum terbackup
- **GIVEN** Google Sheets terhubung dan ada perubahan yang belum dibackup
- **WHEN** hub dibuka
- **THEN** status menampilkan `Changes not backed up yet`

#### Scenario: Backup Now
- **GIVEN** Google Sheets terhubung
- **WHEN** pengguna menekan `Backup Now`
- **THEN** backup berjalan seperti sebelumnya dan hasilnya diumumkan

#### Scenario: Disconnect selebar penuh
- **GIVEN** Google Sheets terhubung
- **WHEN** kartu Backup dirender
- **THEN** tombol `Disconnect` tampil di bagian paling bawah kartu dan selebar kartu, di bawah `Backup Now` dan `Restore`

#### Scenario: Waktu relatif
- **GIVEN** backup terakhir berhasil tiga jam lalu
- **WHEN** kartu Backup dirender
- **THEN** status menampilkan `Synced · 3h`

### Requirement: Kartu Security
Kartu `SECURITY` SHALL berisi baris `Lock App`, `Auto-lock`, dan `Reset PIN`. `Lock App` dan `Auto-lock` SHALL tampil hanya bila PIN sudah diatur. Mengetuk `Lock App` SHALL mengunci aplikasi sehingga layar PIN muncul. `Reset PIN` SHALL meminta konfirmasi sebelum menghapus PIN yang ada.

#### Scenario: PIN sudah diatur
- **GIVEN** PIN sudah diatur
- **WHEN** hub dibuka lalu pengguna mengetuk `Lock App`
- **THEN** aplikasi terkunci dan layar PIN tampil

#### Scenario: PIN belum diatur
- **GIVEN** PIN belum diatur
- **WHEN** hub dibuka
- **THEN** baris `Lock App` dan `Auto-lock` tidak tampil

#### Scenario: Auto-lock belum tersedia
- **GIVEN** PIN belum diatur
- **WHEN** hub dibuka
- **THEN** tidak ada baris `Auto-lock` yang dapat diketuk

#### Scenario: Auto-lock kini tersedia
- **GIVEN** PIN sudah diatur
- **WHEN** pengguna mengetuk baris `Auto-lock`
- **THEN** sheet pilihan terbuka dan nilai baris tidak lagi redup

#### Scenario: Reset PIN dibatalkan
- **WHEN** pengguna mengetuk `Reset PIN` lalu membatalkan dialog konfirmasi
- **THEN** PIN tidak berubah

### Requirement: Kegagalan data tidak merusak hub
Bila pembacaan data suatu kartu gagal, hub SHALL tetap tampil dan sublabel yang terdampak SHALL menampilkan `--`, tanpa menyembunyikan kartu atau baris lain. Sub-view yang dibuka SHALL menampilkan keadaan galat dengan tombol coba lagi seperti sebelumnya.

#### Scenario: Satu sumber data gagal
- **GIVEN** pembacaan kategori gagal tetapi periode dan rekening berhasil
- **WHEN** hub dibuka
- **THEN** sublabel Categories menampilkan `--` dan baris Salary Periods dan Accounts tetap menampilkan ringkasannya

### Requirement: Gaya kartu hub Settings
Kartu `DATA`, `ENTRY`, `BACKUP`, dan `SECURITY` SHALL tampil sebagai permukaan kartu tanpa border, dengan label bagian berhuruf kapital redup di atas kartu. Garis pemisah antar baris SHALL berupa garis tipis yang inset (tidak menyentuh tepi kartu). Ikon baris SHALL berwarna sekunder, kecuali `Lock App` berwarna emas dan `Reset PIN` berwarna merah beserta judulnya.

#### Scenario: Kartu tanpa border
- **WHEN** hub Settings dirender
- **THEN** kartu tidak memiliki border dan baris dipisah garis tipis yang tidak menyentuh tepi kartu

#### Scenario: Warna baris Security
- **GIVEN** PIN sudah diatur
- **WHEN** kartu Security dirender
- **THEN** ikon `Lock App` berwarna emas, dan ikon serta judul `Reset PIN` berwarna merah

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

### Requirement: Baris Auto-lock
Baris `Auto-lock` SHALL tampil di kartu Security hanya bila PIN sudah diatur, menampilkan pilihan yang berlaku (`Immediately`, `After 1 min`, `After 5 min`, atau `Off`) berwarna emas diikuti chevron. Mengetuk baris SHALL membuka sheet `docked` berjudul `Auto-lock` berisi empat pilihan dengan pilihan yang berlaku ditandai. Memilih salah satu SHALL menyimpannya, menutup sheet, dan memperbarui nilai di baris.

#### Scenario: Nilai awal
- **GIVEN** PIN diatur dan pilihan belum pernah diubah
- **WHEN** hub dibuka
- **THEN** baris `Auto-lock` menampilkan `After 1 min` berwarna emas

#### Scenario: Mengganti pilihan
- **WHEN** pengguna mengetuk `Auto-lock` lalu memilih `After 5 min`
- **THEN** sheet menutup dan baris menampilkan `After 5 min`

#### Scenario: Pilihan berlaku ditandai
- **GIVEN** pilihan `Off`
- **WHEN** sheet `Auto-lock` dibuka
- **THEN** `Off` ditandai sebagai pilihan yang berlaku

#### Scenario: Tanpa PIN
- **GIVEN** PIN belum diatur
- **WHEN** hub dibuka
- **THEN** baris `Auto-lock` tidak tampil

### Requirement: Kartu Entry
Kartu `ENTRY` SHALL bergaya sama dengan kartu lain dan berisi satu baris `Add transaction` yang menampilkan mode aktif. Mengetuk baris SHALL membuka sheet pilihan `Terminal` dan `Form`; memilih SHALL langsung menyimpan dan menutup sheet.

#### Scenario: Mengganti mode
- **GIVEN** baris menampilkan `Terminal`
- **WHEN** pengguna mengetuknya lalu memilih `Form`
- **THEN** sheet menutup dan baris menampilkan `Form`
