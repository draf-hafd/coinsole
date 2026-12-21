# Spec Delta

## RENAMED Requirements

- FROM: `### Requirement: Hub Settings berisi tiga kartu`
- TO: `### Requirement: Hub Settings berisi empat kartu`

## MODIFIED Requirements

### Requirement: Hub Settings berisi empat kartu
Layar Settings SHALL menampilkan header berjudul `Settings` dengan teks `offline` di sisi kanan, diikuti empat kartu berlabel `DATA`, `ENTRY`, `BACKUP`, dan `SECURITY` dengan urutan itu. Layar SHALL NOT menampilkan tombol tambah (`Add ...`) untuk periode, kategori, atau rekening; penambahan dilakukan di sub-view masing-masing.

#### Scenario: Tampilan awal
- **WHEN** pengguna membuka tab Settings
- **THEN** header `Settings` dan kartu `DATA`, `ENTRY`, `BACKUP`, dan `SECURITY` terlihat, dan tidak ada tombol tambah periode, kategori, atau rekening di hub

#### Scenario: Bar perintah tetap ada
- **WHEN** hub Settings tampil
- **THEN** bar perintah tetap tampil di bawah dengan tab Settings ditandai aktif

## ADDED Requirements

### Requirement: Kartu Entry
Kartu `ENTRY` SHALL bergaya sama dengan kartu lain dan berisi satu baris `Add transaction` yang menampilkan mode aktif. Mengetuk baris SHALL membuka sheet pilihan `Terminal` dan `Form`; memilih SHALL langsung menyimpan dan menutup sheet.

#### Scenario: Mengganti mode
- **GIVEN** baris menampilkan `Terminal`
- **WHEN** pengguna mengetuknya lalu memilih `Form`
- **THEN** sheet menutup dan baris menampilkan `Form`
