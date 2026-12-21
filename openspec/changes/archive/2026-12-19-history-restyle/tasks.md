## 1. Data

- [x] 1.1 Tambah `TransactionDao.getTotals(filter)` dan `getDayTotals(dates)` (income/expense, transfer dan adjustment dikecualikan, kondisi filter sama dengan `getAll`), repository, service, dan provider `rangeTotalsProvider` / `dayTotalsProvider` yang ikut `transactionsRevisionProvider`. Test DAO dengan database dalam memori (rentang, periode gaji, All, hari yang terbagi halaman).
- [x] 1.2 Bawaan rentang: periode berjalan bila ada, selain itu bulan berjalan (tanpa menimpa pilihan pengguna); tambah `historySearchOpenProvider` dan `historyTypeFilterProvider` dan terapkan filter jenis di `TransactionsController`. Test.

## 2. Widget

- [x] 2.1 Pecah `TransactionScreen` ke `widgets/history/` dan buat `HistoryHeader` (judul, ikon cari 34 x 34, pemilih rentang) serta `HistoryRangeDropdown` (CapturePopover, enam pilihan, chevron berbalik) menggantikan `TransactionRangeFilter`. Test lebar 390/320.
- [x] 2.2 `HistoryNavRow` (`‹ rentang ›` + net dari `rangeTotalsProvider`; panah Period memakai daftar periode; All tanpa panah).
- [x] 2.3 `HistoryDayCard` dan `HistoryRow` (judul hari emas/abu, total harian penuh dari `dayTotalsProvider`, garis putus-putus, titik kategori, nominal bertanda tanpa `Rp`), skeleton dan keadaan kosong bergaya baru. Test.

## 3. Pencarian dan hapus

- [x] 3.1 `HistorySearchBar` (gaya terminal, `×`), chip jenis, `HistorySearchSummary` (`N matches in <rentang>` + total), kartu `SEARCH RESULTS · "kata"` dengan tanggal singkat pada judul baris; menutup pencarian membersihkan teks dan filter. Test.
- [x] 3.2 `HistorySwipeRow` (slot `Delete` merah tua 78 x 44 di dalam kartu, baris terangkat saat digeser) dengan konfirmasi `showAppConfirm` ber-mini struk; pertahankan alur `adjustment` dan baris biaya admin. Test geseran melewati dan sebelum ambang, konfirmasi dan batal.

## 4. Penutup

- [x] 4.1 Perbarui test layar History lama ke widget baru (tidak ada kasus yang dibuang), `CLAUDE.md`, dan jalankan `flutter analyze` serta `flutter test` penuh.
- [x] 4.2 Bandingkan render dengan `04_history_flow.png` (frame 1, 3, 4, 5) dan catat selisih.
- [x] 4.3 Uji manual pengguna di perangkat: ganti rentang lewat dropdown dan navigasi panah, kartu hari dan total harian, cari dan filter jenis, geser hapus (melewati dan sebelum ambang) dengan konfirmasi mini struk, ketuk baris untuk edit, serta buka dari prompt tambah.
