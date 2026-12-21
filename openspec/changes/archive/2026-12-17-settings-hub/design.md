# Design

## Context

Lihat proposal.md untuk motivasi. Kondisi saat ini:

- `settings_screen.dart` (765 baris, tanpa test) berisi `SettingsScreen` dan private widget `_SalaryPeriodSection`, `_CategorySection`, `_AccountSection` (+ `_ActiveAccountList`, `_AccountRow`, `_YearGroupHeader`), pembantu bersama `_DataCard`, `_ChipsLoading`, `_EmptyHint`, `_SectionLabel`, dan `_ResetPinTile`. Setiap bagian membuka form sheet milik feature-nya (`SalaryPeriodFormSheet`, `CategoryFormSheet`, `AccountFormSheet`).
- Arsitektur proyek menaruh layar di `features/<feature>/presentation/screens/`; `settings` sengaja presentation-only dan hanya menyusun widget feature lain.
- `BackupSection` (332 baris) sudah mengurus status, toggle, tombol, banner keputusan restore, dan dialog; status sinkron punya tiga keadaan teks (`Backing up…`, `⚠ Changes not backed up yet`, `Synced — last backup: <tanggal>`), dan ada tombol `Disconnect`. Sudah ada `test/features/backup/backup_section_test.dart`.
- Router: cabang Settings hanya berisi satu `GoRoute(path: /settings)`; konstanta `AppRoutes.salaryPeriods = '/settings/salary-periods'` sudah ada tetapi tidak dipakai rute mana pun. Rute `/accounts/:id` berada di luar shell (bar perintah tidak tampil di sana).
- Provider yang sudah ada: `salaryPeriodProvider`, `categoriesProvider`, `accountsProvider`, `backupStatusProvider`, `pinControllerProvider` (`bool?`), `todayProvider`, dan `authControllerProvider.notifier.lock()`.

## Goals / Non-Goals

**Goals:**
- Hub ringkas sesuai spec `settings-hub` dengan perilaku CRUD tidak berubah.
- Memecah `settings_screen.dart` ke file per feature tanpa mengubah logikanya, sehingga 2B-2 bisa mendesain ulang Accounts secara terpisah.
- Menambah test untuk hub (sebelumnya nol).

**Non-Goals:**
- Desain ulang tampilan Accounts, Categories, Periods (2B-2 untuk Accounts; dua lainnya tetap seperti sekarang).
- Auto-lock fungsional (2C), versi aplikasi, perubahan alur backup, perubahan form sheet atau DAO.

## Decisions

**1. Sub-view sebagai rute anak di cabang Settings.**
Tambah `routes:` di `GoRoute(/settings)`: `salary-periods`, `categories`, `accounts` (konstanta `AppRoutes.salaryPeriods` dipakai, plus `categories` dan `accounts` baru di bawah `/settings/`). Hub membuka dengan `context.push`, tombol kembali dengan `context.pop`. Karena berada di dalam cabang `StatefulShellBranch`, `AppShell` dan bar perintah tetap tampil dan indeks tab tetap Settings. Alternatif rute di luar shell (seperti `/accounts/:id`) ditolak: bar hilang dan tab aktif tidak jelas.

**2. Layar dipindah ke feature masing-masing.**
`_SalaryPeriodSection` -> `features/salary_period/presentation/screens/salary_periods_screen.dart`, `_CategorySection` -> `features/categories/presentation/screens/categories_screen.dart`, `_AccountSection` dan turunannya -> `features/accounts/presentation/screens/accounts_screen.dart`. Isi dipindahkan apa adanya (potong-tempel, tanpa refactor logika) dibungkus kerangka sub-view. Ini menaati arsitektur (layar di feature-nya) dan memberi 2B-2 satu berkas Accounts yang berdiri sendiri. `SettingsScreen` tidak lagi mengimpor form sheet.

**3. Pembantu bersama naik ke `core/widgets`.**
`_DataCard`, `_ChipsLoading`, `_EmptyHint` dipakai tiga feature, jadi menjadi `AppDataCard`, `AppChipsLoading`, `AppEmptyHint` (awalan `App*` sesuai konvensi). Kerangka sub-view baru `AppSubViewScaffold` (top bar 50px: tombol kembali `Pixel.arrowleft` 32x32 + judul, slot aksi kanan opsional untuk 2B-2) juga di `core/widgets`. `_SectionLabel` dan `_ResetPinTile` tidak dipakai lagi dan dihapus.

