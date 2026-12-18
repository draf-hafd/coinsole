## MODIFIED Requirements

### Requirement: Baris SAVINGS di hero card
Baris ringkasan hero SHALL menampilkan segmen `Saved` berisi transfer bersih ke tabungan periode terpilih, ditambah target bila ada, misalnya `600k/1jt`. Nominal SHALL berwarna hijau bila transfer bersih mencapai target. Segmen SHALL tampil hanya bila periode punya target atau transfer bersihnya lebih dari nol, dan SHALL NOT tampil untuk All Periods. Nominal di segmen itu SHALL mengikuti tombol samarkan saldo.

#### Scenario: Sebagian target tercapai
- **GIVEN** target tabungan Rp 1.000.000 dan transfer bersih Rp 600.000
- **WHEN** Home menampilkan periode itu dengan saldo tidak tersamar
- **THEN** segmen Saved menampilkan `600k/1jt` tanpa warna hijau

#### Scenario: Target tercapai
- **GIVEN** target tabungan Rp 1.000.000 dan transfer bersih Rp 1.000.000
- **WHEN** Home menampilkan periode itu
- **THEN** nominal di segmen Saved berwarna hijau

#### Scenario: Tanpa target dan tanpa transfer
- **GIVEN** periode tanpa target tabungan dan tanpa transfer ke rekening tabungan
- **WHEN** Home menampilkan periode itu
- **THEN** segmen Saved tidak tampil

#### Scenario: Tanpa target tapi ada transfer
- **GIVEN** periode tanpa target tabungan dan transfer bersih Rp 400.000
- **WHEN** Home menampilkan periode itu
- **THEN** segmen Saved menampilkan `400k` tanpa target

#### Scenario: Saldo tersamar
- **GIVEN** saldo dalam keadaan tersamar dan periode punya target tabungan
- **WHEN** Home ditampilkan
- **THEN** nominal di segmen Saved tampil tersamar dan angka per hari tetap terlihat

#### Scenario: Semua periode
- **WHEN** filter memilih All Periods
- **THEN** segmen Saved tidak tampil
