# Design

## Context

Lihat proposal.md untuk motivasi. Rujukan visual yang mengikat: `docs/design-handoff/assets/02_home_flow.png` (mockup tengah: grid terbuka) dan `07_settings_flow.png` (hub Settings), dibuka dan dibandingkan langsung selama apply. Kondisi kode:

- `AppCommandGrid` (`core/widgets/app_command_bar.dart`): panel `AppColors.surface`, border `AppColors.border`, `BorderRadius.circular(AppSizing.radiusModal)` (8), margin horizontal 12; sel memakai `radiusControl` (4); sel aktif bernama emas tanpa titik; footer `Lock app`.
- `AppCard`: selalu berborder `AppColors.border` dan `radiusCard`. Dipakai banyak layar.
- `SettingsRow`: pemisah berupa `Border(top)` pada container baris penuh lebar (tidak inset) berwarna `AppColors.border`; ikon default `AppColors.primary`.
- `BackupSection` terhubung: ikon `Pixel.clouddone` emas, email sebagai judul tebal, status di baris terpisah, tombol memakai `AppButton` primary/secondary berikon, `Disconnect` kecil rata kanan.
- `AppButtonVariant`: `primary, secondary, danger, ghost, income, expense, surface`; tidak ada varian untuk "permukaan gelap bertinta emas" dan "latar kanvas bertinta sekunder".

## Goals / Non-Goals

**Goals:** tiga area (grid, hub, Backup) terlihat seperti mockup tanpa mengubah perilaku fungsional.

**Non-Goals:** mendesain ulang isi layar Home/History/Chart; gestur swipe; `% pace` dan `Rp 362k / day`; sub-view Accounts; perubahan alur backup.

## Decisions

**1. `AppCard` tanpa border secara default.**
Parameter `bordered` dipertahankan tetapi defaultnya `false`; `true` dipakai hanya untuk kartu yang berada di atas permukaan selain kanvas (bottom sheet, dialog, kartu di dalam kartu) sehingga tepinya tetap terbaca. Setiap dari 26 pemakaian dicek satu per satu: kartu di atas kanvas menjadi datar, kartu di atas permukaan lain diberi `bordered: true` atau latar yang kontras (`surfaceVariant`), dan hasilnya dibandingkan dengan mockup layar bersangkutan (`02_home_flow`, `04_history_flow`, `06_chart_flow`). Hanya gaya kartu (border, radius, isi permukaan) yang disamakan; isi dan tata letak layar tidak diubah. Parameter eksplisit `bordered: false` yang ditambahkan sebelumnya di hub dan Backup dihapus karena sudah default. Alternatif membiarkan default berborder dan menandai satu per satu ditolak: tidak sesuai arah desain (semua kartu mockup datar).

**2. Pemisah baris inset.**
`SettingsRow` menggambar pemisah sebagai `Divider` terpisah (tinggi 1, warna `AppColors.surfaceVariant`, margin horizontal `AppSpacing.s16`) di atas baris kedua dan seterusnya, bukan `Border` pada baris penuh. Warna ikon default menjadi `AppColors.textSecondary`; `iconColor` tetap bisa menimpa (emas untuk Lock App, merah untuk Reset PIN). Judul `Reset PIN` ikut merah lewat parameter `titleColor`.

**3. Grid: bentuk, bingkai, lebar.**
Panel: `radiusCard` (2), border token baru `AppColors.goldFrame` (`#937D3C`, hasil sampel piksel mockup; lebih redup dari `primary`) ketebalan 1,5, latar `AppColors.surface`. Sel: `radiusCard`, border `AppColors.border`; sel aktif border `AppColors.goldBorder`, latar `surfaceVariant`, titik bulat 8x8 `AppColors.primary` sebelum nama (nama `textPrimary`). Lebar: margin horizontal grid disamakan dengan inset isi bar (ukur dari `AppCommandBar`, jadikan satu konstanta yang dipakai keduanya). Footer: `Lock app (PIN)`.

**4. Dua varian tombol baru.**
`AppButtonVariant.accent` (face `surfaceVariant`, label `primary`, border `goldBorder`) untuk `Backup Now`, dan `AppButtonVariant.inset` (face `background`, label `textSecondary`, border `border`) untuk `Restore`. Keduanya tanpa ikon di Backup. Alternatif memakai parameter `foregroundColor` ditolak: tidak mengatur latar dan border, sehingga tombol tetap tidak sesuai mockup.

**5. Kartu Backup disusun ulang.**
Baris atas: ikon awan `AppColors.income` (24), kolom judul `Google Sheets` (`bodyPrimary`) + email (`meta`, `textMuted`), dan status rata kanan berwarna `income` (`Changes not backed up yet` berwarna sekunder seperti sekarang, `Backing up…` redup); `Divider` inset; baris `Auto-backup` + `AppToggle`; baris `Backup Now` / `Restore` sejajar; terakhir `Disconnect` varian `danger` `isFullWidth`. Banner keputusan restore tetap muncul di antara baris `Auto-backup` dan tombol seperti sekarang.

**6. Waktu relatif.**
Fungsi murni `relativeSyncLabel(DateTime? at, DateTime now)` di `backup_section.dart` (atau berkas kecil di `features/backup/presentation/states/`): `null` -> `Never`; < 1 menit -> `now`; < 60 menit -> `Nm`; < 24 jam -> `Nh`; < 30 hari -> `Nd`; selebihnya `d MMM`. Label status menjadi `Synced · <label>`. Mudah dites, tanpa dependensi baru.

## Risks / Trade-offs

- [Kartu tanpa border di seluruh aplikasi bisa membuat tepi kartu hilang di atas permukaan non-kanvas] -> Diperiksa per pemakaian; kartu di atas permukaan lain memakai `bordered: true` atau latar kontras, dibuktikan lewat perbandingan dengan mockup dan test radius/border per layar.
- [Warna bingkai emas panel mungkin lebih terang dari mockup] -> Dibandingkan langsung dengan PNG saat apply; bila terlalu terang, gunakan emas redup dan lapor ke mandor sebelum menetapkan.
- [Label waktu relatif jadi basi saat layar dibiarkan terbuka] -> Dihitung saat build dan ikut diperbarui oleh pembangunan ulang yang sudah ada; tidak ada timer baru.
- [Dua varian tombol baru bertambah di komponen bersama] -> Kecil, bernama berdasarkan peran, dan terdokumentasi di `CLAUDE.md`.

## Migration Plan

Satu PR di branch `redesign`; tanpa migrasi. Rollback = revert commit.

## Open Questions

- Tidak ada yang mengubah spec atau pemecahan tugas.
