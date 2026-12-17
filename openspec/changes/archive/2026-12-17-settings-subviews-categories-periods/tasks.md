# Tasks

> Prasyarat: `visual-alignment-1b-2b` sudah diarsipkan dan di-commit. Edit manual dengan diff minimal. Jangan jalankan `dart format` ke seluruh proyek. Jangan menyentuh `ios/.../Package.resolved`. Laporkan ke mandor setiap kali satu task selesai.

## 1. Aturan periode aktif

- [x] 1.1 Buat `lib/features/salary_period/domain/active_period.dart` berisi `periodCovers`, `activePeriodFor` (memilih `startDate` terbesar di antara yang memuat hari ini, tidak bergantung urutan input), dan `periodLengthDays` (inklusif), sesuai design #3. Verifikasi dengan unit test baru `test/features/salary_period/active_period_test.dart`: hari ini di tengah rentang, tepat di tanggal mulai, tepat di tanggal akhir, di luar semua rentang, periode tumpang tindih dengan input berurutan acak, dan 25 Nov–24 Dec = 30 hari.
- [x] 1.2 Ganti logika ganda: loop di `periodsSummary` (`settings_summary.dart`) diganti `activePeriodFor`, `_periodForToday` (`dashboard_state.dart`) diganti `activePeriodFor`, dan `_isCurrentPeriod` (`period_filter_card.dart`) diganti `periodCovers`. Verifikasi dengan `flutter test test/features/settings test/features/dashboard` hijau tanpa mengubah ekspektasi test lama, plus satu kasus baru di `settings_summary_test.dart` untuk periode tumpang tindih.

## 2. Komponen sub-view bersama

