# entry-form Specification

## Purpose
Menyediakan cara mencatat transaksi baru dengan mengetuk pilihan, sebagai alternatif layar berbasis teks, serta menyimpan mode entri yang dipilih pengguna.

## Requirements

### Requirement: Mode entri tersimpan
Pengguna SHALL dapat memilih mode entri `Terminal` atau `Form`. Nilai awal dan nilai tak dikenal SHALL `Terminal`. Pilihan SHALL tetap setelah aplikasi ditutup.

#### Scenario: Nilai awal
- **WHEN** aplikasi belum pernah diatur
- **THEN** mode entri `Terminal`

#### Scenario: Tersimpan
- **WHEN** pengguna memilih `Form`, menutup aplikasi, lalu membukanya lagi
- **THEN** mode entri tetap `Form`

### Requirement: Isi sheet entri
Sheet `New entry` SHALL berupa sheet `docked` berisi pilihan jenis `Expense`, `Income`, `Transfer`, nominal besar, keterangan opsional, pilihan rekening, kategori, dan tanggal. Jenis awal SHALL `Expense`. Tanggal awal SHALL mengikuti tab aktif seperti mode `Terminal`. Numpad SHALL terbuka pada nominal saat sheet dibuka.

#### Scenario: Dibuka
- **WHEN** sheet dibuka dari tab Home
- **THEN** jenis `Expense`, nominal nol dengan numpad terbuka, dan tanggal hari ini

#### Scenario: Menutup numpad
- **WHEN** pengguna menekan `Done`
- **THEN** numpad menutup dan tombol `Save` serta `Save & add more` tampil

### Requirement: Pilihan lewat chip
Rekening dan kategori SHALL dipilih dengan sekali ketuk pada chip. Rekening SHALL hanya yang aktif, terisi awal rekening yang terakhir dipakai. Kategori SHALL hanya yang aktif dan cocok dengan jenis (termasuk `both`), tanpa `Admin Fee`, tanpa pilihan awal. Mengganti jenis SHALL mengosongkan kategori.

#### Scenario: Kategori sesuai jenis
- **GIVEN** jenis `Expense`
- **WHEN** sheet tampil
- **THEN** chip kategori tidak memuat `Salary`, `Admin Fee`, atau kategori arsip

#### Scenario: Ganti jenis
- **GIVEN** kategori `Coffee` terpilih
- **WHEN** pengguna memilih `Income`
- **THEN** tidak ada kategori terpilih

#### Scenario: Tanpa rekening
- **GIVEN** tidak ada rekening aktif
- **WHEN** sheet tampil
- **THEN** bagian rekening tidak tampil dan transaksi tetap dapat disimpan

### Requirement: Transfer
Jenis `Transfer` SHALL tersedia hanya bila ada minimal dua rekening aktif, dan SHALL menampilkan `From`, `To`, serta `Admin fee` opsional sebagai pengganti rekening dan kategori. `To` SHALL NOT memuat rekening yang dipilih di `From`.

#### Scenario: Transfer dengan biaya admin
- **WHEN** pengguna menyimpan transfer BCA ke Jago 500.000 dengan biaya admin 2.500
- **THEN** transfer dan baris biaya admin tersimpan seperti transfer dari layar `new entries`

#### Scenario: Satu rekening
- **GIVEN** hanya ada satu rekening aktif
- **WHEN** sheet tampil
- **THEN** jenis `Transfer` tidak tampil

### Requirement: Validasi simpan
Menyimpan SHALL ditolak bila nominal nol, kategori kosong pada pengeluaran atau pemasukan, rekening kosong padahal ada rekening aktif, atau `From`/`To` belum lengkap pada transfer. Alasannya SHALL tampil di dalam sheet dan isian SHALL tetap.

#### Scenario: Kategori kosong
- **WHEN** pengguna menekan `Save` tanpa memilih kategori
- **THEN** sheet tetap terbuka dengan pesan untuk memilih kategori

#### Scenario: Penyimpanan gagal
- **WHEN** penyimpanan gagal
- **THEN** pesan galat tampil di sheet dan isian tidak berubah

### Requirement: Save menutup sheet
`Save` SHALL menyimpan satu transaksi, menutup sheet, dan menampilkan `Transaction saved`. Daftar dan ringkasan SHALL langsung memuat transaksi baru.

#### Scenario: Simpan
- **WHEN** pengguna mengisi pengeluaran lengkap lalu menekan `Save`
- **THEN** sheet menutup, pesan muncul, dan transaksi tampil di Home dan History

### Requirement: Save and add more
`Save & add more` SHALL menyimpan lalu membiarkan sheet terbuka dengan jenis, rekening, dan tanggal tetap, sementara nominal, keterangan, kategori, dan biaya admin dikosongkan serta numpad terbuka lagi. Sheet SHALL menampilkan jumlah yang sudah tersimpan selama sesi itu.

#### Scenario: Belanja beruntun
- **WHEN** pengguna menyimpan dua pengeluaran dengan `Save & add more`
- **THEN** keduanya tersimpan, sheet menampilkan `2 saved`, dan rekening serta tanggal tidak berubah

### Requirement: Menutup sheet dengan isian
Menutup sheet dengan nominal, keterangan, kategori, atau biaya admin yang belum disimpan SHALL meminta konfirmasi. Sheet SHALL NOT tertutup karena digeser ke bawah.

#### Scenario: Ada isian
- **GIVEN** nominal sudah diisi
- **WHEN** pengguna menekan `[x]`
- **THEN** dialog konfirmasi muncul; membatalkan mempertahankan isian

#### Scenario: Sheet kosong
- **GIVEN** belum ada isian, atau baru saja `Save & add more`
- **WHEN** pengguna menekan `[x]`
- **THEN** sheet langsung menutup

### Requirement: Umpan balik getar
Tombol numpad, pilihan jenis, chip rekening (termasuk `From` dan `To`), chip kategori, dan baris tanggal pada sheet entri SHALL memberi getar ringan sekali per ketukan. Numpad SHALL bergetar juga di sheet edit. `Save` dan `Save & add more` SHALL NOT bergetar ganda.

#### Scenario: Tombol numpad
- **WHEN** pengguna mengetuk tombol numpad apa pun, termasuk `Done` dan hapus
- **THEN** perangkat bergetar ringan sekali

#### Scenario: Tombol simpan
- **WHEN** pengguna mengetuk `Save`
- **THEN** perangkat bergetar ringan sekali, bukan dua kali

### Requirement: Scan dari sheet entri
Header sheet `New entry` SHALL memuat tombol scan (area ketuk minimal 44 poin, label semantik `Scan receipt`) yang menutup sheet, membuka layar `new entries` dengan tanggal awal yang sama, dan langsung membuka pemilih gambar. Bila sheet berisi isian yang belum disimpan, konfirmasi yang sama seperti saat menutup sheet SHALL tampil lebih dulu. Mode entri SHALL NOT berubah.

#### Scenario: Sheet kosong
- **GIVEN** mode entri `Form` dan sheet belum berisi isian
- **WHEN** pengguna mengetuk tombol scan
- **THEN** sheet menutup, `new entries` terbuka, dan pemilih gambar tampil

#### Scenario: Ada isian
- **GIVEN** nominal sudah diisi
- **WHEN** pengguna mengetuk tombol scan lalu membatalkan konfirmasi
- **THEN** sheet tetap terbuka dengan isiannya

#### Scenario: Mode tetap
- **GIVEN** mode entri `Form`
- **WHEN** pengguna selesai memindai dan menyimpan
- **THEN** mengetuk prompt tambah berikutnya tetap membuka sheet `New entry`