**4. Ringkasan hub dihitung oleh fungsi murni.**
`features/settings/presentation/states/settings_summary.dart` berisi fungsi murni `periodsSummary(periods, today)`, `categoriesSummary(categories)`, `accountsSummary(accounts)` yang mengembalikan string/record untuk sublabel (dan daftar warna rekening aktif). Pembacaan memakai `ref.watch` pada provider yang ada dan `AsyncValue.valueOrNull` -> `--` untuk loading/error, sehingga satu sumber yang gagal tidak merusak yang lain. "Periode aktif" = periode yang `startDate <= today <= endDate` berdasarkan `todayProvider` (bukan `selectedPeriodProvider`, agar hub tidak bergantung pada pilihan di Home).

**5. Hub terdiri dari `AppCard` dan baris `AppSettingsRow`.**
Satu widget baris lokal (`features/settings/presentation/screens/widgets/settings_row.dart`) menerima ikon, judul, sublabel, trailing, `onTap` nullable, dan `dimmed`; pemisah garis tipis dari token `border`. Baris tanpa `onTap` tidak bereaksi dan memakai `Semantics(enabled: false)` untuk Auto-lock. Alternatif `ListTile` ditolak: gaya default Material tidak sesuai token datar proyek.

**6. Backup: ubah kerangka, bukan alur.**
`BackupSection` tetap sumber kebenaran logika; yang berubah adalah tata letaknya menjadi kartu ringkas: baris email dengan lencana status di kanan (tiga keadaan teks yang sudah ada, versi tanggal tetap `d MMM yyyy, HH:mm`; waktu relatif seperti `2m ago` tidak ditambahkan), baris Auto-backup + toggle, `Backup Now` dan `Restore` sejajar dalam satu `Row`, dan `Disconnect` sebagai aksi kecil berwarna danger di bawah (spec desain tidak menyebut Disconnect, tetapi fungsinya wajib dipertahankan). Banner keputusan restore tetap. Test `backup_section_test.dart` diperbarui bila finder berubah.

**7. Security.**
`Lock App` hanya dibangun bila `ref.watch(pinControllerProvider) == true`; `onTap` memanggil `authControllerProvider.notifier.lock()`. `Auto-lock` = baris dengan `dimmed: true`, nilai `Off`, `onTap: null`. `Reset PIN` memakai `showAppConfirm` dan `clearPin()` yang sudah ada, ikon `Pixel.lock` berwarna `expense`. Kontras teks `Off` redup tetap memakai pasangan token yang lolos 4,5:1 (`textMuted` di atas `surface`); "redup" dicapai lewat ikon dan judul, bukan dengan menurunkan opasitas teks nilai.

**8. Header.**
Judul `Settings` (`AppTextStyles.screenTitle`) dan teks kecil `offline` (`meta`, `textMuted`) di kanan; tidak ada versi aplikasi.

## Risks / Trade-offs

- [Memindahkan ~600 baris tanpa test pelindung] -> Pemindahan potong-tempel tanpa ubah logika; tambahkan smoke test per sub-view (render, tombol tambah membuka form sheet, daftar tampil) sebelum menghapus kode lama dari `settings_screen.dart`.
- [Dua change berurutan menyentuh layar Accounts] -> 2B-1 hanya memindahkan, 2B-2 mengubah tampilan; berkas `accounts_screen.dart` jadi pembatas yang jelas.
- [`Disconnect` tidak ada di desain] -> Dipertahankan sebagai aksi kecil; keputusan penempatan akhir bisa diubah di 2B-2 atau fase lain tanpa kehilangan fungsi.
- [Lencana `Synced` memakai tanggal absolut, bukan `2m ago`] -> Menghindari logika waktu relatif baru; dicatat sebagai perbedaan kecil dari desain.
- [Rute anak mengubah perilaku tombol kembali sistem] -> `PopScope` grid di `AppShell` hanya aktif saat grid terbuka; sub-view di-pop oleh go_router seperti biasa. Diuji.

## Migration Plan

Satu PR di branch `redesign`; tidak ada migrasi data. Rollback = revert commit.

## Open Questions

- Tidak ada yang mengubah spec atau pemecahan tugas. Detail visual kotak warna rekening di baris Accounts (ukuran 6x6, maksimal 5 kotak, sisanya dipotong) mengikuti spec Settings dan diputuskan saat apply.
