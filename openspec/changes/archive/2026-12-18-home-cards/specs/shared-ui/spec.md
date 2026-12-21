## ADDED Requirements

### Requirement: Penanda pada bar dither
Bar progres dither SHALL menerima posisi penanda opsional (0 sampai 1). Bila diberikan, bar menggambar garis tegak berwarna teks utama selebar 2 poin dan setinggi 12 poin yang berpusat vertikal pada bar, di posisi proporsional terhadap lebar bar, dijepit agar tidak keluar dari lebar bar. Tanpa penanda, tampilan bar tidak berubah.

#### Scenario: Dengan penanda
- **GIVEN** bar selebar 200 poin dan penanda di 0,5
- **WHEN** bar digambar
- **THEN** garis penanda 2 x 12 poin berada di sekitar x = 100 dan melewati bar 2 poin di atas dan bawah

#### Scenario: Penanda di tepi
- **GIVEN** penanda di 1,0
- **WHEN** bar digambar
- **THEN** seluruh garis penanda tetap berada di dalam lebar bar

#### Scenario: Tanpa penanda
- **WHEN** bar digambar tanpa penanda
- **THEN** geometri bar sama seperti sebelum penanda ada
