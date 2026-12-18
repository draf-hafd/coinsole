## Why

Fase 3B menyelesaikan Home setelah 3A: kartu Accounts, Budget, dan Recent masih bergaya lama (judul di luar kartu, baris Accounts terlipat hanya berisi total, bar budget datar, daftar RECENT berbentuk daftar transaksi biasa). `02_home_flow.png` meminta panel datar dengan judul di dalam, chip rekening, bar budget berdither dengan penanda pace 12 poin, dan daftar RECENT gaya struk. Kartu Budget juga overflow di layar 320 poin (nominal penuh `Rp x / Rp y` tidak muat), yang ikut teratasi oleh penulisan nominal ringkas.

## What Changes

- Tiga kartu menjadi panel `surface` datar tanpa garis tepi dengan padding 16 dan jarak antarkartu 16; judul kartu pindah ke dalam kartu (`Accounts · 5`, `Budget · 3`, `RECENT`).
- Accounts terlipat: baris judul + total, dan di bawahnya satu baris chip per rekening aktif (nama huruf kecil, latar warna rekening transparan, teks warna rekening). Terbuka: daftar baris berpenanda kotak warna, saldo, dan chevron; chevron judul berbalik.
- Budget: judul `Budget · N` dengan tautan `Edit ›` redup; tiap baris berisi nama, `spent / budget` ringkas tanpa `Rp`, bar dither berwarna kategori, dan persen di kanan; penanda pace putih setinggi 12 poin.
- Recent: judul `RECENT` dan `History ›` redup, garis putus-putus struk, tiga baris dua lapis (`judul · dd/MM` dan `kategori · rekening`) dengan nominal bertanda tanpa `Rp`.
- `AppDitherBar` mendapat parameter penanda opsional (garis 2 x 12 poin) agar bar budget memakai satu komponen yang sama dengan bar hari.
- Perilaku data tidak berubah: urutan budget, aturan pace, status lipat tersimpan, tiga transaksi, kategori OTHER SPENDING, SET BUDGET, tampilan All Periods.

## Capabilities

### New Capabilities
<!-- tidak ada -->

### Modified Capabilities
- `home-dashboard`: menambah requirement bentuk panel kartu, chip dan daftar rekening, baris budget, dan baris RECENT.
- `period-budget`: kartu BUDGET, bar dan penanda pace, tautan edit, kartu ACCOUNTS terlipat, dan RECENT menyesuaikan tampilan baru.
- `shared-ui`: bar dither mendukung penanda opsional.

## Impact

- Kode: `features/accounts/.../accounts_card.dart`, `features/budgets/.../budget_card.dart`, `features/dashboard/.../recent_transactions_card.dart` dan `_RecentTransactionsSection` di `dashboard_screen.dart`, `core/widgets/app_dither_bar.dart`.
- Test: kartu Accounts, Budget, Recent, bar dither, dashboard (termasuk layar 320 poin).
- Tidak ada perubahan skema, perhitungan, atau provider data. `TransactionListItem` yang dipakai History dan Account detail tidak diubah.
