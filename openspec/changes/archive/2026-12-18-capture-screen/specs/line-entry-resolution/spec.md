## ADDED Requirements

### Requirement: Kategori yang diketik
Kategori yang dikenali pada teks baris SHALL dipakai sebagai kategori baris itu dan menimpa saran dari riwayat. Dalam mode eksplisit (rekening bawaan dan saran kategori tidak diterapkan otomatis), kategori hanya berasal dari kata yang dikenali di teks baris.

#### Scenario: Kategori dari teks menimpa saran
- **GIVEN** `kopi` pernah disimpan sebagai Coffee dan baris `kopi 18k gopay meal`
- **WHEN** baris diselesaikan
- **THEN** kategori baris adalah Meal

#### Scenario: Mode eksplisit tanpa kata kategori
- **GIVEN** `kopi` pernah disimpan sebagai Coffee dan baris `kopi 18k gopay` dalam mode eksplisit
- **WHEN** baris diselesaikan
- **THEN** baris berstatus `perlu kategori` dan Coffee hanya tersedia sebagai saran
