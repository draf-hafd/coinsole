# settings-hub Specification

## Purpose
Mengatur layar Settings sebagai hub ringkas: tiga kartu (Data, Backup, Security) yang menampilkan ringkasan kondisi dan menautkan ke layar pengelolaan data, tanpa daftar panjang yang perlu digulir.

## Requirements

### Requirement: Hub Settings berisi tiga kartu
Layar Settings SHALL menampilkan header berjudul `Settings` dengan teks `offline` di sisi kanan, diikuti tiga kartu berlabel `DATA`, `BACKUP`, dan `SECURITY` dalam satu layar. Layar SHALL NOT menampilkan tombol tambah (`Add ...`) untuk periode, kategori, atau rekening; penambahan dilakukan di sub-view masing-masing.

#### Scenario: Tampilan awal
- **WHEN** pengguna membuka tab Settings
- **THEN** header `Settings` dan kartu `DATA`, `BACKUP`, dan `SECURITY` terlihat, dan tidak ada tombol `Add ...` di hub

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
Sublabel `Categories` SHALL berbentuk `N expense · N income` dengan jumlah kategori tiap jenis.

#### Scenario: Ringkasan kategori
- **GIVEN** ada 9 kategori expense dan 3 kategori income
- **WHEN** hub dibuka
- **THEN** baris Categories menampilkan `9 expense · 3 income`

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
Mengetuk baris pada kartu `DATA` SHALL membuka layar sendiri untuk Salary Periods, Categories, atau Accounts, berjudul sesuai barisnya dan bertombol kembali. Isi tiap layar SHALL menyediakan kemampuan yang sama seperti sebelumnya: melihat daftar, menambah, mengubah, dan menghapus atau mengarsipkan (rekening: juga mengurutkan dan memulihkan). Sub-view SHALL tetap menampilkan bar perintah dengan tab Settings aktif. Tombol kembali SHALL mengembalikan pengguna ke hub.

#### Scenario: Membuka sub-view
- **WHEN** pengguna mengetuk baris Categories
- **THEN** layar Categories terbuka dengan judul `Categories` dan tombol kembali, dan bar perintah tetap terlihat

#### Scenario: Menambah dari sub-view
- **GIVEN** layar Salary Periods terbuka
- **WHEN** pengguna menambah periode baru lewat tombol tambah di layar itu
- **THEN** periode tersimpan dan tampil di daftar

#### Scenario: Kembali ke hub
- **GIVEN** sub-view terbuka
- **WHEN** pengguna menekan tombol kembali
- **THEN** hub Settings tampil dan sublabel mencerminkan perubahan yang baru dibuat

### Requirement: Kartu Backup ringkas
Kartu `BACKUP` SHALL menampilkan satu baris `Connect Google Sheets` bila belum terhubung. Bila terhubung, kartu SHALL menampilkan email akun, status sinkron (`Backing up…`, `Changes not backed up yet`, atau `Synced` dengan waktu backup terakhir, `Never` bila belum pernah), toggle Auto-backup, tombol `Backup Now` dan `Restore` sejajar, dan aksi memutus koneksi. Keputusan restore setelah menghubungkan, konfirmasi restore, dan perilaku backup SHALL tetap sama seperti sebelumnya.

#### Scenario: Belum terhubung
- **GIVEN** Google Sheets belum terhubung
- **WHEN** hub dibuka
- **THEN** kartu Backup hanya berisi satu baris `Connect Google Sheets`

#### Scenario: Terhubung dan tersinkron
- **GIVEN** Google Sheets terhubung dan backup terakhir berhasil
- **WHEN** hub dibuka
- **THEN** kartu menampilkan email, status `Synced` dengan waktunya, toggle Auto-backup, serta `Backup Now` dan `Restore`

#### Scenario: Perubahan belum terbackup
- **GIVEN** Google Sheets terhubung dan ada perubahan yang belum dibackup
- **WHEN** hub dibuka
- **THEN** status menampilkan `Changes not backed up yet`

#### Scenario: Backup Now
- **GIVEN** Google Sheets terhubung
- **WHEN** pengguna menekan `Backup Now`
- **THEN** backup berjalan seperti sebelumnya dan hasilnya diumumkan

### Requirement: Kartu Security
Kartu `SECURITY` SHALL berisi baris `Lock App`, `Auto-lock`, dan `Reset PIN`. `Lock App` SHALL tampil hanya bila PIN sudah diatur, dan mengetuknya SHALL mengunci aplikasi sehingga layar PIN muncul. `Auto-lock` SHALL tampil redup dengan nilai `Off`, SHALL NOT bereaksi terhadap ketukan, dan SHALL terbaca oleh layanan aksesibilitas sebagai tidak tersedia. `Reset PIN` SHALL meminta konfirmasi sebelum menghapus PIN yang ada.

#### Scenario: PIN sudah diatur
- **GIVEN** PIN sudah diatur
- **WHEN** hub dibuka lalu pengguna mengetuk `Lock App`
- **THEN** aplikasi terkunci dan layar PIN tampil

#### Scenario: PIN belum diatur
- **GIVEN** PIN belum diatur
- **WHEN** hub dibuka
- **THEN** baris `Lock App` tidak tampil

#### Scenario: Auto-lock belum tersedia
- **WHEN** pengguna mengetuk baris `Auto-lock`
- **THEN** tidak terjadi apa pun dan nilainya tetap `Off`

#### Scenario: Reset PIN dibatalkan
- **WHEN** pengguna mengetuk `Reset PIN` lalu membatalkan dialog konfirmasi
- **THEN** PIN tidak berubah

### Requirement: Kegagalan data tidak merusak hub
Bila pembacaan data suatu kartu gagal, hub SHALL tetap tampil dan sublabel yang terdampak SHALL menampilkan `--`, tanpa menyembunyikan kartu atau baris lain. Sub-view yang dibuka SHALL menampilkan keadaan galat dengan tombol coba lagi seperti sebelumnya.

#### Scenario: Satu sumber data gagal
- **GIVEN** pembacaan kategori gagal tetapi periode dan rekening berhasil
- **WHEN** hub dibuka
- **THEN** sublabel Categories menampilkan `--` dan baris Salary Periods dan Accounts tetap menampilkan ringkasannya
