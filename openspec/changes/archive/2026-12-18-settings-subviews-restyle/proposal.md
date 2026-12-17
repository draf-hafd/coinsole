## Why

Handoff desain terbaru mengubah tiga sub-view Settings: tombol `+ Add` kecil di top bar diganti FAB persegi di kanan bawah, enam form tambah/ubah mendapat bottom sheet penuh lebar yang seragam, dan halaman Accounts mendapat daftar baru (saldo, arsip, handle drag). Pemilik produk juga memutuskan sub-view berada di luar shell utama, jadi bar perintah tidak tampil di sana. Layar dan sheet yang sekarang masih mengikuti versi lama.

## What Changes

- Sub-view `Accounts`, `Categories`, dan `Salary Periods` dipindah ke rute tingkat atas, di luar shell: bar perintah dan grid tidak tampil, tombol kembali tetap mengembalikan ke hub.
- Komponen bersama baru: FAB tambah (`AppFab`, persegi 48x48) dan varian sheet `docked` (penuh lebar, sudut atas bulat, header `[x]` + judul + aksi hapus opsional). `AppSubViewScaffold` kehilangan slot aksi kanan, tombol kembalinya berbingkai, dan menyediakan slot FAB beserta ruang bawah 84.
- Accounts: daftar baru (kartu `ACTIVE · N` dengan saldo dan handle, kartu `ARCHIVED · N` dengan `Restore`, petunjuk geser untuk arsip) dan sheet New/Edit account sesuai mockup.
- Categories dan Salary Periods: FAB menggantikan `+ Add`, sheet New/Edit memakai varian `docked` dengan tata letak mockup (tipe 3 arah berwarna, dua kolom tanggal berikon kalender, label jumlah hari).
- `AppAddButton` dihapus karena tidak dipakai lagi.
- Di luar cakupan: palet warna tetap (tidak dipangkas jadi 8 swatch), sheet lain (transaksi, transfer, budget, adjust balance) tetap melayang, Auto-lock fungsional (2C).

## Capabilities

### New Capabilities

### Modified Capabilities
- `settings-hub`: sub-view di luar shell tanpa bar perintah; daftar Accounts baru; sheet New/Edit account.
- `shared-ui`: FAB tambah, kerangka sub-view (tombol kembali berbingkai, tanpa aksi di top bar, ruang bawah untuk FAB), varian sheet form `docked`.
- `category-management`: FAB menggantikan `+ Add`; sheet New/Edit category bergaya mockup.
- `salary-period-management`: FAB menggantikan `+ Add`; sheet New/Edit period bergaya mockup.

## Impact

- `lib/core/router/app_router.dart` (rute sub-view), `lib/core/widgets/` (`app_fab.dart` baru, `app_bottom_sheet.dart`, `app_sub_view_scaffold.dart`, `app_button.dart` bila perlu opsi huruf biasa, `app_add_button.dart` dihapus), `lib/core/theme/app_color.dart` (token border FAB).
- `accounts_screen.dart`, `account_form_sheet.dart`, `categories_screen.dart`, `category_form_sheet.dart`, `salary_periods_screen.dart`, `salary_period_form_sheet.dart`.
- Test: `settings_routes_test`, `settings_screen_test`, `app_add_button_test` (dihapus), serta test layar dan sheet yang terdampak.
- Tidak ada perubahan skema database atau logika domain.
