## Why

History belum punya bagian khasnya: kartu `SPEND INTENSITY` bergaya GitHub contribution graph yang memperlihatkan pola belanja harian selama 16 minggu dan membuka transaksi satu hari dengan satu ketukan (`04_history_flow.png` frame 1 dan 2, `history.spec.md`). Change `history-restyle` (5A) sudah menyediakan slot kosong untuk kartu ini.

## What Changes

- Kartu `SPEND INTENSITY` di slot heatmap: grid 7 baris (Senin sampai Minggu) kali 16 kolom minggu, label hari `M`, `W`, `F`, `S` dan label bulan di atas kolom, lima level warna berdasarkan pengeluaran harian relatif terhadap rata-rata belanja harian jendela 16 minggu, serta legenda `Avg -184k/day` dan `low ▢▢▢▢▢ high`.
- Day Mode: mengetuk sebuah hari memfilter History ke hari itu (pemilih rentang berlabel `Day ▾`, kotak hari aktif berbingkai putih di heatmap, baris navigasi `‹ Sun, 6 Dec 2026 ›` dengan `5 tx · -477.000`, legenda `-477k · 1.3× daily avg`, daftar transaksi hari itu atau `No-spend day`).
- Heatmap tidak mengikuti pilihan rentang (jendela tetap 16 minggu berakhir minggu ini), ikut diperbarui saat transaksi berubah, dan terlipat saat pencarian aktif.
- Query data harian baru; tidak ada perubahan skema.

## Capabilities

### New Capabilities
<!-- tidak ada; requirement baru ditambahkan ke history-screen -->

### Modified Capabilities
- `history-screen`: kartu heatmap, aturan level, Day Mode lewat heatmap, dan perilaku saat pencarian.

## Impact

- Kode: `TransactionDao.getDailyExpense` (+ repository/service), fungsi murni `spend_heatmap.dart` (jendela, level, rata-rata, perkalian), provider heatmap, widget `HistoryHeatmapCard` di slot `history-heatmap-slot`, pemilih rentang (label `Day`), baris navigasi (mode hari).
- Test: fungsi murni (jendela, level, batas), DAO (agregasi harian), widget lebar 390/320, alur ketuk hari.
- Tidak ada perubahan skema atau layanan penyimpanan.
