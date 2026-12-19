## ADDED Requirements

### Requirement: Numpad gelap
Aplikasi SHALL menyediakan numpad gelap sebagai komponen bersama: baris utilitas `000`, `k`, `jt` di kiri dan tombol `Done` emas di kanan, di atas keypad 3×4 berisi `1` sampai `9`, `00`, `0`, dan hapus mundur. Setiap tombol SHALL berarea sentuh minimal 44 poin tinggi dan berlabel aksesibilitas. `000` menambahkan tiga nol, `k` mengalikan nominal dengan 1.000, `jt` mengalikan dengan 1.000.000, dan hapus mundur membuang satu digit.

#### Scenario: Mengetik digit
- **WHEN** pengguna menekan `7` lalu `5`
- **THEN** nominal terikat berisi 75

#### Scenario: Utilitas
- **GIVEN** nominal 75
- **WHEN** pengguna menekan `000`
- **THEN** nominal menjadi 75.000

#### Scenario: Pengali
- **GIVEN** nominal 5
- **WHEN** pengguna menekan `jt`
- **THEN** nominal menjadi 5.000.000

#### Scenario: Hapus mundur
- **GIVEN** nominal 75.000
- **WHEN** pengguna menekan hapus mundur
- **THEN** nominal menjadi 7.500

#### Scenario: Batas digit
- **GIVEN** nominal sudah mencapai batas digit
- **WHEN** pengguna menekan digit lagi
- **THEN** nominal tidak berubah

#### Scenario: Done
- **WHEN** pengguna menekan `Done`
- **THEN** callback selesai dipanggil
