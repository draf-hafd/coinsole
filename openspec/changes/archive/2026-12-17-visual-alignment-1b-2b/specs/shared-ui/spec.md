# Spec Delta

## ADDED Requirements

### Requirement: Kartu datar tanpa border
Kartu bersama SHALL tampil sebagai permukaan datar (warna permukaan kartu) tanpa border secara default, bersudut sesuai radius kartu. Kartu SHALL dapat diminta berborder secara eksplisit untuk kasus ketika tepinya harus terbaca di atas permukaan selain kanvas. Pemisah antar-baris di dalam kartu SHALL berupa garis tipis yang inset, bukan border kartu.

#### Scenario: Kartu di atas kanvas
- **WHEN** kartu ditampilkan langsung di atas latar kanvas tanpa opsi border
- **THEN** kartu tidak memiliki border dan hanya dibedakan oleh warna permukaannya

#### Scenario: Kartu berborder eksplisit
- **WHEN** kartu diminta berborder
- **THEN** kartu menampilkan border tipis dengan warna border standar