- [x] 2.1 Tambah `AppAddButton`, `AppHelperText`, `AppListSection` (opsional `trailing`), dan `AppListCard` (pemisah inset `surfaceVariant` 16/16, opsi `borderColor`) di `lib/core/widgets/`, satu file per widget, sesuai design #1. Verifikasi dengan widget test per file: `+ Add` memanggil `onPressed` dan berwarna `primary`/`textDark` dengan tinggi 30; `AppListCard` dengan 3 baris punya tepat 2 pemisah yang inset dan tidak ada pemisah setelah baris terakhir; `borderColor` menghasilkan border 1px warna itu; label `AppListSection` tampil bersama `trailing`.
- [x] 2.2 Tambah `AppSegmentedFilter<T>` (segmen aktif latar `surfaceVariant` teks `primary`, `Semantics(selected:)`) dan token `AppColors.goldBadge` (#332B14). Verifikasi dengan widget test: mengetuk segmen memanggil `onChanged` dengan nilainya, hanya segmen terpilih yang bergaya aktif dan bersemantik selected. Lalu `flutter test test/core/widgets` hijau.

## 3. Sub-view Categories

- [x] 3.1 Buat `isSystemCategory` (`categories/domain/system_category.dart`) dan logika tampilan `CategoryFilter`, `categoryCounts`, `visibleGroups` (`categories/presentation/states/category_view.dart`), sesuai design #4–5. Verifikasi dengan unit test: Admin Fee expense terdeteksi sistem sedangkan Admin Fee income atau nama lain tidak; hitungan All mencakup `both`; filter Expense hanya mengembalikan grup expense; grup kosong dibuang; urutan expense, income, both.
- [x] 3.2 Tulis ulang `CategoriesScreen` sesuai spec `category-management` dan design #6:
  - `+ Add` di slot `action`
  - teks bantuan dan filter
  - `AppListSection` + `AppListCard` per grup, dengan widget `CategoryRow` (tag `system`)
  - `Dismissible` `endToStart` + `showAppConfirm` untuk hapus, tanpa `Dismissible` untuk kategori sistem
  - keadaan loading, error, dan kosong
  - hapus pemakaian `AppDataCard`/`AppChip` dari layar ini

  Verifikasi dengan widget test baru `test/features/categories/categories_screen_test.dart`:
  - label `EXPENSE · n` / `INCOME · n` dan hitungan filter
  - filter Expense menyembunyikan kartu INCOME
  - kartu BOTH hanya muncul bila ada isinya
  - tag `system` hanya di Admin Fee
  - geser + konfirmasi memanggil hapus dan menampilkan `Category deleted`
  - geser + batal tidak menghapus
  - geser Admin Fee tidak memunculkan dialog
  - error menampilkan tombol coba lagi

  Sesuaikan `sub_view_screens_test.dart` (ketuk `Add`, bukan `ADD CATEGORY`) hingga hijau.
- [x] 3.3 Kunci nama dan jenis di `CategoryFormSheet` untuk kategori sistem dalam mode ubah, sedangkan warna tetap bisa diubah dan simpan mengirim nama/jenis asli. Verifikasi dengan widget test: field nama tidak bisa diketik, tombol jenis tidak bereaksi, ganti warna + simpan memanggil `update` dengan nama `Admin Fee` dan jenis `expense`; kategori biasa tetap bisa diubah penuh.

## 4. Sub-view Salary Periods

- [x] 4.1 Buat logika tampilan `groupPeriods`, `defaultExpandedYear`, dan `periodRangeLabel` (`salary_period/presentation/states/salary_period_view.dart`), sesuai design #4. Verifikasi dengan unit test:
  - periode aktif dikeluarkan dari grup
  - tahun diambil dari `endDate` dan diurutkan menurun
  - `allPast` benar/salah
  - tahun default = tahun berjalan, atau grup terbaru bila tahun berjalan tidak ada
  - `periodRangeLabel` menghasilkan `25 Nov – 24 Dec` (en dash), termasuk rentang lintas tahun `25 Dec – 24 Jan`
- [x] 4.2 Tulis ulang `SalaryPeriodsScreen` sesuai spec `salary-period-management` dan design #2 dan #6:
  - `+ Add`, teks bantuan
  - seksi `ACTIVE PERIOD` dengan `ActivePeriodCard` (`AppListCard` `borderColor: goldBorder`, badge `ACTIVE`, `rentang · n days`, nominal via `CurrencyFormatter.format` atau `—`)
  - grup tahun: header `<tahun> · n past`/`n periods` dengan `Pixel.chevronup` saat terbuka, kartu satu baris `<tahun>` · `n periods` · `Pixel.chevrondown` saat terlipat
  - `SalaryPeriodRow` dua lapis
  - ketuk untuk ubah, `Dismissible` + konfirmasi untuk hapus (termasuk kartu aktif)
  - state `_expanded` sesuai design #4, tanggal dari `todayProvider`
  - keadaan loading, error, dan kosong

  Verifikasi dengan widget test baru `test/features/salary_period/salary_periods_screen_test.dart`, dengan `todayProvider` di-override ke 17 Dec 2026:
  - kartu aktif menampilkan nama, `ACTIVE`, `25 Nov – 24 Dec · 30 days`, `Rp 12.500.000`
  - tanpa periode aktif, seksi tidak tampil
  - 2026 terbuka dan 2025 terlipat dengan `12 periods`
  - ketuk kartu 2025 membukanya
  - periode tanpa gaji menampilkan `—`
  - geser + konfirmasi menghapus dan menampilkan `Salary period deleted`
  - grup yang dibuka tetap terbuka setelah provider dimuat ulang

  Sesuaikan `sub_view_screens_test.dart` hingga hijau.

## 5. Dokumen dan verifikasi akhir

- [x] 5.1 Perbarui `CLAUDE.md` (daftar widget bersama baru: `AppAddButton`, `AppHelperText`, `AppListSection`, `AppListCard`, `AppSegmentedFilter`; helper `active_period.dart`) dan `docs/superpowers/progress.md` (baris 2B-3 `settings-subviews-categories-periods`, status APPLY lalu TES MANUAL). Verifikasi dengan membaca diff dokumen.
- [x] 5.2 Jalankan `flutter analyze` dan `flutter test` penuh. Verifikasi analyze bersih dan semua test hijau, lalu bandingkan render kedua layar dengan frame 3 dan 4 `docs/design-handoff/assets/07_settings_flow.png` dan laporkan selisih yang tersisa. Uji manual oleh pengguna: filter, geser hapus, Admin Fee terkunci, kartu periode aktif, buka-lipat tahun, dan sublabel hub tetap benar setelah tambah/hapus.

## Workflow follow-up

- Arsipkan change ini hanya setelah uji manual oleh pengguna selesai.
- Sesudah arsip, 2B-2 (Accounts) memakai ulang komponen dari grup 2.
