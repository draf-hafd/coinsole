## 1. Data

- [x] 1.1 Perluas `ChartData` (captions dan ranges) dan `ChartDao`: bucket mingguan (`_weekly`) untuk Month dan Period, harian tetap untuk Week, bulanan untuk Year; test DAO dengan database dalam memori (potongan bucket terakhir, awal periode, pergantian bulan dan tahun).
- [x] 1.2 Tambah `CategoryExpense` dan `ChartDao.getExpenseByCategory`, repository, service, `expenseByCategoryProvider`, `chartBreakdownModeProvider`, `chartSelectedBucketProvider`, bawaan `chartFilterProvider` (periode berjalan lalu bulan). Test.
- [x] 1.3 Fungsi murni: `chartSaveLabel`, `chartAxisTicks`, `chartBucketAt`, `chartInitialBucket` dengan unit test (kelipatan rapi, penipisan label, batas ketukan, bucket berisi hari ini).

## 2. Widget

- [x] 2.1 `ChartHeader` + `ChartRangeDropdown` (CapturePopover, empat pilihan, chevron berbalik) menggantikan `ChartFilterBar`; `ChartHero` (label, panah periode, persentase tabungan, net, garis putus-putus, ledger). Test lebar 390/320.
- [x] 2.2 `ChartCard`: legenda, toggle `Line | Bar`, `ChartInspectStrip`, plot `Line`/`Bar` dengan seleksi sendiri (sorotan, node persegi, grid, sumbu Y satu baris, sumbu X menipis). Test seleksi, toggle, dan lebar 390/320 dengan 7, 5, dan 12 bucket.
- [x] 2.3 `ChartBreakdownCard` (toggle `Account | Category`, baris dengan `AppDitherBar`, nominal ringkas, persentase satu desimal, `No account`), kerangka memuat, keadaan kosong dan gagal. Test.

## 3. Penutup

- [x] 3.1 Hapus widget Chart lama yang tidak dipakai, perbarui test layar Chart lama ke widget baru (tidak ada kasus yang dibuang), `CLAUDE.md`, dan jalankan `flutter analyze` serta `flutter test` penuh.
- [x] 3.2 Bandingkan render dengan `06_chart_flow.png` (dua frame) dan catat selisih.
- [x] 3.3 Uji manual pengguna di perangkat: ganti rentang lewat dropdown, panah periode, hero (net, `% saved`), toggle `Line | Bar`, ketuk bucket (inspect strip dan sorotan), rincian `Account | Category`, keadaan kosong, layar kecil.
