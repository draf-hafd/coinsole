## Context

Lihat proposal.md. History (5A) sudah punya slot kosong `history-heatmap-slot` antara header dan `HistoryNavRow`, `rangeFilterProvider` dengan `RangeUnit.day` yang sudah berfungsi (daftar dan `getTotals` untuk satu hari), dropdown rentang yang memuat `Day`, `todayProvider`, `transactionsRevisionProvider`, token `incomeLow`/`income`/`expenseMid`/`expense`, serta `CurrencyFormatter.compactBare`. Pola agregasi harian sudah ada di `ChartDao._daily`. Rujukan: `04_history_flow.png` frame 1 dan 2, `history.spec.md` butir 2.

## Goals / Non-Goals

**Goals:**
- Heatmap yang akurat, ringan, dan mengikuti pembaruan data.
- Seluruh aturan (jendela, level, rata-rata, kelipatan) berupa fungsi murni teruji.
- Day Mode memakai mekanisme rentang yang sudah ada, bukan jalur baru.

**Non-Goals:**
- Mengubah pencarian, pemilih rentang selain label, atau data transaksi.
- Heatmap menurut kategori atau rekening.

## Decisions

1. **Fungsi murni `spend_heatmap.dart`** di `transactions/application/services/`: `heatmapWindow(DateTime today)` → `(DateTime start, int weeks=16)` dengan `start` = Senin 15 minggu sebelum Senin minggu ini; `heatmapLevel(double amount, double average)`; `heatmapAverage(Map<String,double> daily)` = total pengeluaran / jumlah hari yang pengeluarannya lebih dari nol (hari tanpa belanja tidak dihitung; nol bila tidak ada hari belanja); `heatmapMultiple(amount, average)` (satu desimal, null bila rata-rata nol). Semua diuji di batas level (tepat 50%, 100%, 200%).
2. **Data:** `TransactionDao.getDailyExpense(String start, String end)` → `Map<String, double>` (`SELECT transaction_date, SUM(amount) WHERE transaction_type='expense' AND transaction_date BETWEEN ... GROUP BY transaction_date`), diteruskan repository dan service. Provider `spendHeatmapProvider` (FutureProvider) memakai `todayProvider`, ikut `transactionsRevisionProvider`, dan menghasilkan model `SpendHeatmap{start, daily, average}`.
3. **Widget `HistoryHeatmapCard`:** `AppCard` datar; `LayoutBuilder` menghitung ukuran kotak `cell = floor((inner - labelWidth - 15*gap)/16)` dibatasi 8..14, gap 4; digambar dengan satu `CustomPaint` (112 kotak) untuk kinerja, dengan `GestureDetector` yang memetakan koordinat ketuk ke hari (`hitTest` murni `heatmapCellAt(offset, cell, gap, labelWidth)` agar teruji); label hari `M W F S` di baris 0, 2, 4, 6; label bulan di atas kolom pertama tiap bulan; bingkai putih 1,5 pada hari aktif. Legenda di bawah dengan lima kotak level.
4. **Day Mode memakai `rangeFilterProvider`:** mengetuk hari menulis `RangeFilter(unit: day, anchor: tanggal)`; hari aktif diturunkan dari rentang (`unit == day` dan tanggal di jendela). Label pemilih menampilkan `Day`; navigasi `HistoryNavRow` mode hari menampilkan `EEE, d MMM yyyy` dan `N tx · -total` dari `getTotals`/jumlah transaksi hari itu (jumlah dari query tambahan `getDayTotals` yang sudah ada diperluas dengan `count`). Panah memakai `shifted` yang ada. Keadaan kosong hari: teks `No-spend day` (menggantikan `No transactions in this range` khusus Day Mode).
5. **Legenda Day Mode:** `-477k · 1.3× daily avg` dari `compactBare(total)` dan `heatmapMultiple`; netral `textSecondary`.
6. **Pencarian:** `HistoryHeatmapCard` disembunyikan (`AnimatedSize`/`Visibility`) saat `historySearchOpenProvider` true.
7. **Kerangka:** saat `spendHeatmapProvider` memuat, grid kerangka (kotak `surfaceVariant`) tanpa legenda angka.

## Risks / Trade-offs

- Rata-rata dihitung per hari belanja (bukan per hari kalender) agar belanja mingguan yang jarang tidak selalu tampak merah tua; penyimpangan dari mockup (`Avg -184k/day`) yang disengaja atas masukan pengguna.
- Pada lebar 320 kotak mengecil hingga 8 poin sehingga area ketuk kecil; mitigasi: hitbox per kolom/baris memakai pitch (cell+gap), bukan kotak saja.
- `CustomPaint` tunggal menyulitkan semantik aksesibilitas; mitigasi: `Semantics` ringkas pada kartu (ringkasan rata-rata) dan tidak per-kotak.
