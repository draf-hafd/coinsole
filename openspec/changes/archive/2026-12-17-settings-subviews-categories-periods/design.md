# Design

## Context

Lihat proposal.md bagian Why. Kondisi kode saat ini:

- **Layar:** `CategoriesScreen` dan `SalaryPeriodsScreen` sudah memakai `AppSubViewScaffold` (top bar 50px, slot `action` kanan sudah tersedia tapi belum dipakai). Isinya masih `AppDataCard` + `AppChip` (tombol X untuk hapus).
- **Logika periode aktif ada di tiga tempat** dengan rumus yang sama (rentang inklusif):
  - `periodsSummary` di `settings_summary.dart`
  - `_periodForToday` di `dashboard_state.dart`
  - `_isCurrentPeriod` di `period_filter_card.dart`

  Dua yang pertama mengambil kecocokan pertama dan bergantung pada urutan DAO (`startDate` desc).
- **Tanggal hari ini** tersedia lewat `todayProvider` (tanggal tanpa jam). Ringkasan hub sudah memakainya, jadi bisa di-override di test.
- **Admin Fee** dikenali dari nama + jenis (`adminFeeCategoryName`, `'expense'`) oleh `AppDatabase.adminFeeCategoryId()`, yang membuatnya ulang bila hilang. Tidak ada kolom penanda sistem.
- **Pola geser untuk hapus** sudah ada di `transaction_screen.dart`: `Dismissible` `endToStart` + `confirmDismiss` memakai `showAppConfirm`.
- **Ketergantungan:** change ini mengandalkan `visual-alignment-1b-2b` (default `AppCard` tanpa border, pemisah inset `SettingsRow`, varian `AppButton`). Change itu harus diarsipkan dulu.

## Goals / Non-Goals

**Goals:**
- Komponen sub-view yang bisa dipakai ulang oleh Accounts (2B-2) tanpa perubahan.
- Satu sumber kebenaran untuk aturan periode aktif.
- Logika tampilan (filter, pengelompokan tahun, label) bisa diuji tanpa render penuh.

**Non-Goals:**
- Kolom `is_system` atau perubahan skema apa pun.
- Mengubah tampilan form sheet di luar penguncian kategori sistem.
- Mengubah `AppDataCard`/`AppChip`: keduanya tetap ada untuk Accounts sampai 2B-2.

## Decisions

### 1. Komponen bersama baru di `lib/core/widgets/`

```
AppSubViewScaffold(action: AppAddButton(onPressed))   <- slot yang sudah ada
  body: ListView
    AppHelperText('Tap to edit · swipe left to delete')
    [AppSegmentedFilter]                 (Categories saja)
    AppListSection(label: 'EXPENSE · 9', child: AppListCard(rows))
```

