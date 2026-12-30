# CLAUDE.md — Coinsole Flutter

Coinsole adalah aplikasi **local-first**: Drift (SQLite on-device) adalah source of truth, app jalan full offline. Tidak ada server/REST API. Google Sheets dipakai hanya sebagai backup/restore opsional (lihat `features/backup/`), bukan live DB.

## Stack

| Kebutuhan | Package |
|---|---|
| State management | `flutter_riverpod` |
| Local DB | `drift` (SQLite via `sqlite3_flutter_libs`) — source of truth, semua fitur baca/tulis lewat sini |
| Navigation | `go_router` |
| Chart | `fl_chart` |
| Backup (cloud, opsional) | `googleapis` (Sheets v4 + Drive v3) + `google_sign_in` (scope `drive.file`) — hanya dipakai di `features/backup/` |
| Scan bukti bayar | `image_picker` (pemilih galeri) + OCR di perangkat lewat kanal native sendiri: ML Kit dibundel (Android), Vision (iOS). Tanpa jaringan |
| Models | Entity domain murni, **tanpa JSON** (tidak ada `fromJson`/`toJson`). Code-gen hanya untuk Drift (`build_runner` + `drift_dev`). |

---

## Arsitektur

Logic dan UI **wajib dipisah**. Feature yang memiliki data sendiri dibagi menjadi 4 blok utama (`data`, `domain`, `application`, `presentation`) dengan sub-lapisan berikut:

```
features/<feature>/
├── data/
│   ├── datasources/       ← Drift DAO — query AppDatabase, kembalikan domain model langsung
│   └── repositories/      ← pass-through tipis ke DAO; domain, Failure
├── domain/
│   └── models/            ← entity murni (tanpa JSON, Drift, Flutter, Riverpod)
├── application/
│   └── services/          ← business logic (tanpa Riverpod, tanpa widget)
└── presentation/
    ├── states/            ← Riverpod FutureProvider / StateProvider
    ├── controllers/       ← glue Riverpod: panggil service, invalidate state
    └── screens/           ← UI only
        └── widgets/       ← widget lokal milik screen di folder ini
```

**Penempatan `widgets/`:** default-nya bersarang di dalam `screens/`, bukan sejajar dengannya. Widget baru ikut konvensi ini kecuali memang dipakai lintas-screen dalam satu feature.

Tidak ada layer `dtos/`. Drift men-generate row class yang sudah *typed* langsung dari skema tabel yang kita kuasai sendiri (`core/database/tables.dart`) — bukan wire format eksternal yang butuh anti-corruption layer — jadi mapping row Drift → domain model dilakukan langsung inline di DAO.

### Aturan ketat

| Lapisan | Boleh | Tidak boleh |
|---|---|---|
| `domain/models` | entity murni, getter | JSON, Drift, Flutter, Riverpod |
| `data/datasources` | `AppDatabase` (Drift), domain model | Riverpod state, widget |
| `data/repositories` | datasource/DAO, domain, Failure | Drift langsung, widget |
| `application/services` | repository, domain | Riverpod state, widget |
| `presentation/states` | Riverpod, service via DI | Drift, parsing |
| `presentation/controllers` | Riverpod (Ref), service | Drift, parsing |
| `presentation/screens+widgets` | Widget, ref.watch | Drift, parsing, logic |

### Lapisan per feature

Tidak semua feature butuh 4 lapisan. Kondisi nyatanya:

| Feature | `data` | `domain` | `application` | `presentation` |
|---|:---:|:---:|:---:|:---:|
| `transactions`, `categories`, `salary_period`, `chart`, `dashboard`, `auth`, `accounts`, `budgets` | ✓ | ✓ | ✓ | ✓ |
| `backup` | ✓ | — | ✓ | ✓ |
| `settings` | — | — | — | ✓ |

Empat penyimpangan berikut **disengaja** — jangan "dirapikan" tanpa alasan kuat:

- **`backup` tanpa `domain/`.** `backup_serialization.dart` men-serialize row class Drift secara langsung, karena backup adalah snapshot database, bukan entity bisnis. Alasan yang sama membuatnya berada di root `data/`, bukan di `datasources/`.
- **`backup/application/auto_backup_coordinator.dart`** di root `application/`, bukan `services/` — dia scheduler (debounce timer + dirty flag), bukan business service.
- **`settings` presentation-only.** `settings_screen.dart` kini hub ringkas (kartu `DATA`, `ENTRY`, `BACKUP`, `SECURITY`; `ENTRY` berisi baris `Add transaction` yang memilih mode entri milik `transactions`) yang menautkan ke sub-view lewat rute `/settings/salary-periods`, `/settings/categories`, `/settings/accounts` (`settingsChildRoutes` di `app_router.dart`). Rute ini tingkat atas di luar shell, jadi bar perintah dan grid tidak tampil di sub-view; hub membukanya dengan `push` sehingga tombol kembali mengembalikan ke hub. Sub-view tinggal di feature masing-masing (`salary_period/.../salary_periods_screen.dart`, `categories/.../categories_screen.dart`, `accounts/.../accounts_screen.dart`) dan memakai `AppSubViewScaffold`. Settings hanya punya fungsi ringkasan murni (`states/settings_summary.dart`), tanpa provider sendiri.
- **`auth` memegang pengaturan auto-lock.** `AutoLockOption` + fungsi murni `shouldLock` (`domain/models/auto_lock_option.dart`; `off` tidak pernah, `immediately` selalu, selain itu `now - pausedAt >= batas`, `pausedAt` null → tidak). Opsi disimpan lewat `AutoLockService`/`AutoLockRepository` di `CacheStore` (kunci `auto_lock_option`, nilai awal/tak dikenal = `oneMinute`). `AutoLockController` (`presentation/controllers/`) dipanggil `main.dart` hanya pada `paused`/`resumed` (bukan `inactive`): `immediately` mengunci saat paused, lainnya mencatat `pausedAt` (memori) dan menilai saat resumed; mengunci hanya bila `pinControllerProvider == true`. `suspendWhile` (penghitung, dilepas di `finally`) membungkus `backup_controller.connect()` agar login Google tidak mengunci. Baris `Auto-lock` di Settings (tersembunyi tanpa PIN) membuka sheet `docked` pilihan tanpa tombol utama. `nowProvider` = jam yang dapat ditimpa di test.
- **`auth` menaruh widget di `presentation/widgets/`** (sejajar `screens/`), karena `PinScaffold`, `PinPrompt`, dan `PinPad` dipakai bersama oleh Set PIN dan Unlock screen.

---

## Struktur Folder

