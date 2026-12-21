## ADDED Requirements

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

## MODIFIED Requirements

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
