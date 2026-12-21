# SCREEN SPEC — Settings (`Configuration, Backup & Security` — Phase 3)

- **Project**: `coinsole`
- **Frame Set in FigCraft**: `Settings / 1. Hub (Data + Backup + Security)`, `Settings / 2. Manage Accounts`, `Settings / 3. Manage Categories`, `Settings / 4. Manage Salary Periods`, plus Row 9 Bottom Sheets (`Form / 1. New Account`, `Form / 2. Edit Account`, `Form / 3. New Category`, `Form / 4. Edit Category`, `Form / 5. New Salary Period`, `Form / 6. Edit Salary Period`) (`P1` — Locked)
- **Viewport**: `390×844`
- **Surface Mode**: `Operate`
- **Palette**: **Deep Obsidian** (`#0E0E0F` canvas · `#171719` card surface · `#222225` hairlines · `#2C2C30` subtle border · `#F0ECE4` primary · `#B0A898` secondary · `#968C82` muted · `#FFD65A` active accent · `#2EA043` synced/healthy · `#F06464` danger/reset)
- **Iconography**: `pixelarticons.com` (`Pixel.calendar`, `Pixel.label`, `Pixel.wallet`, `Pixel.clouddone`, `Pixel.lock`, `Pixel.clock`, `Pixel.arrowleft`, `Pixel.plus`, `Pixel.menu`, `Pixel.archive`, `Pixel.chevronright`, `Pixel.chevrondown`, `Pixel.chevronup`, `Pixel.cornerdownleft`) + 4-square Live Mini-Map Bento Menu (kotak **kanan-bawah** menyala kuning `#FFD65A`)
- **Primary User Goal**: Mengelola data master (`Salary Periods`, `Categories`, `Accounts`), memantau & menjalankan backup Google Sheets, serta mengontrol keamanan PIN (`Lock App`, `Auto-lock`, `Reset PIN`) dalam satu hub ringkas tanpa scroll 3 layar penuh tombol kuning besar.

---

## Arsitektur Layar Settings

### 1. `Settings / 1. Hub (Data + Backup + Security)`
1. **Open Top Header (`50px`, sejajar Home, History, & Chart)**
   - Kiri: **`Settings`** (`16px` `#F0ECE4`).
   - Kanan: versi ringkas `v1.2 · offline` (`10px` `#968C82`).
2. **Seksi `DATA` (`#171719`, radius `2px`, 3 baris dipisah hairline `#222225`)**
   - **`Salary Periods`** (`Pixel.calendar`) — sublabel `Dec 2026 active · 12 total` · `›`
   - **`Categories`** (`Pixel.tag`) — sublabel `9 expense · 3 income` · `›`
   - **`Accounts`** (`Pixel.wallet`) — sublabel `5 active · 1 archived` + deretan 5 kotak pixel warna akun `6×6px` · `›`
3. **Seksi `BACKUP` (`#171719`, radius `2px`)**
   - Header terhubung: `Pixel.clouddone` (`#2EA043`) · **`Google Sheets`** (`dimas@gmail.com`) · badge kanan **`Synced · 2m ago`** (`#2EA043`).
   - Baris **`Auto-backup`** dengan toggle pixel (`ON` `#FFD65A`).
   - 2 tombol aksi ringkas sejajar: **`Backup Now`** (`#222225`, teks `#FFD65A`, border `#3A3528`) & **`Restore`** (`#0E0E0F`, teks `#B0A898`, border `#2C2C30`).
   - *(Saat belum terhubung, seluruh kartu ini meramping menjadi 1 baris: `Pixel.cloud` · `Connect Google Sheets` · `›`.)*
4. **Seksi `SECURITY` (`#171719`, radius `2px`, 3 baris hairline `#222225`)**
   - **`Lock App`** (`Pixel.lock` `#FFD65A`) — `Lock immediately` · `›`
   - **`Auto-lock`** (`Pixel.clock` `#B0A898`) — pemilih kanan **`After 1 min ▾`** (`Immediately / 1 min / 5 min / Off`)
   - **`Reset PIN`** (`Pixel.lock` `#F06464`) — `Clear or replace current PIN` · `›`
5. **Single-Bar Bottom Chrome (`46px`)**
   - Prompt `$ ▮ add transaction... [↵]` + **4-Square Bento Menu** dengan **kotak kanan-bawah menyala kuning `#FFD65A`**.

### 2. `Settings / 2. Manage Accounts (Reorder + Archived)`
1. **Sub-View Top Bar (`50px`) & Pixel Square FAB (`48×48px`)**
   - Header bersih hanya `←` (`Pixel.arrowleft`, `32×32`) + **`Accounts`** (`16px` `#F0ECE4`).
   - Tombol tambah memakai **Pixel Square FAB** (`48×48px`, `#FFD65A`, border `#B8922A`, radius `4px`, `Pixel.plus` `20×20` `#0E0E0F`) melayang di pojok kanan bawah (`right: 20, bottom: 24`) — seragam di `Accounts`, `Categories`, & `Salary Periods` (tambahkan bottom padding `84px` pada `ListView` agar item terbawah tidak tertutup).
2. **Helper Bar:** `Drag ≡ to reorder · tap to edit · swipe left to archive` (`10px` `#968C82`).
3. **Kartu `ACTIVE · 5` (`#171719`, tanpa double-border di tiap baris)**
   - 5 baris dipisah hairline `#222225` (`BCA`, `Bank Jago`, `GoPay`, `DANA`, `Cash`): kotak pixel warna `8×8px` + nama akun + saldo saat ini (`#968C82`, `tnum`) + drag handle `Pixel.menu` (`#5C5652`).
