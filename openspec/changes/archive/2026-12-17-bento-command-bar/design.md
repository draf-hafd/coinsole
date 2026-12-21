# Design

## Context

Lihat proposal.md untuk motivasi. Kondisi saat ini:

- `AppShell` (`lib/core/router/app_router.dart`) memasang `PixelBottomNav` sebagai `bottomNavigationBar`; `_navItems` memetakan empat cabang `StatefulShellBranch` berurutan Home, History, Chart, Settings. `_onTap` memanggil `shell.goBranch`, `_onAdd` membuka `TransactionFormSheet` dengan `addTransactionInitialDate`.
- Aturan arsitektur: `core/widgets` dipakai lintas-feature dan tidak boleh mengimpor feature; widget tidak boleh berisi logic Riverpod.
- `app_shell_sheets_test.dart` menjaga bahwa sheet yang dibuka dari tab menutupi bar (ketukan di area bar jatuh ke barrier sheet). Overlay baru tidak boleh merusak ini.
- Data ringkasan sudah ada: `dailyAllowanceProvider` (perDay, spent, basis, mode), `dashboardSummaryProvider` (`transactionCount`), `pinControllerProvider` (`bool?`), dan `authControllerProvider.notifier.lock()`. `CurrencyFormatter.compact` sudah ada untuk format ringkas.

## Goals / Non-Goals

**Goals:**
- `AppCommandBar` murni (tanpa Riverpod, tanpa import feature), menerima data siap tampil, mudah dites dengan widget test biasa.
- Perilaku routing dan tombol tambah tidak berubah selain bentuk kontrolnya.
- Tidak ada nama `Pixel*` tersisa di lib/test.

**Non-Goals:**
- Gestur geser antar tab (bentrok dengan swipe-to-delete di History dan geser horizontal di Chart; butuh keputusan UX sendiri).
- Marker pace pada `AppDitherBar` dan definisi pace "maju/mundur" (fase 3).
- Layar terminal capture (fase 4); skema Drift tetap v6.
- Animasi buka/tutup grid yang rumit; cukup transisi singkat atau tanpa transisi.

## Decisions

**1. Widget murni di `core/widgets`, stats dirakit di shell.**
`AppCommandBar` menerima `BentoStats` (empat string ringkasan), `currentIndex`, `onSelect`, `onAdd`, `onLock?`. Nama kelas mengikuti awalan `App*` (`AppCommandBar`; "bento" tinggal sebagai nama tombol/stats). `onLock == null` berarti PIN belum diatur dan footer disembunyikan. Alternatif: widget membaca provider sendiri. Ditolak karena melanggar aturan lapisan dan membuat test butuh `ProviderScope`.

**2. Perakitan stats lewat `Consumer` tipis di dalam shell.**
`AppShell` tetap `StatelessWidget`; bar dibungkus `Consumer` yang `watch` `dailyAllowanceProvider`, `dashboardSummaryProvider`, dan `pinControllerProvider`, lalu memetakan ke `BentoStats`. Dengan begitu rebuild akibat transaksi baru hanya mengenai bar, bukan seluruh `shell`. Dalam implementasi, `Consumer` membungkus grid (bukan bar) karena bar tidak membutuhkan stats; grid hanya dibangun saat terbuka sehingga tidak ada `watch` atau rebuild saat tertutup, dan angka selalu segar saat grid dibuka. Pemetaan (nilai provider -> string) ditaruh di fungsi murni `buildBentoStats(...)` di file yang sama dengan `AppShell` agar bisa dites tanpa widget. `AsyncValue` yang loading/error dipetakan ke `--` (pakai `valueOrNull`), jadi tidak ada layar error dari bar.

**3. Persen pace = `spent / basis`, getter di `DailyAllowance`.**
Tambah getter `double? get usedPercent` (null bila `basis <= 0` atau mode `noPeriod`/`upcoming`/`allPeriods`). Pembulatan `round()` dilakukan saat diformat, tidak dipotong di 100. Menempatkannya di entity domain menjaga rumus tetap murni dan teruji. Definisi pace "maju/mundur" terhadap `elapsed` ditunda ke fase 3; getter `elapsed` sudah ada sehingga tidak ada pekerjaan yang terbuang. Label memakai `% used` (bukan `% pace` dari handoff) supaya angkanya tidak menyesatkan: angka ini bukan selisih terhadap waktu.

