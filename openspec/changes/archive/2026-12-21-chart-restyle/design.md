## Context

Lihat proposal.md. Chart kini: `ChartFilter{unit week/month/year, salaryPeriod}` dengan `chartFilterProvider`, `chartViewProvider` (line/bar), `chartProvider` (`ChartData{labels,income,expense}`), `expenseByAccountProvider`; `ChartDao` membuat bucket harian untuk week/month/periode dan bulanan untuk year; widget `IncomeExpenseChart` memakai `fl_chart` dengan tooltip bawaan (`LineTouchData`/`BarTouchData`) dan `ChartSummaryRow` tiga kartu. History (5A/5B) sudah punya pola yang dipakai ulang: dropdown rentang dengan `CapturePopover`, daftar periode berjalan, `AppReceiptDash`, `AppDitherBar`, `CurrencyFormatter.compactBare`, dan bawaan rentang "periode berjalan lalu bulan". Rujukan: `06_chart_flow.png` (dua frame: Year + By Account dengan Line, Period + By Category dengan Bar) dan `chart.spec.md`.

## Goals / Non-Goals

**Goals:**
- Layar Chart bergaya mockup dengan angka yang benar (net, persentase, bucket, kategori).
- Interaksi pilih-bucket yang konsisten untuk `Line` dan `Bar` (inspect strip + sorotan) tanpa tooltip bawaan.

**Non-Goals:**
- Navigasi mundur untuk Week, Month, dan Year (tetap rentang berjalan).
- Perubahan skema atau layanan transaksi; rincian kategori tidak memakai budget.

## Decisions

1. **Pemilih rentang:** `ChartRangeDropdown` memakai `CapturePopover` (empat pilihan) menulis `chartFilterProvider`. Bawaan: `chartFilterProvider` diinisialisasi periode berjalan bila ada, selain itu `ChartFilter()` bulan; inisialisasi sekali setelah `salaryPeriodProvider` siap tanpa menimpa pilihan pengguna (pola sama dengan History). Panah periode pindah dari baris filter lama ke label hero (`ChartHero`), memakai logika daftar periode terurut yang ada.
2. **Model data bucket:** `ChartData` ditambah `captions` (keterangan per bucket: `2–8 Dec`, `Nov 2026`, `Thu, 18 Dec`) dan `ranges` (awal-akhir per bucket, agar bucket berisi hari ini dapat dicari). `ChartDao`: `_daily` hanya untuk Week; fungsi baru `_weekly(start, end)` membuat bucket 7 hari sejak awal rentang (`W1`..), bucket terakhir dipotong di akhir rentang, dipakai untuk Month dan Period; `_monthly` tetap untuk Year dengan label `Jan`..`Dec`. Transfer dan adjustment tidak dihitung (aturan yang sudah ada).
3. **Rincian per kategori:** `CategoryExpense{categoryId, name, colorHex, total, percentage}` dan `ChartDao.getExpenseByCategory(range)`, diteruskan repository dan service; provider `expenseByCategoryProvider` (sama dengan provider rekening, ikut `chartFilterProvider` dan `transactionsRevisionProvider`). Mode tampil disimpan di `chartBreakdownModeProvider` (account/category). Layanan rekening yang menyembunyikan daftar bila tak satu pun punya rekening tetap dipertahankan.
4. **Hero:** `ChartHero` murni berdasar `ChartData` (total income/expense dari seluruh bucket): net, persentase tabungan (`round(net/income*100)`), kasus `overspent`, dan tanpa pemasukan. Fungsi murni `chartSaveLabel(income, expense)` diuji.
5. **Grafik dan seleksi:** `fl_chart` tetap dipakai tetapi `touch` bawaan dimatikan (`enabled: false`) dan seleksi dikendalikan sendiri: `GestureDetector` di atas plot memetakan posisi ketuk ke indeks bucket berdasarkan lebar plot (fungsi murni `chartBucketAt(x, plotLeft, plotWidth, count)`), menyimpan `chartSelectedBucketProvider`. Sorotan: garis vertikal emas tipis (`Line`) atau kotak emas redup (`Bar`) digambar lewat `CustomPaint` overlay. Node `Line` berupa kotak persegi (`FlDotSquarePainter`/painter kustom) dan batang bersudut tajam. Bucket awal: indeks yang `ranges` memuat hari ini, selain itu terakhir; diatur ulang saat rentang berganti.
6. **Sumbu:** `chartAxisTicks(maxValue)` murni menghasilkan empat tick `0`, `1/3`, `2/3`, `max` pada kelipatan rapi (1, 2, 4, 5, 10 x 10^n) dan label `compactBare` satu baris tanpa pembungkus; sumbu X menipis (`every = ceil(count*labelWidth/plotWidth)`).
7. **Inspect strip:** `Container` `surfaceVariant` satu baris (`Text.rich`): kiri `label · caption` emas, kanan angka masuk (hijau) dan keluar (merah) dengan `compactBare` bertanda.
8. **Baris rincian:** memakai `AppDitherBar(fraction: pct/100, color: warna data)` seperti Budget; kotak warna 8 x 8; nominal `Rp ${compactBare(total)}`; persentase `toStringAsFixed(1)%`.
9. **Pemecahan berkas:** `chart_screen.dart` hanya merakit; widget baru: `ChartHeader`, `ChartRangeDropdown`, `ChartHero`, `ChartCard` (+ `ChartLegend`, `ChartViewToggle`, `ChartInspectStrip`, `ChartPlot`), `ChartBreakdownCard`; `chart_filter_bar.dart`, `chart_summary_row.dart`, `expense_by_account_card.dart`, dan `income_expense_chart.dart` lama diganti.

## Risks / Trade-offs

- Mengganti tooltip bawaan `fl_chart` dengan seleksi sendiri membutuhkan pemetaan koordinat yang akurat; diuji pada lebar 390 dan 320 dengan jumlah bucket 7, 5, dan 12.
- Year selalu menampilkan dua belas bulan (mockup menampilkan enam karena data contoh baru mulai Juli); pada layar sempit label menipis.
- Bucket mingguan dipotong di akhir periode sehingga bucket terakhir bisa kurang dari 7 hari; keterangan bucket menyebutnya jelas.
- Menyembunyikan navigasi mundur untuk Week/Month/Year menyamai perilaku sekarang, tetapi mockup tidak menunjukkan panah sama sekali; Period tetap bernavigasi lewat label hero.
