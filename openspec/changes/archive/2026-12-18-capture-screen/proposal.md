## Why

Inti baris dari 4A (parser, penentu sesi, simpan atomik) belum punya antarmuka. Fase 4B membangun layar `new entries` bergaya terminal sebagai pengganti form tambah transaksi: satu baris teks = satu transaksi, beberapa tanggal dalam satu sesi, dengan preview struk langsung, chip rekening dan kategori yang bisa diketuk, dan simpan sebagian. Bagian bantuan ketik (popover saran, saran kategori di extra-keys, paste banyak baris) dipisah ke change `capture-assist` agar layar dasar bisa diuji lebih dulu.

## What Changes

- Layar penuh baru `new entries` di luar shell (tanpa bar perintah), terdiri dari header (`×`, judul, rentang tanggal dan jumlah baris), panel `LIVE RECEIPT PREVIEW` dengan net sesi, editor `~$ INPUT` satu field per baris, dan extra-keys dua baris di atas keyboard sistem yang gelap.
- Editor: Enter membuat baris baru, Backspace di baris kosong menghapus baris, judul tanggal tampil kuning dengan garis dan keterangan tanggal di kanan, status eksplisit di kanan tiap baris (`ok`, `transfer`, `pick cat`, `no amount`, `needs target`, `invalid date`, `same account`, `needs account`), dan hitungan `OK`/`FIX`.
- Isi baris sepenuhnya teks yang dapat disunting: rekening dan kategori hanya sorotan warna pada kata yang dikenali (tanpa chip, tanpa kata yang hilang atau pindah); tombol pilihan di sebelah kiri `SAVE` menulis teks ke baris seperti `k`, `jt`, dan `adm` (ketuk saran, `▾` atau tekan tahan untuk daftar, kategori difilter menurut jenis baris); status `pick cat` dapat diketuk.
- Extra-keys: tombol utilitas `+`, `-`, `+date`, `>`, `adm`, `k`, `jt`, `TAB` dan tombol `SAVE (N)` emas.
- Simpan: baris siap tersimpan, sisanya tetap di editor dengan banner `✓ N saved · M left to fix`; bila semua tersimpan, layar menutup dengan snackbar. Tutup dengan baris belum tersimpan memunculkan dialog `Close without saving?`.
- Titik masuk: prompt `$ add transaction...` membuka layar ini (tanggal awal mengikuti tab aktif seperti sekarang) menggantikan sheet tambah lama. Sheet lama tetap dipakai untuk edit sampai 4C.

## Capabilities

### New Capabilities
- `capture-screen`: layar `new entries` (struktur, editor teks bersorotan, tombol saran, extra-keys, simpan sebagian, tutup).

### Modified Capabilities (4A)
- `line-entry-parser`: nominal tanpa kali otomatis, transfer, dan pengenalan kategori dari teks.
- `line-entry-resolution`: kategori yang diketik.

### Modified Capabilities
- `command-bar`: prompt membuka layar `new entries` alih-alih form tambah transaksi.

## Impact

- Kode baru: `features/transactions/presentation/screens/capture_screen.dart` dan `widgets/capture/*`, `controllers/capture_controller.dart`, `states/capture_state.dart`; fungsi murni komposisi teks baris dan pengubah kata rekening menjadi chip; popover ber-anchor yang dapat dipakai ulang oleh `capture-assist`.
- Berubah: `app_router.dart` (rute `/capture`, `_onAdd`), `line_entry_parser.dart` (mengenali kategori dan mengekspos sorotan), `line_entry_resolver.dart` (mode eksplisit memakai kategori dari teks).
- Tidak ada perubahan skema, backup, atau layanan simpan dari 4A. `TransactionFormSheet` tetap untuk edit.