```
lib/
├── core/
│   ├── cache/
│   │   └── cache_store.dart        ← wrapper shared_preferences (metadata lokal, bukan cache API)
│   ├── database/
│   │   ├── app_database.dart       ← Drift database + DAO registrations (schemaVersion 7: v1→v2 rekening, v2→v3 urutan rekening, v3→v4 budgets, v4→v5 pace budget, v5→v6 rekening tabungan + target tabungan, v6→v7 arsip kategori + pembersihan `category_id`/budget yatim)
│   │   ├── tables.dart             ← definisi tabel: Categories, SalaryPeriods, Transactions, Accounts, Budgets, SavingsTargets
│   │   └── default_categories.dart ← 12 kategori bawaan: 10 expense (termasuk Admin Fee) dan 2 income
│   ├── error/
│   │   └── failure.dart
│   ├── router/
│   │   ├── app_router.dart         ← go_router, `AppShell` (bar + grid), `buildBentoStats`
│   │   └── bento_stats.dart        ← 4 string ringkasan untuk grid (tanpa dependensi feature)
│   ├── theme/
│   │   ├── app_theme.dart          ← AppTheme.dark (ColorScheme dark dari token, font IBMPlexMono)
│   │   ├── app_color.dart          ← palet Deep Obsidian (lihat bagian Theme)
│   │   ├── app_sizing.dart
│   │   ├── app_spacing.dart
│   │   └── app_text_style.dart
│   ├── utils/
│   │   ├── amount_editing_controller.dart ← nilai nominal bertanda untuk AppAmountField
│   │   ├── currency_formatter.dart ← `compact` ("Rp 8 jt") dan `compactBare` (tanpa `Rp`/tanda: `12,5jt`, `4,98jt`, `600k`, `999.600` → `1jt`; dipakai baris ringkasan hero Home)
│   │   ├── thousands_input_formatter.dart ← format ribuan, jaga kursor, batas 12 digit
│   │   └── today_provider.dart     ← `todayProvider` (tanggal hari ini, dapat ditimpa di test); dimuat ulang saat aplikasi dibuka lagi, saat berpindah tab, dan sebelum tombol tambah membaca tanggal awal, agar tengah malam tidak terlewat
│   └── widgets/                    ← komponen bersama dipakai lintas-feature
│       ├── app_card.dart           ← `AppCard`; permukaan datar tanpa border secara default, `bordered: true` hanya untuk kartu di atas permukaan selain kanvas (bottom sheet, dialog, kartu bersarang)
│       ├── app_data_card.dart      ← `AppDataCard` (kartu data + tombol tambah), `AppChipsLoading`, `AppEmptyHint`
│       ├── app_sub_view_scaffold.dart ← kerangka sub-view: top bar 50px (kembali berbingkai 32x32 + judul, tanpa slot aksi) di atas body, slot `fab` kanan bawah (20/24 + inset aman), `fabClearance` 84 untuk ruang bawah daftar
│       ├── app_fab.dart            ← `AppFab`; tombol tambah persegi 48x48 (emas, border `goldDeep`, radius 4, semantik `Add`) untuk slot `fab` sub-view
│       ├── app_helper_text.dart    ← `AppHelperText`; teks bantuan 10px `textMuted` di atas daftar sub-view
│       ├── app_list_section.dart   ← `AppListSection`; label seksi kapital + `trailing` opsional + child
│       ├── app_list_card.dart      ← `AppListCard`; kartu daftar dengan pemisah 1px `surfaceVariant` inset 16/16 + opsi `borderColor`
│       ├── app_segmented_filter.dart ← `AppSegmentedFilter<T>`; filter tersegmentasi 30px (`surfaceVariant`/`primary` saat aktif)
│       ├── app_button.dart         ← 9 varian datar (tanpa bayangan; termasuk `accent` dan `surface` untuk tombol Backup), umpan balik tekan lewat warna
│       ├── app_pressable.dart      ← `AppPressable`; satu-satunya pemakai `InkWell` (dijaga test): isi meredup 0,6 saat ditekan, pulih 120 ms, ketukan cepat tetap terlihat 80 ms, tanpa `onTap` tidak bereaksi. Pakai ini untuk area ketuk baru; tema mematikan percikan dan sorotan Material, `TextButton` meredup lewat temanya, dan `IconButton` lewat `AppTheme.pressStyle` di tombolnya
│       ├── app_toggle.dart         ← toggle on/off (pengganti Switch), area sentuh 44x44
│       ├── app_dither_bar.dart     ← bar progres dither Bayer (tinggi 8; geometri murni `ditherCells`; parameter `marker` 0..1 opsional menambah garis 2 x 12 `textPrimary` dan membuat tinggi 12, dipakai penanda pace budget)
│       ├── app_receipt_dash.dart   ← `AppReceiptDash`; garis putus-putus struk (dash 4, jarak 4, tebal 1, `receiptDash`, key `receipt-dash`), dipakai kartu RECENT Home dan kartu hari History
│       ├── app_brand_mark.dart     ← mark pixel `~$_` 63x33 (`CustomPainter`; geometri murni `brandMarkRects`), dipakai `PinScaffold`
│       ├── app_amount_field.dart ← satu-satunya field input nominal (Rp, 000, toggle tanda)
│       ├── app_numpad.dart       ← `AppNumpad`; numpad gelap murni (tanpa Riverpod): `000`/`k`(x1.000)/`jt`(x1.000.000), `Done` emas, keypad 3x4, hapus mundur, terikat `AmountEditingController` (`appendDigits`, `multiplyBy`, `backspace`; batas `maxDigits`); `replaceOnFirstDigit` membuat digit pertama mengganti nilai lama (utilitas bekerja pada nilai saat ini); angka tanpa akhiran apa adanya
│       ├── app_command_bar.dart  ← bar bawah (prompt tambah transaksi + tombol bento) dan `AppCommandGrid` 2x2 ringkasan tab + Lock app; murni, data lewat `BentoStats`
│       └── …                       ← chip, bottom sheet (`AppBottomSheetFrame`: kartu melayang secara default, varian `docked: true` untuk form Settings: penuh lebar, sudut atas 14, handle, header `[x]` + judul tepat di tengah + `trailing` selebar isinya (min 32x32, tinggi baris 44 agar area ketuk penuh) seperti `AppSheetDeleteAction` atau tautan teks `Manage`; `maxHeightFactor` dan `barrierColor` opsional; isi form lewat `AppSheetFormBody`), color picker, confirm dialog (`showAppConfirm`, `preview` opsional), error view
├── features/
│   ├── accounts/       ← rekening: saldo, transfer, adjust balance
│   ├── auth/           ← PIN lock (local app lock) + Google sign-in (untuk backup)
│   ├── backup/         ← Google Sheets backup/restore + auto-backup
│   ├── budgets/        ← budget per kategori per periode gaji, target tabungan, sisa per hari
│   ├── categories/     ← kategori (arsip atau hapus, `Restore`) + deteksi kategori sistem (`domain/system_category.dart`)
│   ├── chart/          ← layar Chart: header + `ChartRangeDropdown`, hero Net Cashflow (`ChartHero`), `ChartCard` (Line/Bar + inspect strip), `ChartBreakdownCard` (Account/Category); fungsi murni di `application/services/chart_math.dart`
│   ├── dashboard/      ← Home: header `~$ coinsole.log` + `PeriodSelector` terbuka yang membuka sheet docked `Select period` (kartu mode cepat, chip tahun menurun, daftar periode terbaru dulu dengan nominal gaji ringkas, `Manage` → `/settings/salary-periods`; tanpa tombol kunci; Lock App ada di Settings dan grid bento), margin horizontal Home `homeMargin` 22 (lokal di `DashboardScreen`, `AppSpacing.screen` tidak berubah); hero `AllowanceHeroCard` tanpa kartu dengan baris ringkasan `In`/`Out`/`Saved` (periode lewat: lihat **Hasil periode yang sudah lewat**); kartu Accounts, Budget, dan Recent berbentuk panel datar padding 16 dengan judul di dalam kartu (`Accounts · N` + chip rekening huruf kecil bertinta warna rekening saat terlipat, `Budget · N` + `Edit ›` dengan bar `AppDitherBar`, `RECENT` + `History ›` + garis putus-putus struk); baris Recent = `RecentTransactionRow`, judul/subjudul/nominal dibagi dengan `TransactionListItem` lewat fungsi murni `transaction_display.dart` (`transactions/presentation/screens/widgets/`)
│   ├── salary_period/  ← periode gaji + aturan periode aktif terpusat (`domain/active_period.dart`: `periodCovers`, `activePeriodFor`, `periodLengthDays`)
│   ├── settings/
│   └── transactions/   ← transaksi + inti entri baris (`domain/models/line_entry.dart`; mode entri dan sheet form `presentation/screens/widgets/entry/`; `application/services/line_entry_parser.dart` dan `line_entry_resolver.dart` murni, tanpa Flutter/Riverpod/Drift; layar `new entries` di `presentation/screens/capture_screen.dart` + `widgets/capture/`) + scan bukti bayar (`payment_image_reader.dart`, `history_reader.dart`, `history_matcher.dart`, `receipt_rows.dart`, `receipt_values.dart`, `import_line_composer.dart` murni; `payment_image_service.dart`; lihat **Scan bukti bayar**)
└── main.dart
```

