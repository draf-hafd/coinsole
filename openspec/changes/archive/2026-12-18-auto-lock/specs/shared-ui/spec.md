## MODIFIED Requirements

### Requirement: Tombol utama sheet docked
Sheet `docked` yang berisi form SHALL menampilkan satu tombol utama emas selebar penuh setinggi 44 piksel dengan label huruf biasa di bagian bawah, tanpa tombol batal terpisah; menutup sheet dilakukan lewat `[x]`. Sheet `docked` yang berisi pilihan yang langsung berlaku saat dipilih SHALL NOT menampilkan tombol utama.

#### Scenario: Tombol utama
- **WHEN** sheet `docked` berisi form dirender
- **THEN** tombol utama emas setinggi 44 selebar isi tampil dengan label huruf biasa dan tidak ada tombol `Cancel`

#### Scenario: Sheet pilihan
- **WHEN** sheet `docked` berisi daftar pilihan dirender
- **THEN** tidak ada tombol utama dan memilih satu baris langsung menutup sheet
