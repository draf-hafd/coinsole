# Spec Delta

## MODIFIED Requirements

### Requirement: Layar new entries
Layar `new entries` SHALL berupa layar penuh di luar shell (tanpa bar perintah dan tanpa grid bento) berisi, dari atas ke bawah: header, panel preview struk, editor input, dan extra-keys di atas keyboard sistem bertema gelap. Fokus SHALL langsung berada di baris pertama saat layar terbuka. Teks memakai font monospace aplikasi.

#### Scenario: Dibuka dari prompt
- **GIVEN** mode entri `Terminal`
- **WHEN** pengguna mengetuk prompt `add transaction...`
- **THEN** layar `new entries` terbuka dengan satu baris kosong berfokus dan keyboard muncul
- **AND** bar perintah tidak tampil

#### Scenario: Tanggal awal
- **GIVEN** pengguna membuka layar dari tab History yang memilih rentang bulan lampau
- **WHEN** layar terbuka
- **THEN** baris tanpa judul tanggal memakai tanggal awal yang sama seperti perilaku tombol tambah sebelumnya