Widget di `core/widgets/` dipakai lintas-feature dan memakai awalan `App*` (`AppCard`, `AppButton`, …). Widget yang cuma dipakai satu feature tetap tinggal di `features/<feature>/presentation/screens/widgets/`.

---

## Models

Semua domain model adalah entity murni — tidak ada `fromJson`/`toJson`. DAO memetakan row Drift ke model ini secara langsung.

### TransactionModel
```dart
class TransactionModel {
  final int id;
  final String transactionDate;
  final String transactionType;  // 'income' | 'expense' | 'transfer' | 'adjustment'
  final double amount;           // positif, kecuali 'adjustment' (bertanda)
  final int? categoryId;
  final String? description;
  final String? categoryName;    // hasil join ke categories
  final String? categoryColor;   // hex '#RRGGBB', hasil join ke categories
  final int? accountId;          // rekening; untuk transfer = rekening asal
  final String? accountName;     // hasil join ke accounts
  final int? toAccountId;        // rekening tujuan (hanya transfer)
  final String? toAccountName;   // hasil join ke accounts
  final int? linkedTransactionId; // diisi di baris biaya admin → id transfernya
  final double? feeAmount;       // biaya admin tertaut (hanya di transfer)
  final String? createdAt;
  final String? updatedAt;

  bool get isIncome => transactionType == 'income';
  bool get isExpense => transactionType == 'expense';
  bool get isTransfer => transactionType == 'transfer';
  bool get isAdjustment => transactionType == 'adjustment';
  bool get isAdminFee => linkedTransactionId != null;
}
```

### TransactionFilter
```dart
class TransactionFilter {
  final int? salaryPeriodId;   // prioritas tertinggi — mengabaikan `filter`
  final String? filter;        // 'week' | 'month' | 'year' | 'custom'
  final String? startDate;     // 'YYYY-MM-DD', wajib jika filter == 'custom'
  final String? endDate;       // 'YYYY-MM-DD', wajib jika filter == 'custom'
  final String? transactionType; // 'income' | 'expense' | 'transfer' | 'adjustment'
  final int? categoryId;
  final int? accountId;        // cocok bila rekening asal ATAU tujuan = id ini
  final int page;
  final int limit;

  const TransactionFilter({
    this.salaryPeriodId,
    this.filter,
    this.startDate,
    this.endDate,
    this.transactionType,
    this.categoryId,
    this.accountId,
    this.page = 1,
    this.limit = 20,
  });
}
```

### AccountModel
```dart
class AccountModel {
  final int id;
  final String name;
  final String? color;          // hex '#RRGGBB'
  final double openingBalance;  // saldo saat rekening dibuat
  final bool isArchived;        // diarsipkan bila dihapus tapi masih punya transaksi
  final bool isSavings;         // rekening tabungan; transfer, pemasukan, dan pengeluaran di rekening ini dihitung sebagai tabungan periode
}
// Urutan tampil = kolom `sort_order` di tabel accounts (lalu id); diatur lewat drag di Settings.
```

### AccountBalance
```dart
class AccountBalance {
  final AccountModel account;
  final double balance;  // opening + income − expense − transfer keluar + transfer masuk + adjustment (sampai `until` bila diberikan)
}
```

### AccountExpense (chart — pengeluaran per rekening)
```dart
class AccountExpense {
  final int? accountId;  // null = transaksi sebelum fitur rekening ("No account")
  final String name;
  final String? colorHex;
  final double total;
  final double percentage;

  bool get hasAccount => accountId != null;
}
```

### CategoryModel
```dart
class CategoryModel {
  final int id;
  final String name;
  final String? color;
  final String type;  // 'income' | 'expense'
  final bool isArchived;  // diarsipkan bila dihapus tapi masih dipakai transaksi

  const CategoryModel({
    required this.id,
    required this.name,
    this.color,
    required this.type,
    this.isArchived = false,
  });

  bool get isIncome => type == 'income';
  bool get isExpense => type == 'expense';
}
```

### SalaryPeriodModel
```dart
class SalaryPeriodModel {
  final int id;
  final String name;
  final String startDate;
  final String endDate;
  final double? salaryAmount;

  const SalaryPeriodModel({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    this.salaryAmount,
  });
}
```

### BudgetModel
```dart
class BudgetModel {
  final int periodId;
  final int categoryId;
  final double amount;  // > 0; kategori tanpa budget tidak punya baris
  final BudgetPace pace; // penanda pace di bar: none | weekly | daily

  const BudgetModel({
    required this.periodId,
    required this.categoryId,
    required this.amount,
    this.pace = BudgetPace.none,
  });
}
```

### DailyAllowance (hero card Home — sisa per hari)
```dart
class DailyAllowance {
  final AllowanceMode mode;      // current | past | upcoming | noPeriod | allPeriods
  final double basis;            // max(salaryAmount, income periode)
  final double income;
  final double spent;            // expense periode
  final double remaining;        // basis − savings − spent
  final int daysLeft;            // hari ini sampai akhir periode, termasuk keduanya
  final int totalDays;
  final int dayIndex;
  final double? perDay;          // null bila remaining minus, atau mode tanpa angka per hari; mode past = rata-rata expense per hari
  final double savingsTarget;    // target tabungan periode (0 = tidak ada)
  final double savedNet;         // aliran bersih ke rekening tabungan dalam periode (transfer +/-, income +, expense -)

  double get savings => max(savingsTarget, savedNet, 0);
  bool get isOver => remaining < 0;
  bool get hasNoMoney;           // current/past/upcoming dengan basis <= 0
}
// Target tabungan disimpan per periode (tabel SavingsTargets, satu baris per periode) dan disalin
// ke periode baru bersama budget; di domain hanya berupa double, tidak ada model sendiri.
```

### TransactionSummary (dashboard)
```dart
class TransactionSummary {
  final double totalIncome;
  final double totalExpense;
  final double balance;
  final int transactionCount;

  const TransactionSummary({
    required this.totalIncome,
    required this.totalExpense,
    required this.balance,
    required this.transactionCount,
  });
}
```

### CategorySummary (dashboard — breakdown per kategori)
```dart
class CategorySummary {
  final int categoryId;
  final String name;
  final String? colorHex;
  final String type;      // 'income' | 'expense'
  final double total;
  final double percentage; // dari total per-type
  final int count;

  const CategorySummary({
    required this.categoryId,
    required this.name,
    required this.colorHex,
    required this.type,
    required this.total,
    required this.percentage,
    required this.count,
  });
}
```

