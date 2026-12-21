## 1. Fungsi murni dan data

- [x] 1.1 Tulis `spend_heatmap.dart` (`heatmapWindow`, `heatmapLevel`, `heatmapAverage`, `heatmapMultiple`, `heatmapCellAt`) dengan unit test untuk batas level (tepat 50%, 100%, 200%), jendela pada berbagai hari dalam minggu dan pergantian tahun, rata-rata nol, dan pemetaan ketukan.
- [x] 1.2 Tambah `TransactionDao.getDailyExpense(start, end)` (+ repository, service) dan perluas `getDayTotals` dengan jumlah transaksi; provider `spendHeatmapProvider` (memakai `todayProvider`, ikut `transactionsRevisionProvider`). Test DAO (transfer dan adjustment dikecualikan, hari tanpa belanja, batas jendela).

## 2. Widget

- [x] 2.1 `HistoryHeatmapCard` di slot (grid 7 x 16 lewat satu `CustomPaint`, ukuran kotak menyesuaikan lebar, label hari dan bulan, legenda `Avg`/`low..high`, kerangka saat memuat, terlipat saat pencarian aktif). Test lebar nyata 390 dan 320 dan semua 16 kolom terlihat.
- [x] 2.2 Day Mode: ketuk hari menulis `RangeFilter(day)`, bingkai putih pada hari aktif, label pemilih `Day`, `HistoryNavRow` mode hari (`Sun, 6 Dec 2026` + `N tx · -total`), legenda `-477k · 1.3× daily avg`, keadaan kosong `No-spend day`, keluar lewat dropdown. Test alur (ketuk hari, panah, keluar, hari tanpa belanja).

## 3. Penyesuaian aturan rata-rata (dari uji manual)

- [x] 3.1 Ubah `heatmapAverage` menjadi rata-rata per hari belanja (hari dengan pengeluaran lebih dari nol; nol bila tidak ada), legenda menjadi `Avg -450k/spend day` dan Day Mode `-600k · 1.3× avg` (`heatmapMultiple` memakai rata-rata baru), kosong `Avg 0/spend day`; perbarui test fungsi murni (termasuk skenario 28 hari belanja Rp 600.000 dalam 112 hari menghasilkan level 3), test widget legenda, dan pastikan legenda muat di lebar 320 tanpa overflow.

## 4. Penutup

- [x] 4.1 Perbarui `CLAUDE.md` dan jalankan `flutter analyze` serta `flutter test` penuh; bandingkan render dengan `04_history_flow.png` frame 1 dan 2.
- [x] 4.2 Uji manual pengguna di perangkat: warna dan label heatmap, ketuk hari (bingkai, header `Day ▾`, navigasi, daftar), hari tanpa belanja, panah hari, keluar lewat dropdown, tambah transaksi lalu lihat heatmap berubah, pencarian menyembunyikan heatmap, layar kecil.
