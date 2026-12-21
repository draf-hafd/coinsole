## Why

Layar Chart masih bergaya lama: judul `CHART` kapital, baris chip rentang, tiga kartu ringkasan (Income, Expense, Net) yang sempit, grafik di kartu bergaris, dan rincian pengeluaran hanya per rekening. Handoff (`06_chart_flow.png`, `chart.spec.md`) meminta header terbuka dengan pemilih rentang, hero Net Cashflow terbuka dengan persentase tabungan, kartu grafik dengan toggle `Line | Bar` dan inspect strip yang menampilkan angka titik terpilih, serta rincian pengeluaran dengan toggle `Account | Category` memakai bar dither seperti Home.

## What Changes

- Header `Chart` dengan pemilih rentang terbuka (`Period ▾`) yang membuka dropdown kecil (Week, Month, Year, Period); bawaan Period (bulan berjalan bila tidak ada periode); pada Period tersedia panah untuk berpindah periode.
- Hero terbuka tanpa kartu: `NET CASHFLOW · <rentang>` dengan `34% saved` hijau, nominal net besar bertanda, garis putus-putus, dan dua baris ledger `Income` dan `Expense` dengan nominal penuh.
- Kartu grafik `Income vs Expense`: legenda `In`/`Out`, toggle `Line | Bar`, inspect strip satu baris (bucket terpilih dengan angka masuk dan keluar), plot dengan sumbu Y satu baris (`30jt / 20jt / 10jt / 0`) dan sumbu X ringkas, sorotan kolom terpilih, dan seleksi dengan mengetuk.
- Bucket grafik: Week per hari, Month dan Period per minggu (`W1`, `W2`, ...), Year per bulan.
- Kartu `EXPENSE BREAKDOWN` dengan toggle `Account | Category` dan bar dither berwarna data seperti Budget di Home, nominal ringkas dan persentase.
- Data baru: bucket mingguan dan keterangan rentang bucket pada data grafik, serta pengeluaran per kategori.

## Capabilities

### New Capabilities
- `chart-screen`: layar Chart (header, rentang, hero, grafik, inspect strip, rincian pengeluaran).

### Modified Capabilities
<!-- tidak ada -->

## Impact

- Kode: `chart_screen.dart` dan widget di `features/chart/presentation/screens/widgets/` (ditulis ulang), `chart_filter_bar.dart` diganti, `chart_dao.dart`/repository/service (bucket mingguan, keterangan bucket, pengeluaran per kategori), `chart_data.dart`, `chart_state.dart` (bawaan rentang, pilihan bucket, mode rincian), model `CategoryExpense`.
- Test: DAO (bucket dan kategori), fungsi murni, widget lebar 390 dan 320, alur seleksi dan toggle.
- Tidak ada perubahan skema.