### ChartData
```dart
class ChartData {
  final List<String> labels;     // 'Mon'..'Sun' (week), 'W1'.. (month/period), 'Jan'..'Dec' (year)
  final List<String> captions;   // keterangan bucket untuk inspect strip: 'Thu, 18 Dec', '2–8 Dec', 'Nov 2026'
  final List<ChartBucketRange> ranges; // (start, end) tiap bucket
  final List<double> income;
  final List<double> expense;

  bool get isEmpty => labels.isEmpty;
  bool get hasActivity => totalIncome > 0 || totalExpense > 0;
  double get maxValue => [...income, ...expense].fold(0.0, (a, b) => a > b ? a : b);
  double get net => totalIncome - totalExpense;
}
```

### CategoryExpense (chart — pengeluaran per kategori)
```dart
class CategoryExpense {
  final int? categoryId;  // null = pengeluaran tanpa kategori ("No category")
  final String name;
  final String? colorHex;
  final double total;
  final double percentage;

  bool get hasCategory => categoryId != null;
}
```

---

## Pola Kode

### DAO (data/datasources/) — query Drift langsung
```dart
// features/categories/data/datasources/category_dao.dart
class CategoryDao {
  CategoryDao(this._db);

  final AppDatabase _db;

  Future<List<CategoryModel>> getAll() async {
    final rows = await _db.select(_db.categories).get();
    return rows.map(_toModel).toList();
  }

  Future<CategoryModel> create({required String name, required String color, required String type}) async {
    final id = await _db.into(_db.categories).insert(
          CategoriesCompanion.insert(name: name, color: Value(color), type: type),
        );
    return CategoryModel(id: id, name: name, color: color, type: type);
  }

  CategoryModel _toModel(Category row) => CategoryModel(
        id: row.id,
        name: row.name,
        color: row.color,
        type: row.type,
        isArchived: row.isArchived,
      );
}

final categoryDaoProvider = Provider<CategoryDao>(
  (ref) => CategoryDao(ref.watch(appDatabaseProvider)),
);
```

### Repository — pass-through tipis ke DAO, tanpa mapping DTO
```dart
// features/transactions/data/repositories/transaction_repository.dart
class TransactionRepository {
  TransactionRepository(this._dao);

  final TransactionDao _dao;

  Future<List<TransactionModel>> getAll(TransactionFilter filter) => _dao.getAll(filter);

  Future<TransactionModel> create(TransactionModel transaction) => _dao.create(transaction);
}

final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => TransactionRepository(ref.watch(transactionDaoProvider)),
);
```

### Provider (presentation/states/)
```dart
// features/transactions/presentation/states/transaction_state.dart
final transactionFilterProvider = StateProvider<TransactionFilter>(
  (ref) => const TransactionFilter(),
);

// Data — otomatis refetch saat filter berubah
final transactionsProvider = FutureProvider<List<TransactionModel>>((ref) {
  final filter = ref.watch(transactionFilterProvider);
  return ref.watch(transactionServiceProvider).list(filter); // lewat service
});
```

### Screen
```dart
// features/transactions/presentation/screens/transaction_screen.dart
class TransactionScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncData = ref.watch(transactionsProvider);
    return asyncData.when(
      loading: () => const CircularProgressIndicator(),
      error: (e, _) => Text('Error: $e'),
      data: (transactions) => TransactionList(transactions: transactions),
    );
  }
}
```

### Write via controller (presentation/controllers/)
```dart
// Panggil controller untuk mutasi; controller invalidate state setelahnya
await ref.read(transactionControllerProvider).delete(tx.id);

// Ganti filter — provider refetch otomatis
ref.read(transactionFilterProvider.notifier).state = TransactionFilter(
  salaryPeriodId: selectedPeriod.id,
);
```

---

## Theme — Deep Obsidian

Semua warna ada di `AppColors` (`core/theme/app_color.dart`), bukan top-level constant. Tema satu-satunya adalah `AppTheme.dark` (dipakai `main.dart`).

```dart
// Kanvas & permukaan
AppColors.background     // 0xFF0E0E0F
AppColors.surface        // 0xFF171719 — kartu
AppColors.surfaceVariant // 0xFF222225
AppColors.border         // 0xFF2C2C30 — garis 1px kartu, tombol, divider
// Teks (kontras >= 4,5:1 terhadap background dan surface, dijaga test)
AppColors.textPrimary    // 0xFFF0ECE4
AppColors.textSecondary  // 0xFFB0A898
AppColors.textMuted      // 0xFF968C82
// Aksen & semantik
AppColors.primary        // 0xFFFFD65A — emas
AppColors.textDark       // 0xFF0E0E0F — tinta di atas emas
AppColors.income         // 0xFF2EA043
AppColors.expense        // 0xFFF06464
// Token pendukung
AppColors.keyboardTray   // 0xFF09090A
AppColors.dotTrack       // 0xFF34343A — titik jalur AppDitherBar
AppColors.receiptDash    // 0xFF5C5652
AppColors.goldBorder     // 0xFF4A4024
AppColors.goldBadge      // 0xFF332B14 — latar badge ACTIVE
AppColors.goldFrame      // 0xFF937D3C — bingkai panel grid bento
AppColors.goldDeep       // 0xFFB8922A — border `AppFab`
AppColors.liftedRow       // 0xFF1E1E22 — latar baris History yang terangkat saat digeser
AppColors.heatEmpty       // 0xFF1F1F23 — level 0 heatmap History
AppColors.incomeLow      // 0xFF164A2C
AppColors.expenseMid     // 0xFFC94145
AppColors.dangerBg       // 0xFF2A1315
AppColors.dangerBorder   // 0xFFC84E50
AppColors.other          // 0xFF8C8C7B — fallback fromHex
```

Warna kategori dan rekening datang dari data (kolom `color` di tabel), bukan konstanta; tidak ada konstanta warna per kategori.

**Font dibundel.** IBM Plex Mono (Regular 400, Medium 500, SemiBold 600, Bold 700) ada di `assets/fonts/` beserta lisensi OFL, dideklarasikan sebagai keluarga `IBMPlexMono` di `pubspec.yaml` dan dipasang lewat `ThemeData(fontFamily: ...)`. Tidak ada unduhan font saat runtime dan tidak ada paket font pihak ketiga (app jalan offline sejak instalasi pertama).

**Tipografi.** Gaya teks baru di `AppTextStyles` (`hero`, `net`, `brand`, `screenTitle`, `dialogTitle`, `bodyPrimary`, `bodyStrong`, `bodySecondary`, `meta`, `micro`, semuanya berangka tabular) bersifat *tambahan*; gaya lama (`bodyNormal`, `overlineSm`, dan seterusnya) tidak diubah dan dimigrasikan layar demi layar. Radius ada di `AppSizing` (`radiusPixel` 1, `radiusCard` 2, `radiusControl` 4, `radiusModal` 8).

Parse hex string (kolom `color` dari tabel `categories`) ke `Color`:
```dart
AppColors.fromHex(category.color); // null/invalid → fallback ke AppColors.other
```

---

## Data Awal dan Periode Tanpa Uang

`AppDatabase.seedFirstRunData(today)` mengisi data awal dalam satu transaksi **hanya bila tabel kategori kosong** (penanda data baru, karena `Admin Fee` tidak bisa dihapus): kategori bawaan, rekening `Cash` (`#7D9B76`) dan `Bank` (`#4A7C8C`) bersaldo nol, serta periode tanggal 1 sampai akhir bulan `today` bernama `MMM yyyy` (`en_US`) tanpa gaji. Dipanggil `main.dart` dan `wipeAllData` (reset PIN), sehingga pembaruan aplikasi tidak menambah apa pun pada data lama. `seedDefaultCategoriesIfEmpty` hanya bagian kategorinya. Setelah reset PIN, `PinController.resetForgottenPin` mengembalikan `selectedPeriodProvider` ke `AutoPeriod` dan, setelah daftar periode baru termuat, meng-invalidate `chartFilterProvider`; `rangeFilterProvider` kembali ke `Day` hari ini (ID periode dipakai ulang, jadi rentang lama tidak boleh tertinggal).

