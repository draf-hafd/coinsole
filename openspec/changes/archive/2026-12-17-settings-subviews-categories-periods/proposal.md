# Proposal

## Why

Mockup Settings sudah diperbarui dengan dua frame baru, `Settings / 3. Manage Categories` dan `Settings / 4. Manage Salary Periods` (`07_settings_flow.png`, `screens/settings.spec.md` bagian 3 dan 4). Sub-view Categories dan Salary Periods hasil fase 2B-1 masih memakai `AppDataCard` lama: chip dengan tombol X, tombol `ADD ...` besar di dalam kartu, tanpa filter, tanpa sorotan periode aktif, dan tanpa nominal gaji. Change ini (fase 2B-3) menyamakan kedua layar dengan mockup.

## What Changes

- **Kerangka sub-view bersama:** tombol kompak `+ Add` di kanan top bar (emas, teks gelap, tinggi 30, radius 2), teks bantuan `Tap to edit · swipe left to delete`, label seksi kecil (`EXPENSE · 9`), dan kartu daftar dengan baris dipisah garis inset. Komponen ini nanti dipakai ulang oleh Accounts (2B-2).
- **Categories:**
  - Filter tersegmentasi `All (n) | Expense (n) | Income (n)`.
  - Kartu `EXPENSE · n` dan `INCOME · n`, tiap baris berisi kotak warna 8x8, nama, dan `›`.
  - Kartu `BOTH · n` hanya muncul bila ada isinya, dan hanya di tab All.
  - Ketuk baris untuk mengubah. Geser ke kiri lalu konfirmasi untuk menghapus.
- **Kategori sistem (Admin Fee):**
  - Baris diberi tag redup `system`.
  - Tidak bisa digeser untuk dihapus.
  - Di form edit, nama dan jenisnya terkunci. Warnanya tetap bisa diubah.
- **Salary Periods:**
  - Kartu `ACTIVE PERIOD` berbingkai emas berisi nama, badge `ACTIVE`, rentang tanggal · jumlah hari, dan nominal gaji.
  - Periode lain dikelompokkan per tahun. Header berbentuk `2026 · N past` dengan chevron, dan tahun berjalan terbuka secara default.
  - Tiap baris dua lapis: nama di atas, rentang tanggal di bawah, nominal gaji (atau `—`) dan `›` di kanan.
  - Tahun yang terlipat tampil sebagai kartu satu baris `2025 · 12 periods ▾`.
  - Ketuk untuk mengubah. Geser ke kiri lalu konfirmasi untuk menghapus.
- **Aturan periode aktif dipusatkan:** periode yang rentangnya memuat hari ini; bila beberapa periode memuatnya, yang tanggal mulainya paling akhir. Ringkasan hub Settings dan layar Salary Periods memakai aturan yang sama.
- Tombol X pada chip dan tombol `ADD CATEGORY`/`ADD SALARY PERIOD` di dalam kartu dihapus dari kedua layar.
- **Di luar scope:**
  - Desain ulang Accounts (2B-2).
  - Isi form sheet kategori dan periode, kecuali penguncian kategori sistem.
  - Perubahan skema database.
  - Auto-lock (2C).

## Capabilities

### New Capabilities
- `category-management`: layar pengelolaan kategori: filter per jenis, pengelompokan, tambah, ubah, hapus dengan geser, dan perlindungan kategori sistem.
- `salary-period-management`: layar pengelolaan periode gaji: penentuan dan sorotan periode aktif, pengelompokan per tahun, tambah, ubah, dan hapus dengan geser.

### Modified Capabilities
<!-- Tidak ada: persyaratan `settings-hub` (sub-view bisa tambah/ubah/hapus, ringkasan periode aktif) tetap berlaku apa adanya. -->

## Impact

- **Kode:**
  - `lib/features/categories/presentation/screens/categories_screen.dart`
  - `lib/features/categories/presentation/screens/widgets/category_form_sheet.dart` (kunci kategori sistem)
  - `lib/features/salary_period/presentation/screens/salary_periods_screen.dart`
  - helper periode aktif baru di `lib/features/salary_period/domain/`, dipakai oleh `lib/features/settings/presentation/states/settings_summary.dart`
  - komponen bersama baru di `lib/core/widgets/`
  - `lib/core/database/default_categories.dart` (penanda kategori sistem)
- **Test:**
  - `test/features/settings/sub_view_screens_test.dart` (disesuaikan, karena tombol `ADD ...` diganti `+ Add`)
  - test baru untuk kedua layar, helper periode aktif, dan komponen bersama
- **Ketergantungan:** dikerjakan setelah `visual-alignment-1b-2b` diarsipkan, karena change ini memakai `AppCard` tanpa border default dan pola baris pengaturan dari change tersebut.
- Dependensi paket dan skema database tidak berubah.