- **`AppAddButton`:** tombol kompak `+ Add`. Ikon `Pixel.plus` dan teks `Add`, latar `AppColors.primary` (#FFD65A), teks `AppColors.textDark` SemiBold, tinggi 30, radius 2, padding horizontal 12. Bukan varian `AppButton`, karena ukuran dan ikon-plus-teksnya khusus top bar dan varian `AppButton` sudah 9.
- **`AppHelperText`:** teks 10px `textMuted`.
- **`AppListSection`:** label seksi kecil kapital (gaya `DATA`/`BACKUP` di hub) + child, dengan jarak bawah antarseksi seragam. Opsional `trailing` di kanan label (chevron grup tahun).
- **`AppListCard`:** `AppCard` (tanpa border, padding 0) yang menyusun daftar widget baris dan menyisipkan `Divider` 1px `surfaceVariant` (#222225) yang inset 16 di kiri dan kanan di antara baris, sama dengan `SettingsRow`. Opsi `borderColor` untuk kartu periode aktif (`goldBorder`, #4A4024, 1px).
- **`AppSegmentedFilter<T>`:** wadah `surface` + border `border` (#2C2C30) radius 2. Segmen aktif berlatar `surfaceVariant` dengan teks `primary`, segmen lain teks `textSecondary`. Setiap segmen punya `Semantics(selected:)`.

Alternatif yang ditolak: membangun langsung di tiap layar. Ditolak karena Accounts akan menyalin semuanya, dan 2B-2 jadi lebih mahal.

Satu file per widget, masing-masing dengan widget test sendiri.

### 2. Baris daftar

- **`CategoryRow`** di `categories/presentation/screens/widgets/`: kotak warna 8x8 (`AppColors.fromHex`), nama 12px `textPrimary`, tag opsional `system` (10px `textMuted`), `Pixel.chevronright` `textMuted`.
- **`SalaryPeriodRow`** di `salary_period/presentation/screens/widgets/`: dua lapis, nama 13px `textPrimary` di atas dan rentang 10px `textMuted` di bawah. Di kanan nominal `tnum` 11px atau `—`, lalu chevron.
- **`ActivePeriodCard`:** nama `primary` 13px Medium, badge `ACTIVE` (latar #332B14 sebagai token baru `AppColors.goldBadge`, teks `primary` 9px), chevron `primary`, baris bawah `rentang · n days` dan nominal.
- Hapus dengan geser dibungkus di layar, bukan di widget baris. Pakai `Dismissible(key: ValueKey('category-<id>'), direction: endToStart, confirmDismiss: showAppConfirm..., onDismissed: hapus)`. Latar hapus mengikuti `transaction_screen` (`AppColors.expense` + `Pixel.trash`), dipotong mengikuti kartu.
- Kategori sistem tidak dibungkus `Dismissible`.

### 3. Aturan periode aktif dipusatkan

Fungsi murni baru di `lib/features/salary_period/domain/active_period.dart`:

```dart
bool periodCovers(SalaryPeriodModel p, DateTime today);       // inklusif
SalaryPeriodModel? activePeriodFor(List<SalaryPeriodModel> periods, DateTime today);
  // memfilter yang memuat today, lalu ambil startDate terbesar; tidak bergantung urutan input
int periodLengthDays(SalaryPeriodModel p);                     // inklusif: end - start + 1
```

Ketiga tempat di Context memanggil fungsi ini:
- `periodsSummary` memakai `activePeriodFor`.
- `_periodForToday` di `dashboard_state.dart` diganti `activePeriodFor`.
- `_isCurrentPeriod` di `period_filter_card.dart` diganti `periodCovers`.

Perilaku dashboard tidak berubah, karena data dari DAO sudah urut `startDate` desc.

### 4. Logika tampilan sebagai fungsi murni

Di `salary_period/presentation/states/salary_period_view.dart`:

```dart
class PeriodYearGroup { final String year; final List<SalaryPeriodModel> periods; final bool allPast; }
({SalaryPeriodModel? active, List<PeriodYearGroup> groups}) groupPeriods(List<SalaryPeriodModel> periods, DateTime today);
String defaultExpandedYear(List<PeriodYearGroup> groups, DateTime today); // tahun berjalan, atau grup terbaru
String periodRangeLabel(SalaryPeriodModel p); // '25 Nov – 24 Dec' via DateFormat('d MMM', 'en_US'), en dash U+2013
```

- Tahun diambil dari `endDate`.
- `allPast` true bila semua `endDate` < `today`. Header `<tahun> · n past` bila `allPast`, selain itu `<tahun> · n periods`.

Di `categories/presentation/states/category_view.dart`:
- `enum CategoryFilter { all, expense, income }`
- fungsi `categoryCounts(list)` dan `visibleGroups(list, filter)`, yang mengembalikan daftar `(type, label, items)` urut expense, income, both, dengan grup kosong dibuang.
- Tab All menghitung semua kategori, termasuk `both`.

Pilihan filter dan keadaan buka-lipat cukup disimpan sebagai state lokal `ConsumerStatefulWidget`, tanpa provider.

Untuk buka-lipat, simpan `Set<String> _expanded`, diisi `defaultExpandedYear` saat data pertama kali datang (`_initialized`). Grup baru yang muncul kemudian otomatis terlipat. Ini memenuhi spec "bertahan setelah dimuat ulang".

### 5. Kategori sistem

- Fungsi `bool isSystemCategory(CategoryModel c)` di `lib/features/categories/domain/system_category.dart` mengembalikan `c.isExpense && c.name == adminFeeCategoryName`, memakai konstanta dari `default_categories.dart`. `CategoryModel` tetap bersih.
- `CategoryFormSheet` dalam mode ubah untuk kategori sistem:
  - field nama `enabled: false` (atau `readOnly`) dengan nilai tetap
  - tombol jenis dinonaktifkan
  - pemilih warna aktif
  - simpan tetap mengirim nama dan jenis asli

Alternatif kolom `is_system`: ditolak karena butuh migrasi skema dan backup. Lagi pula, deteksi berbasis nama memang yang dipakai `adminFeeCategoryId()`, jadi mengunci nama menjaga keduanya tetap konsisten.

### 6. Tata letak layar

```
Categories                          Salary Periods
+---------------------------------+ +---------------------------------+
| <-  Categories          [+ Add] | | <-  Salary Periods      [+ Add] |
| Tap to edit · swipe left to del | | Tap to edit · swipe left to del |
| [All (12)|Expense (9)|Income(3)]| | ACTIVE PERIOD                   |
| EXPENSE · 9                     | | +-gold-------------------------+|
| +-----------------------------+ | | | December 2026 [ACTIVE]     >  ||
| | # Housing                 > | | | | 25 Nov - 24 Dec · 30 days  Rp ||
| | # Admin Fee        system > | | | +------------------------------+|
| +-----------------------------+ | | 2026 · 11 PAST                ^ |
| INCOME · 3                      | | +------------------------------+|
| +-----------------------------+ | | | November 2026        Rp ... > ||
| | # Salary                  > | | | | 25 Oct - 24 Nov              ||
| +-----------------------------+ | | +------------------------------+|
+---------------------------------+ | +------------------------------+|
                                    | | 2025           12 periods  v ||
                                    | +------------------------------+|
                                    +---------------------------------+
```

- Padding layar mengikuti yang sekarang (`s16`, `section`, `bottomInset`).
- Keadaan loading memakai indikator ringkas yang sudah ada (`AppChipsLoading`). Error memakai `AppErrorView(compact: true)` dengan `onRetry: ref.invalidate(...)`. Kosong memakai `AppEmptyHint`.
- `+ Add` selalu ada di top bar, apa pun keadaannya.

## Risks / Trade-offs

- [Nama `Admin Fee` diganti lewat restore backup lama] → `adminFeeCategoryId()` akan membuat Admin Fee baru, sama seperti sekarang. Change ini tidak memperburuk keadaan.
- [Latar merah geser + ikon putih kontrasnya 3,13:1, isu yang tercatat sejak 1A] → ikuti pola yang ada supaya konsisten. Perbaikan kontras ditangani bersama transaksi di fase 5.
- [`Dismissible` di dalam kartu dengan pemisah inset bisa menyisakan pemisah ganda setelah baris hilang] → kartu dibangun ulang dari data provider setelah invalidate. Hapus baris dari daftar lokal saat `onDismissed` untuk menghindari galat "dismissed Dismissible still in tree".
- [`DateFormat` butuh data locale] → pakai `en_US`, yang sudah tersedia tanpa `initializeDateFormatting`.
- [Test lama mencari `ADD CATEGORY`/`ADD SALARY PERIOD`] → disesuaikan ke `+ Add` di task terkait.

## Migration Plan

Tidak ada migrasi data. Rollback cukup dengan revert commit.