**Periode tanpa uang** (`DailyAllowance.hasNoMoney`) adalah aturan tampilan; `calculateAllowance` tidak berubah. `AllowanceHeroCard` menampilkan `Spending this period`, total expense periode (ikut samaran), dan tautan `Set salary ›` (`push` ke `/settings/salary-periods`), tanpa angka per hari, sisa, atau warna peringatan; `Day x / y`, bar hari, baris `In`/`Out`/`Saved`, dan tombol mata tetap. `buildBentoStats` menampilkan angka Home `--`.

**Hasil periode yang sudah lewat** (mode `past` dengan basis). Rumusnya sama dengan periode berjalan: target tabungan tetap disisihkan, jadi target yang tidak terpenuhi terbaca sebagai lebih (keputusan pengguna). Hero berjudul `Period result` dengan `Ended` di kanan: `Rp X left` atau `Over by Rp X` (merah), `Spent Rp A of Rp B` dengan B = basis - `savings` (minimal 0, sehingga selisihnya sama dengan angka utama), lalu `Avg Rp C / day · N days`. Saat disamarkan semua nominalnya ikut tertutup dan nominal utama selalu `Rp ****** left` tanpa merah. `endedPeriodProvider` (`dashboard_state.dart`) = periode Home bila sudah lewat; dipakai `AccountsCard(until:)` dan `History ›` (membuka History dengan rentang periode itu). `AccountsCard(until:)` menampilkan saldo di akhir tanggal itu, inklusif, dengan penanda `at 25 Dec`: `accountBalancesUntilProvider(tanggal)` → `AccountDao.getBalances(until:)`. Provider itu menunggu `accountBalancesProvider`, jadi cukup meng-invalidate yang terakhir; selama dimuat nominalnya tertutup agar saldo hari ini tidak terbaca sebagai saldo tanggal itu. Detail rekening tetap saldo saat ini.

---

## Arsip Kategori

`CategoryService.remove(id)` mengarsipkan kategori yang dipakai minimal satu transaksi (`categories.is_archived`) dan menghapus permanen yang belum pernah dipakai beserta budget-nya; hasilnya `CategoryRemoval.archived`/`deleted`. ID kategori bisa dipakai ulang, jadi referensi ke kategori yang tidak ada dikosongkan di migrasi 7 dan di akhir `AppDatabase.replaceAll` (restore). Membuat atau mengganti nama menjadi nama kategori arsip ditolak (`Failure`). Arsip tidak menghapus budget periode mana pun.

`categoriesProvider` **memuat semua kategori, termasuk arsip**: Home, Chart, budget progress, dan baris transaksi butuh nama dan warnanya. Titik pilihan memakai `activeCategoriesProvider` (`expense/incomeCategoriesProvider` turun darinya) atau menyaring `isArchived` sendiri: capture (`CaptureController`), `TransactionDao.suggestCategoryIds` (di SQL), daftar kategori sheet edit, form budget (aktif + yang sudah ber-budget di periode itu, karena simpan mengganti seluruh budget), `copyFromPreviousPeriod`, ringkasan Settings, dan layar Categories (bagian `ARCHIVED · n` dengan `Restore`). Pemilih kategori baru wajib ikut menyaring arsip. Backup menyimpan `is_archived` sebagai kolom terakhir tab `Categories` (backup lama terbaca aktif).

---

## Filter Transaksi & Summary

`TransactionDao`, `SummaryDao`, dan `ChartDao` menerima filter yang sama lewat `TransactionFilter`:

| Field | Nilai | Keterangan |
|---|---|---|
| `salaryPeriodId` | `int?` | Prioritas tertinggi — mengabaikan `filter` |
| `filter` | `week` \| `month` \| `year` \| `custom` | |
| `startDate` / `endDate` | `YYYY-MM-DD` | Wajib jika `filter == 'custom'` |
| `transactionType` | `income` \| `expense` \| `transfer` \| `adjustment` | |
| `categoryId` | `int?` | Filter transaksi per kategori |
| `accountId` | `int?` | Cocok bila rekening asal **atau** tujuan = id ini |

`transactionType` punya 4 nilai: `income`, `expense`, `transfer` (`account_id` = asal, `to_account_id` = tujuan), dan `adjustment` (amount bertanda, dari Adjust balance). Summary, chart, dan breakdown kategori hanya menghitung `income`/`expense`. Biaya admin transfer = baris `expense` kategori Admin Fee dengan `linked_transaction_id` ke transfernya; dibuat, diubah, dan dihapus bersama transfer di `TransactionDao`.

**Tabungan.** Summary tetap tidak menghitung transfer; sisa per hari menghitungnya lewat `SavingsDao.netSavings(start, end)`: transfer dari rekening non-tabungan ke rekening tabungan ditambah pemasukan langsung ke rekening tabungan, dikurangi transfer dari rekening tabungan ke rekening non-tabungan dan pengeluaran langsung dari rekening tabungan, dalam rentang tanggal periode. Transfer antar dua rekening tabungan, antar dua rekening biasa, dan `adjustment` tidak dihitung; penanda `accounts.is_savings` dibaca saat query berjalan (menandai rekening belakangan ikut mengubah periode lama). Pengeluaran langsung dari rekening tabungan tetap dihitung sebagai `expense` di summary. `allowance_calculator.dart` mengurangkan `max(target, savedNet, 0)` dari basis sebelum dibagi sisa hari, jadi target berperan sebagai lantai: mengambil atau membelanjakan tabungan hanya menambah sisa selama `savedNet` masih di atas target.

**Entri baris (inti tanpa tampilan).** Satu baris teks = satu transaksi. `LineEntryParser` (+ `parseAmount`, `buildAccountAliases`) membaca baris menjadi `ParsedLine` tertutup (`BlankLine`, `DateLine`, `EntryLine`, `TransferLine`) beserta `LineIssue`; `LineEntryResolver` menentukan tanggal blok, rekening bawaan, saran kategori, status baris, hitungan siap/perlu diperbaiki, dan net sesi (`ResolvedSession`). Saran kategori diturunkan dari riwayat transaksi lewat `TransactionDao.suggestCategoryIds` (transaksi non-biaya-admin terbaru dengan deskripsi dan jenis sama; kunci `suggestionKey`), rekening bawaan lewat `latestNonTransferAccountId`; **tidak ada tabel baru untuk entri baris**. Simpan batch atomik lewat `TransactionDao.createBatch` → `TransactionService.saveEntries` → `TransactionsController.saveEntries(ResolvedSession)` (`LineSaveResult`; `markDirty` sekali per sesi).

Catatan: kalau `salaryPeriodId` tidak match periode manapun, `TransactionDao`/`SummaryDao` fallback ke *unfiltered*, sedangkan `ChartDao` fallback ke bulan berjalan — perilaku ini masih divergen antar DAO, belum disamakan.

**Mode entri.** `EntryMode` (`domain/models/entry_mode.dart`: `terminal` bawaan, `form`; nilai tak dikenal = `terminal`) disimpan lewat `EntryModeService`/`EntryModeRepository` di `CacheStore` (kunci `entry_mode`, tidak ikut backup); `entryModeProvider` (`presentation/controllers/entry_mode_controller.dart`). `AppShell._onAdd` membuka `/capture` pada `terminal` atau `EntryFormSheet` pada `form`, dengan tanggal awal yang sama.

