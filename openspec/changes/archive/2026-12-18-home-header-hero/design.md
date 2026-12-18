## Context

Lihat proposal.md untuk motivasi. Keadaan sekarang: `dashboard_screen.dart` memiliki `_DashboardHeader` (judul `~$ Coinsole` + tombol kunci), `PeriodFilterCard` (kartu `PERIOD` penuh lebar dengan label, rentang, chevron, dan sheet pilihan), lalu `AllowanceHeroCard` di dalam `AppCard`. Hero sudah menangani lima mode (`current`, `past`, `upcoming`, `noPeriod`, `allPeriods`) dan privasi angka lewat `balanceHiddenProvider`; semua perhitungan ada di `DailyAllowance` dan tidak berubah. `AppDitherBar` (tinggi 8, `fraction`, `color`) sudah ada. Ukuran dari `02_home_flow.png` (skala 1,856 px per poin): margin horizontal 22, judul hero dan `Day N / M` di satu baris, nominal 24, bar 8, baris ringkasan satu baris.

## Goals / Non-Goals

**Goals:**
- Header, pemilih periode, hero, dan baris ringkasan sesuai mockup, dengan perilaku mode periode dan privasi tetap.
- Pemformat ringkas tanpa `Rp` yang murni dan teruji.

**Non-Goals:**
- Kartu Accounts, Budget, Recent (fase 3B).
- Mengubah `AppSpacing.screen` atau margin layar lain.
- Mengubah perhitungan `DailyAllowance`, sheet pilihan periode, atau `CurrencyFormatter.compact`.
- Petunjuk `swipe bar` dan angka `% pace` di grid bento (di luar fase ini).

## Decisions

1. **`PeriodFilterCard` diubah menjadi pemilih header, bukan widget baru.** Label, rentang, state `_sheetOpen`, dan `_PeriodPickerSheet` dipakai ulang; hanya pembungkus visualnya yang berganti (tanpa `Container` bergaris, tanpa teks `PERIOD`, rata kanan). Nama kelas diganti `PeriodSelector` dan berkasnya `period_selector.dart` agar tidak menyesatkan; sheet tetap di berkas yang sama. Alternatif (widget baru + sheet dipindah) ditolak karena menggandakan kode tanpa manfaat.
2. **Header menjadi satu `_DashboardHeader` berisi brand + `PeriodSelector`.** Brand memakai `Text` dengan `maxLines: 1` dan `Flexible` agar pemilih periode menang ruang bila sempit; tombol kunci dan parameter `onLock` dihapus, termasuk dari `_OfflineBody`, yang tetap memuat header sehingga pemilih periode tetap bisa dipakai saat gagal memuat.
3. **Margin 22 hanya di Home.** `DashboardScreen` membungkus isinya dengan `Padding(horizontal: 22)` lewat konstanta lokal (`homeMargin`); kartu 3B yang belum diubah ikut di dalam pembungkus itu sehingga selaras. Alternatif mengubah `AppSpacing.screen` ditolak karena memengaruhi layar lain.
4. **Hero tanpa `AppCard`.** `AllowanceHeroCard` mengembalikan `Column` langsung (bukan `SizedBox`+`AppCard`). `_NoPeriod` tetap berbentuk teks + tombol tanpa kartu. Skeleton tetap lewat `Skeletonizer` dengan `Skeleton.keep` pada elemen statis.
5. **Struktur hero:** baris 1 `Row(judul, Day N / M)` dengan gaya `meta`/`micro` berwarna `textSecondary`/`textMuted`; baris 2 `Row(nominal Expanded, tombol mata)` dengan area ketuk 44; subline; `AppDitherBar(fraction: elapsed)` hanya mode `current`; baris ringkasan. Blok `_Total` dua kolom, `_SavingsRow`, dan `Divider` dihapus.
6. **Baris ringkasan satu `Row`:** kiri `_Dot+In`, `_Dot+Out` dengan jarak 14; kanan `Saved` bila `_showsSavings`. Bila ketiganya tidak muat, urutan `Wrap` kiri tidak dipakai; teks memakai `FittedBox(scaleDown)` agar tetap satu baris di 320 poin. Warna: kotak penanda In `income`, Out `expense`, Saved `primary`; nilai berwarna `textPrimary` (mengikuti mockup), kecuali nominal Saved hijau `income` saat target tercapai.
7. **Pemformat `CurrencyFormatter.compactBare(double)`:** nilai absolut, tanpa tanda (pemanggil menambahkan `+`/`-`). Aturan: `>= 1e9` → `x,xxM`; `>= 1e6` → bulatkan ke 2 desimal, buang nol belakang, `jt`; `>= 1e3` → bulatkan ke ribuan terdekat, bila hasil 1000 naik ke `1jt`, `k`; selain itu bilangan bulat. Koma sebagai pemisah desimal. Pembulatan jt yang mencapai 1000 naik ke `M`.
8. **Samaran di baris ringkasan:** nominal diganti `******` (tanpa `Rp`), label `In`/`Out`/`Saved` tetap terlihat.
9. **Label brand** `~$ coinsole.log` adalah pengecualian disengaja dari PNG (`~$ coinsole`); ditulis sebagai konstanta di header, huruf kecil, gaya `brand` 18 Medium.

## Risks / Trade-offs

- Mengubah nama `PeriodFilterCard` menyentuh impor dan test lama; tetap kecil karena hanya dipakai di dashboard.
- Margin 22 hanya di Home membuat Home 6 poin lebih sempit dari layar lain; disengaja sampai ada keputusan margin global.
- Tombol mata di samping nominal menyempitkan ruang nominal besar; `FittedBox(scaleDown)` pada nominal mencegah overflow untuk angka sangat panjang.
- Judul mode huruf kalimat mengganti huruf kapital lama sehingga test yang mencari `TODAY'S ALLOWANCE` perlu diperbarui.
