## Context

Lihat proposal.md. Sheet sekarang ada di `period_selector.dart` (`_PeriodPickerSheet`, `_TerminalPeriodTile`, `_YearChip`, `_CurrentBadge`), dibuka lewat `showAppBottomSheet` dengan `AppBottomSheetFrame(title: 'SELECT PERIOD')` varian melayang. `AppBottomSheetFrame` varian `docked` sudah ada (header `[x]`, judul tengah, slot `trailing` 32 x 32, pegangan, sudut atas 14) dan dipakai form Settings. `periodRangeLabel` (`25 Nov – 24 Dec`, en dash) sudah ada di `salary_period_view.dart`. `CurrencyFormatter.compactBare` ada sejak 3A. Rujukan visual: `02_home_flow.png` frame keempat (`Home / 4`) dan `dashboard.spec.md` butir 7.

## Goals / Non-Goals

**Goals:**
- Sheet bergaya mockup dengan perilaku pemilihan yang sama persis.
- Header docked menampung tautan teks tanpa menggeser judul dari tengah.

**Non-Goals:**
- `selectedPeriodProvider`, `effectivePeriodProvider`, dan aturan periode aktif.
- Layar Salary Periods dan form periode.
- Sheet lain (transaksi, budget, form Settings) kecuali dampak header yang tetap kompatibel.

## Decisions

1. **Pakai `AppBottomSheetFrame(docked: true, title: 'Select period', trailing: Manage)`.** Tidak ada kerangka sheet baru. Redup latar 68% lewat `barrierColor: Colors.black.withValues(alpha: 0.68)` pada pemanggilan `showAppBottomSheet` bila fungsi itu belum memiliki parameter; bila belum, tambahkan parameter `barrierColor` opsional (default tetap).
2. **Header: judul di tengah sejati.** `_DockedHeader` diubah dari `Row` + `Expanded` menjadi `Stack`/`Row` yang menaruh judul pada `Center` penuh lebar, dengan `[x]` dan `trailing` sebagai `Align` kiri dan kanan. Slot `trailing` tidak lagi dipaksa 32 x 32 melainkan `minWidth/minHeight 32`. Sheet docked yang ada (form Settings) tetap tampil sama karena aksi hapus 32 x 32 tidak berubah.
3. **`Manage`:** `InkWell` teks `textSecondary` 12; `onTap` menutup sheet (`Navigator.pop`) lalu `context.push(AppRoutes.salaryPeriods)` dengan `context` milik pemilih (bukan konteks sheet) setelah pop, agar tombol kembali dari sub-view menuju Home.
4. **Kartu mode cepat:** satu `Container` `surface` radius kecil berisi dua `_QuickRow` dipisah `Divider(surfaceVariant)`. Baris terpilih berlatar `#1D1A12`, judul `primary`, ikon `Pixel.calendar` emas (Current) atau `Pixel.menu` `textMuted` (All) dan `Pixel.check` emas di kanan. Memakai ikon yang sudah ada di `pixelarticons` (`calendartoday` dipakai sekarang; ganti ke ikon kalender yang disebut spek bila tersedia, jika tidak tetap `calendartoday`).
5. **Chip tahun:** urut menurun; aktif berlatar `#332B14` dan bingkai `primary`, tidak aktif berbingkai `border` di atas `surface`, tinggi ~32, radius kecil. Tahun awal: tahun periode spesifik terpilih; bila Auto, tahun periode yang mencakup hari ini; bila tidak ada, tahun terbaru; bila All, tahun terbaru. Perilaku `_selectedYear` yang ada (diinisialisasi di `initState`) diperluas, bukan diganti.
6. **Daftar periode:** satu kartu `surface` dengan pemisah `surfaceVariant`; urut menurun menurut `startDate`. Baris: kiri nama + `_CurrentBadge` + rentang (`periodRangeLabel`), kanan `Rp ${compactBare(salaryAmount)}` atau `—` (`textSecondary`). Baris terpilih sama gaya kartu cepat (latar `#1D1A12` + centang). Lencana `CURRENT` dipertahankan dengan gaya emas redup bergaris tipis.
7. **Ketinggian:** sheet dibatasi 80% tinggi layar; daftar periode `Flexible` + bergulir; kartu cepat dan chip tahun tetap terlihat di atas daftar.
8. **Keadaan memuat/gagal:** isi `periodsAsync.when` yang ada dipertahankan (indikator dan `Try Again`), dipindah ke tubuh sheet docked.

## Risks / Trade-offs

- Mengubah `_DockedHeader` menyentuh semua sheet docked; mitigasi: test header yang ada harus hijau tanpa perubahan, ditambah test baru aksi teks dan judul tetap di tengah.
- Tahun awal berubah dari "tahun pertama menaik" ke "tahun pilihan"; pengguna yang terbiasa melihat tahun lama dulu akan melihat tahun terbaru dulu (sesuai mockup).
- Ikon kalender/`menu` bergantung pada ketersediaan ikon pixelarticons; fallback ke ikon yang sudah dipakai.