**Sheet `New entry` (`EntryFormSheet`, `presentation/screens/widgets/entry/`).** Sheet `docked` berbasis ketukan untuk transaksi baru: filter jenis (`Transfer` hanya bila >= 2 rekening aktif), nominal dengan `AppNumpad` (terbuka saat dibuka), keterangan, `EntryChoiceChip` rekening (bawaan `lastUsedAccountIdProvider(false)`) dan kategori aktif tanpa `Admin Fee`, biaya admin, tanggal. `Save` menutup sheet + snackbar `Transaction saved`; `Save & add more` mempertahankan jenis/rekening/tanggal dan menampilkan `N saved` di dalam sheet (galat juga di dalam sheet). Geser-tutup mati; menutup dengan nominal, keterangan, kategori, atau biaya admin meminta konfirmasi. Pilihan jenis, chip, dan baris tanggal memberi `HapticFeedback.lightImpact()` (tombol `AppNumpad` juga, termasuk di sheet edit). `AmountEditor`, `DescriptionEditor`, dan `LedgerRow` di folder yang sama dipakai bersama sheet edit (`TransactionFormSheet`).

**Layar `new entries` (capture).** Rute tingkat atas `AppRoutes.capture` (`/capture`, di luar shell: tanpa bar perintah/grid); `extra` = `CaptureArgs`, atau `DateTime?` tanggal awal, null → `rangeFilterProvider.defaultEntryDate`. Pada mode entri `terminal`, prompt `add transaction...` (`AppShell._onAdd`) membukanya dengan `context.push`; `TransactionFormSheet` kini hanya untuk edit (`existing` wajib; `show` mengembalikan `TransactionFormResult?` = `saved`/`deleted`, History menampilkan snackbar `Transaction deleted`): sheet `docked` (`Edit entry`/`Edit transfer`, ikon hapus di header dengan konfirmasi), hero nominal terbuka + keterangan, kartu ledger (entri: Type/Account/Category/Date; transfer: From/To/Admin fee/Date) dengan pemilih memakai `CapturePickerList` di sheet docked bertumpuk, dan penyuntingan langsung nominal/biaya admin (`AppNumpad`, kursor blok, `×`, ledger meredup) serta keterangan (keyboard sistem + `Done`). Tidak ada tombol cepat nominal maupun saran nominal; `frequentAmountsProvider` dihapus (service/DAO `frequentAmounts` tetap).

*Teks adalah satu-satunya sumber kebenaran.* `CaptureLine` hanya `{id, text}`; tidak ada rekening/kategori tersembunyi di luar teks dan tidak ada kata yang pernah dihapus atau dipindah oleh sistem. `LineEntryParser.parse(..., categories: buildCategoryAliases(...))` mengenali rekening dan kategori dari teks (kategori = kecocokan paling kanan yang bukan kata pertama, bukan kata rekening, jenis cocok, tanpa Admin Fee) dan mengekspos `EntryLine.categoryId` serta `ParsedLine.highlights` (`LineHighlight{start,end,kind,id}` terhadap teks asli; asal/tujuan transfer ikut). Field menyorot kata dikenali dengan warna rekening/kategori di tempatnya (`_GuardedController.buildTextSpan`, warna lewat `readableOn` ≥ 4,5:1 terhadap latar editor; nominal netral). `CaptureController` (`captureControllerProvider(startDate)`) menyimpan `CaptureState` (`lines`, `session`, saran riwayat ber-cache, banner, `hadPartialSave`); tiap perubahan menjalankan `_recompute`: parse tiap `text` → saran asinkron → `LineEntryResolver` dengan `ResolveContext(autoDefaults: false)` (bawaan `true` menjaga perilaku 4A): rekening hanya dari kata yang diketik (`needs account`), kategori hanya dari kata yang diketik (`pick cat`, walau ada saran riwayat).

*Tombol pilihan menulis teks.* `CapturePickerButtons` di baris 1 extra-keys (kiri `SAVE` berlebar tetap 104; dibangun `buildPickerButtons`): entri = rekening + kategori, transfer = asal + tujuan, baris kosong dan baris tanggal nonaktif. Tombol terbagi: label = kata dikenali di baris (solid berwarna) atau saran dari `CaptureController.suggestionsFor` (redup bergaris putus; rekening: baris entri sebelumnya, lalu rekening terakhir, lalu pertama; kategori: riwayat) atau petunjuk. Ketuk label tanpa kata dikenali dan ada saran = tulis nama saran; `▾` (area 36) atau tekan tahan = daftar lengkap (`CapturePopover` di-anchor ke bar, membuka ke atas; `CapturePickerList`, penanda `suggested`, catatan kaki); label saat sudah ada kata atau tanpa saran = daftar lengkap. `CaptureController.pick` memakai fungsi murni `applyPick` (ganti kata sejenis yang dikenali, atau sisipkan di kursor dengan spasi rapi; tujuan transfer disisipkan setelah `>`). Status `pick cat` dapat diketuk (`focusLine` + daftar kategori). `applyToken` + `CaptureToken` (`+ - > adm k jt`) murni; `+date`, `TAB`, `⌫` aksi controller (⌫ menghapus karakter; pada teks kosong menghapus baris). Baris 2 extra-keys: sembilan tombol `+ - +date > adm k jt TAB ⌫`; `adm` hanya aktif di baris yang terbaca transfer.

*Field.* Multi-baris yang membungkus (`maxLines: null`, `keyboardType: text`, `textInputAction: next` sehingga Return tetap `onSubmitted` = entri baru; baris tanggal `maxLines: 1`); status di kanan sejajar baris visual pertama. Karakter penjaga spasi biasa (`captureGuard`) di depan field, dirender nol-lebar, agar Backspace di baris kosong terdeteksi di keyboard sentuh (diverifikasi manual di iOS). Teks contoh `kopi 18k gopay` hanya di baris pertama sesi kosong. *Tempel dan petunjuk.* `CapturePasteFormatter` meloloskan tempelan (pertambahan >1 karakter berisi baris baru; Enter keyboard tetap `onSubmitted`) ke `CaptureController.paste`, yang memakai fungsi murni `splitPaste` (`application/services/capture_paste.dart`: normalisasi `\r\n`/`\r`, tab → spasi, baris kosong dibuang, maks 300 baris) dan menyisipkan satu `CaptureLine` per baris dengan fokus di baris terakhir. `captureHintFor` (`application/services/capture_hint.dart`) menurunkan satu baris petunjuk redup di bawah baris berfokus (`needs account`, `pick cat`, atau baris hanya berisi nama rekening).

*Simpan dan preview.* `save()` → `CaptureSaveOutcome`: semua tersimpan → pop + snackbar; sebagian → hanya baris bermasalah beserta judul tanggalnya + banner `✓ N saved · M left to fix`; gagal → isi tidak berubah. Tutup dengan baris terhitung → dialog `Close without saving?` (`PopScope`). Preview struk: baris per entri/transfer bernominal, biaya admin transfer siap sebagai baris sendiri di bawah transfernya (tidak menambah hitungan header/`OK`/`!FIX`), baris tanpa rekening `! NEEDS ACCOUNT`. `CapturePopover`/`CapturePickerList` bersifat umum dan dipakai ulang oleh `capture-assist`.

`CaptureExtraKeys` menambahkan `MediaQuery.padding.bottom` di dalam bar-nya (0 saat keyboard terbuka), sehingga tombol selalu di atas navigasi sistem dan latarnya sampai tepi layar.

