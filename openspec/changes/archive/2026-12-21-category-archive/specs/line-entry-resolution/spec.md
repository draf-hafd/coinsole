# Spec Delta

## MODIFIED Requirements

### Requirement: Saran kategori dari riwayat
Entri SHALL disarankan kategori dari transaksi terbaru (menurut urutan dibuat) yang non-biaya-admin dengan jenis sama dan deskripsi sama tanpa memperhatikan huruf besar/kecil serta spasi ganda. Transaksi berkategori arsip SHALL dilewati. Saran hanya berlaku bila kategori masih ada, tidak bernama Admin Fee, dan jenisnya cocok (pengeluaran: expense atau both; pemasukan: income atau both). Kategori pilihan pengguna SHALL menimpa saran.

#### Scenario: Nama barang dikenal
- **GIVEN** transaksi expense `Kopi` berkategori Coffee sudah ada
- **WHEN** baris `kopi 18` diselesaikan
- **THEN** kategori yang disarankan adalah Coffee dan baris berstatus `ok`

#### Scenario: Pilihan terakhir menang
- **GIVEN** `kopi` pernah disimpan sebagai Coffee lalu terakhir sebagai Meal
- **WHEN** baris `kopi 18` diselesaikan
- **THEN** kategori yang disarankan adalah Meal

#### Scenario: Jenis berbeda
- **GIVEN** `kopi` hanya pernah tercatat sebagai expense
- **WHEN** baris `+ kopi 18` diselesaikan
- **THEN** tidak ada saran dan baris berstatus `perlu kategori`

#### Scenario: Kategori tidak cocok lagi
- **GIVEN** kategori Coffee sekarang bertipe income
- **WHEN** baris pengeluaran `kopi 18` diselesaikan
- **THEN** saran diabaikan dan baris berstatus `perlu kategori`

#### Scenario: Pengguna memilih kategori
- **GIVEN** baris `nasi uduk 25` berstatus `perlu kategori`
- **WHEN** pengguna memilih kategori Meal
- **THEN** baris berstatus `ok` dengan kategori Meal

#### Scenario: Kategori terbaru diarsipkan
- **GIVEN** `kopi` pernah disimpan sebagai Meal lalu terakhir sebagai Coffee, dan Coffee diarsipkan
- **WHEN** baris `kopi 18` diselesaikan
- **THEN** kategori yang disarankan adalah Meal
