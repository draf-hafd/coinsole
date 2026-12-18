## MODIFIED Requirements

### Requirement: Sheet form docked
Sheet form SHALL dapat tampil dalam varian `docked`: menempel di tepi bawah selebar layar, sudut atas membulat 14 piksel, border atas 1,5 piksel warna border standar, berlatar kanvas, dengan pegangan kecil di atas. Headernya SHALL berisi tombol tutup `[x]` berbingkai di kiri, judul huruf biasa tepat di tengah, dan aksi opsional di kanan (hapus berwarna merah, atau tautan teks seperti `Manage`). Papan ketik SHALL mendorong isi ke atas. Sheet yang tidak memilih varian ini SHALL tampil seperti sebelumnya.

#### Scenario: Tampilan docked
- **WHEN** sheet form dibuka dengan varian `docked`
- **THEN** sheet menempel di dasar layar selebar layar dengan sudut atas bulat dan header `[x]`, judul, dan aksi opsional

#### Scenario: Menutup
- **WHEN** pengguna menekan `[x]`
- **THEN** sheet menutup tanpa menyimpan

#### Scenario: Sheet lain tidak berubah
- **WHEN** sheet transaksi dibuka
- **THEN** sheet tetap tampil sebagai kartu melayang seperti sebelumnya

#### Scenario: Aksi hapus opsional
- **GIVEN** sheet dibuka tanpa aksi hapus
- **WHEN** sheet dirender
- **THEN** sisi kanan header kosong

#### Scenario: Aksi tautan teks
- **GIVEN** sheet dibuka dengan aksi kanan berupa tautan teks `Manage`
- **WHEN** header dirender
- **THEN** tautan tampil utuh di kanan tanpa dipotong
- **AND** judul tetap berada di tengah header
