# Spec Delta

## ADDED Requirements

### Requirement: Gaya kartu hub Settings
Kartu `DATA`, `BACKUP`, dan `SECURITY` SHALL tampil sebagai permukaan kartu tanpa border, dengan label bagian berhuruf kapital redup di atas kartu. Garis pemisah antar baris SHALL berupa garis tipis yang inset (tidak menyentuh tepi kartu). Ikon baris SHALL berwarna sekunder, kecuali `Lock App` berwarna emas dan `Reset PIN` berwarna merah beserta judulnya.

#### Scenario: Kartu tanpa border
- **WHEN** hub Settings dirender
- **THEN** kartu tidak memiliki border dan baris dipisah garis tipis yang tidak menyentuh tepi kartu

#### Scenario: Warna baris Security
- **GIVEN** PIN sudah diatur
- **WHEN** kartu Security dirender
- **THEN** ikon `Lock App` berwarna emas, dan ikon serta judul `Reset PIN` berwarna merah

## MODIFIED Requirements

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
