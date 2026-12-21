# Spec Delta

## ADDED Requirements

### Requirement: Tampilan card grid perintah
Card grid perintah SHALL berbentuk panel bersudut siku (radius kartu) dengan bingkai berwarna emas, dan SHALL selebar bar perintah, sejajar tepi kiri dan kanan bar. Setiap sel SHALL bersudut siku dengan border tipis. Sel tab aktif SHALL ditandai dengan titik bulat beraksen emas sebelum nama tab, nama tetap berwarna teks utama, dan border sel berwarna emas tipis; sel lain SHALL tanpa titik. Footer grid SHALL menampilkan `Lock app (PIN)` bila aksi kunci tersedia.

#### Scenario: Bingkai panel
- **WHEN** grid perintah terbuka
- **THEN** panel bersudut siku dengan bingkai emas dan selebar bar perintah

#### Scenario: Penanda sel aktif
- **GIVEN** tab History aktif
- **WHEN** grid terbuka
- **THEN** hanya sel History yang menampilkan titik emas sebelum namanya dan memiliki border emas tipis

#### Scenario: Label aksi kunci
- **GIVEN** PIN sudah diatur
- **WHEN** grid terbuka
- **THEN** footer menampilkan `Lock app (PIN)`
