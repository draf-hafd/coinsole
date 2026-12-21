## Why

Layar History masih bergaya lama: judul kapital `TRANSACTIONS`, kolom pencarian dan baris chip rentang yang selalu tampil, kartu hari bersarang dengan garis, geser hapus dengan latar merah penuh. Handoff (`04_history_flow.png`, `history.spec.md`) meminta header terbuka dengan pemilih rentang, baris navigasi rentang berikut net, kartu hari bergaya struk, mode pencarian terminal dengan filter jenis, geser hapus yang menyingkap slot aksi, dan konfirmasi hapus dengan mini struk. Heatmap dan Day Mode dibuat di change berikutnya (`history-heatmap`).

## What Changes

- Header `History` dengan ikon cari dan pemilih rentang terbuka `Period ▾` yang membuka dropdown kecil (Day, Week, Month, Year, All, Period); bawaan menjadi periode gaji berjalan (bulan berjalan bila tidak ada periode).
- Baris navigasi `‹ 25 Nov – 24 Dec ›` dengan net rentang di kanan (dihitung dari seluruh transaksi rentang, bukan hanya halaman yang termuat).
- Kartu hari bergaya struk: judul hari (`YESTERDAY · 6 DEC`, hari terbaru berwarna emas), total harian di kanan, garis putus-putus, baris dua lapis dengan titik warna kategori dan nominal bertanda tanpa `Rp`; total harian mencakup seluruh transaksi hari itu walau terbagi halaman.
- Mode pencarian: ketuk ikon cari membuka bar `$ ▮ ...` berbingkai emas dengan tombol hapus, chip jenis `All`/`Expense`/`Income`/`Transfer`, ringkasan `N matches in Period` dengan total, dan hasil lintas tanggal dengan tanggal singkat di judul baris.
- Geser hapus menyingkap slot aksi merah `Delete` di dalam kartu; melepas geseran membuka konfirmasi `Delete transaction?` dengan mini struk transaksi.
- Tidak berubah: sheet edit saat baris diketuk, perilaku transaksi `adjustment`, baris biaya admin yang membuka transfer induknya, dan pagination.

## Capabilities

### New Capabilities
- `history-screen`: layar History (header, rentang, navigasi, kartu hari, pencarian, geser hapus, konfirmasi hapus).

### Modified Capabilities
<!-- tidak ada -->

## Impact

- Kode: `transaction_screen.dart` (dipecah menjadi widget di `widgets/history/`), `transaction_range_filter.dart` (diganti), `transaction_state.dart` (bawaan rentang, filter jenis pencarian), `transaction_controller.dart` (filter jenis), DAO/service transaksi (total rentang dan total harian).
- Test: layar History, kartu hari, pencarian, dropdown rentang, geser hapus, total rentang/harian.
- Tidak ada perubahan skema.