4. **Kartu `ARCHIVED · 1` (`#171719`, tenang & tidak mengganggu daftar aktif)**
   - `■ OVO` (redup `55%`, sublabel `Archived · has transactions`) + aksi kanan **`Restore`** (`#FFD65A`).

### 3. `Settings / 3. Manage Categories (Expense + Income)`
1. **Sub-View Top Bar (`50px`) & Pixel Square FAB (`48×48px`)**
   - Header `← Categories` bersih tanpa tombol atas; aksi tambah via **Pixel Square FAB** `#FFD65A` kanan bawah.
2. **Helper Bar & Segmented Filter (`30px`)**
   - Helper: `Tap to edit · swipe left to delete` (`10px` `#968C82`).
   - Filter bar `#171719` (`border #2C2C30`, radius `2px`): **`All (12)`** (aktif `#222225` / teks `#FFD65A`) · `Expense (9)` · `Income (3)`.
3. **Kartu `EXPENSE · 9` (`#171719`, hairline `#222225`)**
   - 9 baris kategori pengeluaran (`Housing`, `Meal`, `Coffee`, `Groceries`, `Transport`, `Shopping`, `Subscription`, `Daily needs`, `Admin Fee` dengan tag halus `system`): kotak pixel warna `8×8px` + nama kategori (`12px` `#F0ECE4`) + `›` (`Pixel.chevronright`).
4. **Kartu `INCOME · 3` (`#171719`, hairline `#222225`)**
   - 3 baris kategori pemasukan (`Salary`, `Freelance`, `Other Income`): kotak pixel warna `8×8px` + nama + `›`.

### 4. `Settings / 4. Manage Salary Periods (Active + Year Groups)`
1. **Sub-View Top Bar (`50px`) & Pixel Square FAB (`48×48px`)**
   - Header `← Salary Periods` bersih tanpa tombol atas; aksi tambah via **Pixel Square FAB** `#FFD65A` kanan bawah.
2. **Helper Bar:** `Tap to edit · swipe left to delete` (`10px` `#968C82`).
3. **Kartu `ACTIVE PERIOD` (`#171719`, border aksen emas halus `1px #4A4024`, radius `2px`)**
   - Baris atas: **`December 2026`** (`13px` Med `#FFD65A`) + badge **`ACTIVE`** (`#332B14` bg, `#FFD65A` text `9px`) · `›`.
   - Baris bawah: `25 Nov – 24 Dec · 30 days` (`10px` `#968C82`) · kanan nominal gaji opsional **`Rp 12.500.000`** (`11px` `#F0ECE4`, `tnum`).
4. **Grup Tahun `2026` (Expanded — default tahun berjalan)**
   - Header tahun: `2026 · 11 past` (kiri `#968C82`) · `▴` (`Pixel.chevronup`).
   - Kartu `#171719` hairline `#222225`: daftar periode 2-lapis (`November 2026` / `25 Oct – 24 Nov` · `Rp 12.500.000 ›`, `October 2026`, `September 2026`, `August 2026`, serta contoh `July 2026` tanpa nominal gaji `— ›`).
5. **Grup Tahun `2025` (Collapsed — default tahun sebelumnya)**
   - Kartu `#171719` satu baris: **`2025`** (`12px` `#B0A898`) · kanan `12 periods` (`10px` `#968C82`) + `▾` (`Pixel.chevrondown`).

---

## Arsitektur Form Bottom Sheets (Row 9 — Add & Edit)
Seluruh 6 form menggunakan pola bottom sheet konsisten dengan `Edit Transaction` (`#0E0E0F`, top radius `14px`, border atas `1.5px #2C2C30`, scrim `68%`, header `[×]` + judul + `Pixel.trash` khusus mode Edit, serta CTA emas penuh `h: 44px` di bawah):

1. **`Form / 1. New Account` & `Form / 2. Edit Account`** (`account_form_sheet.dart`)
   - Field: `NAME` (fokus border `#FFD65A` + kursor pada New; `Bank Jago` pada Edit), `OPENING BALANCE` (`Rp`, mendukung nilai negatif), `COLOR` (8 swatch pixel `30×30px` + hint `auto-matched from name` pada New), dan kartu toggle **`Savings account`** (`Excluded from daily allowance`, `PixelToggle` Off pada New / On pada Edit).
   - CTA: **`Save account`** (New) / **`Save changes`** + **`Pixel.trash`** (Edit).
2. **`Form / 3. New Category` & `Form / 4. Edit Category`** (`category_form_sheet.dart`)
   - Field: `NAME`, `TYPE` (segmented 3 arah: **`Expense`** | **`Income`** | **`Both`**), dan `COLOR` (8 swatch pixel `30×30px`). *(Pada kategori sistem `Admin Fee`, `NAME` & `TYPE` terkunci.)*
   - CTA: **`Save category`** (New) / **`Save changes`** + **`Pixel.trash`** (Edit).
3. **`Form / 5. New Salary Period` & `Form / 6. Edit Salary Period`** (`salary_period_form_sheet.dart`)
   - Field: `NAME`, 2 kolom sejajar **`START DATE`** & **`END DATE`** (masing-masing dengan `Pixel.calendar` + label durasi otomatis `31 days` / `30 days · active`), serta **`SALARY AMOUNT (OPTIONAL)`** (`Rp`).
   - CTA: **`Save period`** (New) / **`Save changes`** + **`Pixel.trash`** (Edit).
