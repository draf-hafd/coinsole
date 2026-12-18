## 1. Bar dither dengan penanda

- [x] 1.1 Tambah parameter `marker` (0..1) pada `AppDitherBar`: tinggi 12 dengan bar 8 di tengah dan garis 2 x 12 `textPrimary` yang dijepit di dalam lebar; tanpa marker geometri lama. Test geometri (tengah, tepi 0 dan 1, tanpa marker).

## 2. Kartu Accounts

- [x] 2.1 Restyle `AccountsCard`: panel datar padding 16 dengan judul `Accounts · N` + total + chevron di dalam kartu; terlipat menampilkan `Wrap` chip (`_AccountChip`: nama huruf kecil, latar warna rekening alpha 0,14, teks warna rekening, tinggi 18, elipsis); rekening arsip tidak tampil. Pertahankan `accountsExpandedProvider`, samaran saldo, dan fallback tanpa rekening.
- [x] 2.2 Terbuka: baris kotak 8 x 8, nama, saldo, chevron kanan, pemisah `surfaceVariant`; chevron judul berbalik; animasi `AppExpandable` tetap; ketuk baris membuka detail rekening. Test kartu (lima chip, urutan, arsip, terbuka/tertutup, samaran, 320 poin).

## 3. Kartu Budget

- [x] 3.1 Restyle `BudgetCard`: judul `Budget · N` + tautan `Edit ›` redup di dalam kartu; baris nama + `compactBare(spent) / compactBare(budget)` + bar `AppDitherBar` (warna kategori, `expense` bila melewati) dengan persen di kanan; `marker` untuk pace dengan aturan tampil yang sama; hapus kotak warna di depan nama; OTHER SPENDING, `Show N more`, SET BUDGET, `Expenses by category` (All Periods), dan baris `Over by Rp ...` tetap. Perbarui test budget (kunci bar/penanda, teks nominal) dan tambah test 320 poin tanpa overflow.

## 4. Kartu Recent

- [x] 4.1 Ekstrak logika judul/subjudul transaksi ke fungsi murni bersama dan pakai di `TransactionListItem` tanpa mengubah perilakunya (test yang ada tetap hijau).
- [x] 4.2 Buat `RecentTransactionRow` (judul `· dd/MM`, subjudul, nominal bertanda tanpa `Rp`, warna per jenis) dan restyle `RecentTransactionsCard`: judul `RECENT` + `History ›` di dalam kartu, garis putus-putus struk, tiga baris; loading/error/kosong tetap. `History ›` membuka tab History. Test baris (deskripsi, tanpa deskripsi, transfer, income, adjustment) dan kartu.

## 5. Penutup

- [x] 5.1 Perbarui `CLAUDE.md` (marker pada `app_dither_bar`, kartu Home bergaya panel, `RecentTransactionRow`).
- [x] 5.2 Jalankan `flutter analyze` dan `flutter test` penuh; bandingkan render Home dengan kolom kiri dan kanan `02_home_flow.png` (kartu Accounts terbuka) dan catat selisih tersisa.
- [x] 5.3 Uji manual pengguna di perangkat: kartu Accounts terlipat/terbuka (chip, samaran, buka detail), kartu Budget (bar, penanda pace, Edit, Show more, All Periods), kartu Recent (tiga baris, History), layar sempit.
