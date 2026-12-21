## Context

Lihat proposal.md. `TransactionScreen` (511 baris) berisi header, `_SearchField`, `TransactionRangeFilter` (chip), daftar bergrup per tanggal (`_DateGroupCard`, `Dismissible`), skeleton, dan keadaan kosong. State: `rangeFilterProvider` (bawaan `RangeFilter.now(day)`, `RangeUnit` day/week/month/year/all plus `salaryPeriod`), `transactionSearchProvider` (pencarian klien: memuat seluruh rentang lalu menyaring deskripsi/kategori), `TransactionsController` (pagination 10). `DayTotals.of` menjumlah hanya item yang termuat. Helper tampilan bersama ada di `transaction_display.dart` (judul, subjudul, nominal bertanda). Dropdown anchored: `CapturePopover`. Konfirmasi: `showAppConfirm(preview:)`. Rujukan: `04_history_flow.png` (lima frame; frame 2 Day Mode dan heatmap diurus change berikutnya), `history.spec.md`.

## Goals / Non-Goals

**Goals:**
- Layar History bergaya mockup dengan perilaku data tetap benar (total penuh, pagination).
- Pecah `transaction_screen.dart` menjadi widget kecil agar change heatmap menambahkan satu slot tanpa membongkar ulang.

**Non-Goals:**
- Heatmap, Day Mode via heatmap, dan query data harian (change `history-heatmap`).
- Sheet edit dan logika hapus (sudah ada); pagination dan model data.

## Decisions

1. **Struktur widget** di `transactions/presentation/screens/widgets/history/`: `HistoryHeader`, `HistoryRangeDropdown`, `HistoryNavRow`, `HistoryDayCard`, `HistoryRow`, `HistorySearchBar`, `HistorySearchSummary`, `HistorySwipeRow`; `TransactionScreen` hanya merakit. Slot kosong disediakan antara header dan baris navigasi untuk kartu heatmap.
2. **Rentang:** `HistoryRangeDropdown` memakai `CapturePopover` (anchored di bawah pemilih, daftar enam item) dan menulis `rangeFilterProvider`. `Period` memanggil logika `_selectCurrentPeriod` yang ada (periode berjalan). Bawaan: `rangeFilterProvider` diinisialisasi dengan periode berjalan bila ada, selain itu `RangeFilter.now(month)`; karena periode dimuat asinkron, inisialisasi dilakukan lewat notifier yang menunggu `salaryPeriodProvider` sekali dan hanya bila pengguna belum mengubah rentang. `RangeUnit.day` tetap tersedia lewat dropdown.
3. **Total penuh:** tambahkan `TransactionDao.getTotals(TransactionFilter)` (SUM income dan expense dengan kondisi filter yang sama dengan `getAll`, tanpa halaman, transfer dan adjustment dikecualikan) dan `TransactionDao.getDayTotals(List<String> dates)` (satu query `GROUP BY transaction_date`); diteruskan lewat repository dan service, dibaca provider `rangeTotalsProvider` dan `dayTotalsProvider(dates)` yang ikut `transactionsRevisionProvider`. Net = income − expense. `DayTotals.of` tetap untuk mode pencarian (semua hasil termuat).
4. **Kartu hari:** `AppCard` datar tanpa border; header `Row(judul, total)` + garis putus-putus (`CustomPaint`, warna `receiptDash`, sama seperti RECENT di Home); judul emas untuk kelompok pertama, `textSecondary` untuk lainnya; format judul `TODAY · d MMM`, `YESTERDAY · d MMM`, selain itu `d MMM yyyy`.
5. **Baris:** `HistoryRow` memakai helper `transaction_display.dart` (judul/subjudul/nominal), titik 6 x 6 dari warna kategori (netral untuk transfer), dan tanggal singkat `d MMM` ditambahkan pada judul hanya di hasil pencarian.
6. **Pencarian:** ikon cari men-toggle `historySearchOpenProvider` (StateProvider baru); bar memakai gaya prompt terminal (`$ ▮`, border `primary` 1,5, tombol `×`), debounce 300 ms yang sudah ada dipertahankan; chip jenis memakai provider baru `historyTypeFilterProvider` (all/expense/income/transfer) yang diterapkan di `TransactionsController._filter` bersama penyaringan teks; ringkasan dan total dihitung dari hasil yang sudah termuat penuh (mode pencarian memuat seluruh rentang). Menutup pencarian mengosongkan teks dan filter jenis.
7. **Geser hapus:** tetap `Dismissible(direction: endToStart, confirmDismiss: ...)` agar logika konfirmasi dan hapus yang ada dipakai ulang; `background` diganti slot merah tua (78 x 44, `dangerBg`, `dangerBorder`, ikon `Pixel.trash` + `Delete`) yang berada di dalam kartu, dan child ditata sebagai baris terangkat (`#1E1E22`, border `border`, radius 4) selama `onUpdate` menunjukkan geseran. Konfirmasi: `showAppConfirm` dengan `preview` mini struk (judul, `Kategori · Rekening · d MMM`, `-Rp x`).
8. **Adjustment dan biaya admin:** perilaku `_open` yang ada dipertahankan (adjustment langsung konfirmasi hapus; baris biaya admin membuka transfer induk).
9. **Margin:** layar memakai margin horizontal bawaan (`AppSpacing.screen`) kecuali bila mockup jelas berbeda; tidak mengubah margin global.

## Risks / Trade-offs

- Mengubah bawaan rentang dari Day ke Period mengubah tanggal awal prompt tambah dari tab History (`addTransactionInitialDate` memakai rentang aktif); perilaku itu tetap benar karena menjepit ke dalam rentang, tetapi default tanggal berubah dari hari ini ke hari terdekat dalam periode.
- Inisialisasi rentang asinkron dapat membuat daftar sempat memuat rentang sementara; mitigasi: tampilkan skeleton sampai periode siap.
- Memecah layar besar menyentuh banyak test; setiap test lama dipetakan ke widget barunya, bukan dihapus.
- Query total tambahan menambah beban baca kecil per perubahan rentang; diabaikan untuk data lokal.