*Preview mengalah pada area ketik.* `CaptureScreen` membungkus preview dan editor dengan `LayoutBuilder`; `CapturePreviewPanel.levelFor` memilih tingkat terbesar yang muat: 3 → 2 → 1 baris (selalu yang terbaru, strip `earlier entries` ikut dihitung) → `titleOnly` (judul + net) → `gone`, sampai area gulir editor setinggi `CaptureEditor.comfortableHeight` (72). Dihitung dari ruang yang ada, bukan ukuran perangkat; bila tinggi panel atau `CaptureEditor` berubah, sesuaikan `levelFor` dan `CaptureEditor.chromeHeight`.

**Scan bukti bayar.** Tombol `Scan receipt` ada di dua tempat: `CaptureScanRow`, baris tetap 44 di dasar kartu `~$ INPUT` (di luar area gulir, tetap tampil saat keyboard terbuka), dan `ScanButton` (ikon berbingkai 32, area ketuk 44) di header `EntryFormSheet`. Alur: pilih gambar → baca di perangkat → sheet `Scan results` → baris teks di `new entries`; tidak ada yang tersimpan sebelum `SAVE`. Gambar dan teks bacaannya tidak pernah masuk database, backup, atau jaringan.

*Pemilih dan OCR.* `GalleryPicker` (maks 10 gambar, Android Photo Picker tanpa izin galeri) mengembalikan salinan sementara; `discard` hanya menghapus file di folder sementara aplikasi beserta folder UUID-nya yang kosong. Bila satu gambar gagal dibuka, paket membatalkan semua pilihan tanpa memberi tahu path yang sudah disalin; `pick` lalu menghapus hanya salinan yang baru muncul sejak sebelum memilih (Android: folder UUID; iOS: berkas `image_picker_*` di `tmp`) dan melempar `Couldn't load one of the images`. `TextRecognizer` memanggil kanal `coinsole/text_recognition` (`MainActivity.kt`, `AppDelegate.swift`) dan menghasilkan `RecognizedLine` berkoordinat 0..1 dari kiri atas. Gambar yang gagal dibaca menjadi `UnreadableImage` tanpa menghentikan gambar lain. *Pemilik salinan* adalah `PaymentImportController`: salinan dipertahankan selama sheet hasil terbuka agar gambarnya dapat dilihat, lalu dihapus oleh `cancel` lewat `ImportSheet.dispose` → `finish(scanId)` (setelah animasi tutup, sehingga gambar tidak berkedip; `scanId` mencegah sheet lama membatalkan scan baru), saat scan baru dimulai, atau saat controller dibuang.

*Aturan baca* (`readPaymentImage`) menghasilkan `ImageReadResult` tertutup: `PaymentRead` (Jago atau app lain), `ReceiptRead` (Alfamart per item), `HistoryRead` (riwayat Jago, lihat di bawah), `UnreadableImage`, `IncompletePayment` (gagal, dibatalkan, tertunda; "berhasil dibatalkan" juga termasuk). Titik dan koma sama-sama ribuan; huruf O menjadi nol di nominal, dan di nama item hanya bila diapit angka dan angka/satuan `ML L G GR KG`; tanggal setelah hari ini dianggap tidak terbaca (dipakai hari ini). Aturan diuji terhadap keluaran asli kedua mesin di `test/fixtures/payment_images/` (data pribadi sudah diganti); fixture baru harus dari keluaran mesin, bukan perkiraan.

*Sheet hasil* (`ImportSheet`, `paymentImportControllerProvider`): rekening per gambar hanya terisi awal untuk Jago bila tepat satu rekening aktif bernama memuat `jago` (`defaultAccountId`), tidak pernah dari rekening terakhir atau metode bayar di struk; `Total only` hanya bila total terbaca; peringatan (`readWarnings`) dan `Possible duplicate` (`findDuplicates`: transaksi tersimpan, sesi, gambar lain) tidak menghalangi penambahan. `suspendWhile` hanya membungkus pemilihan gambar. Menutup sheet saat membaca menghentikan pembacaan. Tiap kartu, termasuk yang gagal, memuat `ImportThumbnail` (44 x 56, `cacheWidth`, semantik `View image`) yang membuka `ImportImageViewer` layar penuh (`InteractiveViewer`, tombol `Close`); berkas yang tidak dapat ditampilkan menjadi kotak pengganti (`import_image_view.dart`).

*Riwayat Jago* (`readJagoHistory`, diperiksa **sebelum** aturan lain karena nama di dalamnya bisa memuat kata status). Tiap transaksi berpegang pada nominal `Rp` rata kanan (tepi > 0,85): keterangan sebaris di kirinya, tanggal dan label jenis di baris tepat di bawahnya. Potongan yang mulai di kiri 0,14 (avatar dan lencananya) dibuang sebelum pengelompokan baris. Yang tidak lengkap dilewati dan menyalakan `hasCutRows` (`Some rows were cut off`), tidak pernah diisi dari baris tetangga. Dianggap riwayat bila ada satu baris lengkap berlabel dikenal (`Belanja`, `Uang keluar`, `Uang masuk`, `Top up`, `Pemasukan`) di bawah judul `Aktivitas`, atau dua tanpa judul. `HistoryFlow` = arah menurut tanda; tanpa tanda = `unknown`, tidak tercentang.

*Kartu riwayat* (`ImportHistoryRows`, `ImportRowSheet`): daftar bercentang; `ImportKind` (expense/income/transfer) dapat diganti di sheet `Edit row`. Jenis awal dari `defaultKind` (`Top up` keluar = transfer bila ada >= 2 rekening aktif). Nominal tanpa tanda tampil apa adanya dengan `Check type` sampai dicentang atau jenisnya dipilih (`HistoryItem.isUndecided`). Pilihan pengguna ada di `ImportImage.choices`; `HistoryChoice.selected` null = mengikuti centang awal, sehingga baris pulih bila gambar yang menandainya dikeluarkan. `PaymentImportState.canAdd` menahan tombol utama selama ada transfer tercentang tanpa kedua rekening. Tanda `Already recorded`/`In another image` dari `markHistoryRows` memakai **hitungan** (`TransactionDao.countsByDate` + sesi), bukan himpunan: satu catatan menandai paling banyak satu baris. Bukti pembayaran yang sama menandai baris riwayatnya, bukan buktinya.

*Menjadi baris.* `composeImportLine` menulis `- keterangan nominal Rekening Kategori` yang terbaca sama lewat `LineEntryParser` (`+` untuk pemasukan; transfer lewat `composeTransferLine` = `Asal > Tujuan nominal`, tanpa keterangan); kategori hanya dari riwayat keterangan berjenis sama. Riwayat tersusun terbaru dulu, jadi barisnya dibalik sebelum masuk sesi. `CaptureController.importEntries` menambahkannya di akhir sesi, terurut tanggal, dengan judul `dd/MM/yyyy`. Rute `/capture` menerima `CaptureArgs{startDate, startScan}`, `DateTime`, atau null; dari mode `form`, tombol scan menutup sheet (dengan konfirmasi bila berisi) lalu membuka `/capture` dengan `startScan: true` tanpa mengubah mode entri.