**4. Overlay berupa `Stack` di body Scaffold, bukan `OverlayEntry`.**
Body menjadi `Stack` berisi `SafeArea(shell)`, scrim (`GestureDetector` opaque yang menutup grid dan menelan ketukan), dan grid yang diberi `Positioned(bottom: 0)`. Bar tetap di `bottomNavigationBar`, jadi grid selalu menempel di atas bar tanpa menghitung tinggi bar. Karena sheet dan dialog dibuka di navigator yang lebih atas, mereka otomatis menutupi grid dan bar, sehingga kontrak `app_shell_sheets_test.dart` tetap berlaku tanpa kode tambahan. Alternatif `OverlayEntry` ditolak: butuh `CompositedTransform`/pengukuran bar dan manajemen siklus hidup entry, padahal grid tidak perlu melayang di atas sheet.

**5. Status buka/tutup disimpan di shell dengan `State` lokal.**
`AppShell` berubah menjadi `StatefulWidget` hanya untuk satu `bool _open` (state UI sementara; tidak perlu provider). Tombol kembali sistem ditangani dengan `PopScope(canPop: !_open)` yang menutup grid saat terbuka. Grid juga ditutup otomatis saat tab berubah lewat sel, saat `Lock app`, dan saat tombol tambah ditekan.

**6. Kursor prompt dan tombol bento.**
Kursor blok `7x15` berkedip dengan `Timer.periodic` 530 ms seperti kursor lama, berhenti bila `MediaQuery.disableAnimationsOf`. Tombol bento digambar dengan `Container`/`Row` biasa (empat kotak 8x8 dengan jarak 4), bukan `CustomPainter`, supaya mudah dicari di test lewat `Key`. Ukuran, warna, dan border mengikuti HANDOFF 3.2 dan token `AppColors` yang ada; tidak ada konstanta warna baru.

**7. Format angka.**
Home memakai `CurrencyFormatter.compact(perDay)` apa adanya (hasilnya sudah berawalan `Rp`, mis. `Rp 362,1 rb`) lalu ditambah `/day`; tidak ada formatter baru dan perilaku `compact` untuk layar lain tidak diubah. History: `'$count entries'`. Chart: `'${percent.round()}% used'`.

## Risks / Trade-offs

- [Rebuild bar saat data berubah] → `Consumer` terbatas pada bar; provider sudah ter-cache sehingga tidak ada query tambahan di luar yang sudah dijalankan Home.
- [Stats mengikuti periode Home, bukan periode "sendiri" tiap tab] → Dicatat di spec ("mengikuti periode yang dipilih di Home"); konsisten dengan Home dan acceptable untuk 1B.
- [Label `% used` menyimpang dari teks handoff `% pace`] → Disengaja dan dicatat; mudah diganti string-nya saat fase 3 mendefinisikan pace sebenarnya.
- [`lock()` tanpa PIN akan mengunci tanpa cara membuka] → Aksi disembunyikan bila `pinControllerProvider != true`; saat nilainya masih `null` (belum terbaca) aksi juga disembunyikan.
- [Test lama sangat bergantung pada `PixelBottomNav`] → Ditulis ulang bersama implementasi; kontrak sheet menutupi bar dipertahankan dan diuji ulang dengan `AppCommandBar`.
- [Scrim bisa menelan ketukan yang tak sengaja] → Itu perilaku yang diminta (spec); scrim hanya ada saat grid terbuka.

## Migration Plan

Satu PR di branch `redesign`; tidak ada migrasi data. Rollback = revert commit. `PixelBottomNav` dihapus dalam change yang sama setelah `AppShell` beralih, agar tidak ada dua bar yang hidup bersamaan.

## Open Questions

- Teks pasti footer untuk petunjuk geser (`swipe bar <-> switch`) tidak dipakai di 1B; akan diputuskan saat gestur dikerjakan.
