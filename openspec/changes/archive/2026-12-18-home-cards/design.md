## Context

Lihat proposal.md untuk motivasi. Ukuran dari `02_home_flow.png` kolom kiri (skala 1,856 px per poin) dan sampel piksel: permukaan kartu `#171719` (= `AppColors.surface`), padding dalam 16, jarak antarkartu ~16; chip rekening setinggi ~18 poin dengan latar warna rekening beropasitas ~14% di atas permukaan (mis. `#372E20` untuk emas) dan teks warna rekening terang; bar budget memakai warna kategori apa adanya (Meal `#CC7358` sama dengan Food & Drink bawaan); penanda pace 2 x ~12 poin berwarna `#F0ECE4`; panel Recent memakai garis putus-putus struk (`AppColors.receiptDash`) di bawah judul. Kode sekarang: `AccountsCard` (`_SummaryRow` + `AppExpandable`), `BudgetCard` (judul di luar kartu, bar manual 5 poin, nominal penuh `Rp x / Rp y`), `RecentTransactionsCard` memakai `TransactionListItem` yang juga dipakai History dan detail rekening, dan header RECENT/SEE ALL di `_RecentTransactionsSection`. 3A menyediakan `CurrencyFormatter.compactBare`, `AppDitherBar`, dan margin Home 22.

## Goals / Non-Goals

**Goals:**
- Tiga kartu bergaya mockup dengan perilaku data yang sama.
- Satu komponen bar dither untuk bar hari dan bar budget (dengan penanda opsional).
- Kartu Budget tidak overflow di 320 poin.

**Non-Goals:**
- `TransactionListItem` (History, detail rekening) dan layar lain.
- Perubahan perhitungan budget, pace, urutan, atau data.
- Sheet budget, sheet detail kategori, halaman detail rekening.
- Margin global atau `AppCard` secara umum.

## Decisions

1. **Bentuk panel lewat `AppCard` datar yang sudah ada** (default `bordered:false`, `radiusCard`, `surface`) dengan `padding: EdgeInsets.all(16)`. Tidak ada widget kartu baru. Judul masing-masing kartu dipindah ke dalam `Column` kartu.
2. **Chip rekening: widget privat `_AccountChip` di `accounts_card.dart`** dalam `Wrap(spacing: 8, runSpacing: 8)`. Teks = `name.toLowerCase()` dengan elipsis satu baris (`maxWidth` = lebar kartu dalam), latar `color.withValues(alpha: 0.14)` di atas surface, teks `color` rekening (`AppColors.fromHex`, fallback `other`). Nama pendek di mockup (`jago` untuk `Bank Jago`) tidak diturunkan dari data; chip memakai nama lengkap huruf kecil (`bank jago`). Alternatif nama singkat otomatis (kata terakhir) ditolak karena tebakan.
3. **Lipat/buka tetap lewat `accountsExpandedProvider` dan `AppExpandable`.** Chip tampil saat terlipat (`AppExpandable` terbalik: chip di dalam ekspandable yang `expanded: !expanded`) agar animasi tetap; seluruh kartu bagian atas (judul + chip) satu `InkWell`. Baris terbuka: kotak 8 x 8, nama, saldo, `Pixel.chevronright`; pemisah `surfaceVariant` setebal 1.
4. **Judul Accounts:** `Accounts · N` di kiri (`bodySecondary`), total + chevron di kanan; total memakai `AccountAmount` yang sudah mendukung samaran.
5. **`AppDitherBar` mendapat parameter `marker` (double?, 0..1).** Bila ada, widget menjadi `SizedBox(height: 12)` dengan bar 8 di tengah dan `Positioned` garis 2 x 12 `textPrimary`, posisi `left = clamp(marker * width - 1, 0, width - 2)`. Tanpa marker, tinggi dan geometri 8 seperti sekarang. Kunci `budget-bar-$id`, `budget-fill-$id`, `budget-pace-$id` dipertahankan seperlunya di test (diperbarui bila geometri berubah).
6. **Baris budget:** `Row(nama Expanded, spacer, nominal)` di atas `Row(bar Expanded, persen)`. Nominal = `'${compactBare(spent)} / ${compactBare(budget)}'`; baris tanpa budget (OTHER SPENDING) memakai `compactBare(spent)` dan porsi `x,x%` seperti sebelumnya. Kotak 10 x 10 warna kategori di depan nama dihapus karena warna kini ada pada bar. Warna bar: warna kategori, atau `expense` bila melewati budget. Teks `Over by Rp ...` tetap dengan `CurrencyFormatter.format`. Judul `Budget · N`; `period == null` tetap `Expenses by category` (huruf kalimat) tanpa Edit.
7. **Recent: widget baru `RecentTransactionRow` di `features/dashboard/.../widgets/`** (bukan mengubah `TransactionListItem`). Judul/subjudul memakai logika yang sama dengan `TransactionListItem` (deskripsi atau kategori; transfer `asal → tujuan`); judul diberi akhiran `· dd/MM` (`DateFormat('dd/MM')` dari `transactionDate`). Nominal dari `_thousands` (tanpa `Rp`) bertanda: income `+` hijau, expense `-` `textPrimary`, transfer tanpa tanda `textSecondary`, adjustment bertanda `textSecondary`. Logika judul yang sama diekstrak ke fungsi murni kecil agar tidak diduplikasi (kedua widget memanggilnya); `TransactionListItem` tidak berubah perilakunya.
8. **Judul Recent dan garis putus-putus:** `Row(RECENT, History ›)` di dalam kartu, lalu garis putus-putus `CustomPaint` (dash 4, jarak 4, warna `receiptDash`, 1 poin). Header lama di `_RecentTransactionsSection` dipindah ke dalam kartu; status loading/error/kosong tetap seperti sekarang (kartu skeleton, `AppErrorView`, teks kosong).
9. **Aksesibilitas ketuk:** tautan `Edit ›` dan `History ›` tetap memiliki area ketuk minimal 44 tinggi.

## Risks / Trade-offs

- Nama chip huruf kecil penuh (`bank jago`) lebih panjang dari mockup; `Wrap` mencegah overflow tetapi kartu dapat setinggi dua baris untuk daftar rekening panjang.
- Menghapus kotak warna di depan nama kategori memindahkan identitas warna ke bar saja; bar dengan nilai 0 tetap menampilkan jalur sehingga warna tidak terlihat. Diterima (sesuai mockup).
- Warna teks chip memakai warna rekening apa adanya; warna gelap dari picker dapat kurang terbaca di atas latar gelap. Kontras tidak dijamin; bila ada keluhan, tambahkan penerangan warna di perubahan lanjutan.
- Ekstraksi logika judul transaksi menyentuh `TransactionListItem` (hanya mengganti implementasi privat dengan fungsi bersama); test yang ada harus tetap hijau tanpa diubah.