**Layar History (`TransactionScreen`).** Hanya merakit widget di `transactions/presentation/screens/widgets/history/`; margin horizontal `historyMargin` 22 (lokal, sama dengan Home). Urutan: `HistoryHeader` (judul `History`, ikon cari 34 x 34 berarea ketuk 44 yang berbingkai emas saat pencarian terbuka, `HistoryRangeDropdown`), slot `history-heatmap-slot` berisi `HistoryHeatmapCard` (kosong selama pencarian terbuka), lalu `HistorySearchBar` + `HistoryTypeChips` bila pencarian terbuka, lalu `HistoryNavRow` (`‹ rentang ›` + net) atau `HistorySearchSummary` saat mencari, lalu `HistoryList`. *Rentang:* `rangeFilterProvider` bawaan `Day` hari ini, tanpa menunggu daftar periode. Bila `todayProvider` berganti dan rentang masih hari ini yang lama, rentang pindah ke hari baru; pilihan lain tidak disentuh. Rentang menentukan `defaultEntryDate` (tanggal awal prompt tambah dari tab History), jadi `AppShell._onAdd` me-refresh `todayProvider` sebelum membacanya. `HistoryRangeDropdown` memakai `CapturePopover` (Day, Week, Month, Year, All, Period; `Period` = periode berjalan, selain itu yang terbaru). Label baris navigasi untuk periode gaji adalah rentang tanggal (`25 Nov – 24 Dec`), bukan nama periode; panah Period memakai daftar periode, All tanpa panah. *Total penuh:* net rentang dari `rangeTotalsProvider` (`TransactionDao.getTotals`) dan total tiap kartu hari dari `dayTotalsProvider(dayTotalsKey(dates))` (`getDayTotals`, satu query `GROUP BY`), keduanya hanya `income`/`expense` (transfer dan adjustment tidak dihitung), mengikuti `transactionsRevisionProvider`, tidak bergantung halaman yang termuat. `DayTotals.of` hanya dipakai sebagai cadangan sementara dan untuk ringkasan hasil pencarian. *Pencarian:* `historySearchOpenProvider`, `transactionSearchProvider` (debounce 300 ms), `historyTypeFilterProvider` (`all`/`expense`/`income`/`transfer`); `TransactionsController` memuat seluruh rentang dan menyaring di klien bila ada teks atau chip jenis bukan `all`. Menekan ikon cari saat terbuka menutup bar dan mengosongkan teks dan chip (`toggleHistorySearch`). Membuka pencarian dari `Day` memindahkan rentang ke periode berjalan (Month bila tidak ada); `historySearchDayProvider` mengingat harinya dan menutup pencarian mengembalikannya, kecuali rentang diganti selama mencari. Hasil dalam satu kartu `SEARCH RESULTS · "kata"` dengan tanggal singkat pada judul baris. *Baris dan geser hapus:* `HistoryRow` (titik 6 x 6 warna kategori, nominal bertanda tanpa `Rp`, transfer `→ nominal`), `HistorySwipeRow` (`Dismissible` ke kiri, slot `Delete` 78 x 44 `dangerBg`/`dangerBorder`, baris terangkat `liftedRow`), konfirmasi lewat `confirmHistoryDelete` (`showAppConfirm` dengan `HistoryDeletePreview` mini struk). `history_actions.dart` menjaga perilaku lama: ketuk baris membuka sheet edit, `adjustment` langsung konfirmasi hapus, baris biaya admin membuka transfer induknya.

**Heatmap History (`HistoryHeatmapCard`).** Kartu `SPEND INTENSITY` di slot heatmap: grid 7 baris (Senin sampai Minggu) kali 16 kolom minggu, digambar satu `CustomPaint` (`HeatmapPainter`, gaya label diturunkan dari `DefaultTextStyle` agar memakai IBMPlexMono) dengan ketukan dipetakan lewat `heatmapCellAt` per pitch (kotak + 4), bukan per kotak. Ukuran kotak `heatmapCellSize` = floor((lebar dalam − 22 − 15 x 4) / 16) dibatasi 8..14 (14 di lebar 390, 10 di 320), sehingga 16 kolom selalu terlihat. Aturan murni di `application/services/spend_heatmap.dart`: `heatmapWindow` (Senin 15 minggu sebelum Senin minggu ini, tidak mengikuti rentang), `heatmapLevel` (0 untuk Rp 0; <50% = 1; <100% = 2; sampai 200% = 3; selebihnya 4; rata-rata nol = semua 0), `heatmapAverage` (total expense jendela / jumlah hari belanja, yaitu hari dengan expense > 0; nol bila tidak ada), `heatmapMultiple`, `heatmapMonthLabels`. Data lewat `TransactionDao.getDailyExpense` (expense saja) dan `spendHeatmapProvider` (`todayProvider` + `transactionsRevisionProvider`); hari setelah hari ini tidak digambar. *Day Mode:* mengetuk hari menulis `RangeFilter(unit: day, anchor: tanggal)` ke `rangeFilterProvider` (mekanisme rentang yang sama dengan dropdown `Day`); `HistoryNavRow` memakai `EEE, d MMM yyyy` dan `N tx · -total` dari `dayTotalsProvider` (`DayTotals.count` menghitung semua baris hari itu, termasuk transfer dan biaya admin; total hanya expense), legenda kiri `Avg -450k/spend day` (`Avg 0/spend day` tanpa belanja) dan berganti `-600k · 1.3× avg` (netral), bingkai putih 1,5 pada hari aktif selama masih di jendela, dan daftar kosong menampilkan `No-spend day` (kecuali saat mencari). Keluar dari Day Mode lewat dropdown rentang.

**Layar Chart (`ChartScreen`).** Hanya merakit widget di `chart/presentation/screens/widgets/`; margin horizontal `chartMargin` 22 (lokal, sama dengan Home/History). Urutan: `ChartHeader` (judul `Chart` + `ChartRangeDropdown`: `CapturePopover` Week/Month/Year/Period, chevron berbalik saat terbuka), `ChartHero` (`NET CASHFLOW · <rentang>`, persentase `chartSaveLabel` = `N% saved` hijau / `overspent` merah / tanpa label bila pemasukan nol, net bertanda, `AppReceiptDash`, ledger Income/Expense nominal penuh; panah `‹ ›` periode hanya pada Period, daftar periode terurut), `ChartCard` (legenda `In`/`Out`, `ChartToggle` `Line | Bar` emas, `ChartInspectStrip`, `ChartPlot`), lalu `ChartBreakdownCard` (`ChartToggle` `Account | Category` abu `surfaceVariant`, baris `AppDitherBar` berwarna data, `Rp ` + `compactBare`, persentase satu desimal berformat titik). *Rentang:* `chartFilterProvider` bawaan periode berjalan (`activePeriodFor`) atau bulan bila tidak ada, diterapkan sekali setelah `salaryPeriodProvider` siap dan hanya bila pengguna belum mengubahnya. *Bucket* (`ChartDao`): Week harian, Month dan Period mingguan sejak tanggal awal rentang (`W1`.., bucket terakhir dipotong), Year bulanan; tiap bucket punya `captions` dan `ranges`. *Seleksi:* tooltip bawaan `fl_chart` dimatikan; ketukan/geser horizontal dipetakan ke bucket lewat `chartBucketAt` (slot sama lebar), disimpan di `chartSelectedBucketProvider` (null = `chartInitialBucket`: bucket berisi hari ini, selain itu terakhir; direset saat rentang berganti) dan disorot `ChartHighlightPainter` (garis tipis untuk Line, kotak untuk Bar). Sumbu: `chartAxisTicks` (empat tick kelipatan 1/2/4/5/10 x 10^n, label `compactBare` satu baris), sumbu X menipis lewat `chartLabelEvery`. Rentang tanpa transaksi: hero tetap tampil (agar panah periode tetap bisa dipakai) dan kartu diganti `No data for this range.`; kartu rincian disembunyikan bila tidak ada pengeluaran sama sekali.
