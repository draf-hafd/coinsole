# Tasks

## 1. Pembantu bersama dan ringkasan

- [x] 1.1 Pindahkan `_DataCard`, `_ChipsLoading`, `_EmptyHint` dari `settings_screen.dart` menjadi `AppDataCard`, `AppChipsLoading`, `AppEmptyHint` di `lib/core/widgets/`, dan buat `AppSubViewScaffold` (top bar 50px: tombol kembali `Pixel.arrowleft` + judul + slot aksi kanan opsional); verifikasi dengan widget test `test/core/widgets/app_sub_view_scaffold_test.dart` (judul tampil, tombol kembali memanggil pop, slot aksi tampil) dan `flutter analyze` bersih.
- [x] 1.2 Buat `lib/features/settings/presentation/states/settings_summary.dart` berisi fungsi murni `periodsSummary(periods, today)`, `categoriesSummary(categories)`, `accountsSummary(accounts)` (sublabel + daftar warna rekening aktif, `--` untuk null); verifikasi dengan unit test yang mencakup semua skenario "Kartu Data menautkan ke sub-view dengan ringkasan" pada spec (periode aktif, tanpa periode aktif, kosong, kategori, rekening dengan/tanpa arsip).

## 2. Sub-view (isi dipindahkan apa adanya)

- [x] 2.1 Buat `salary_periods_screen.dart` (feature `salary_period`) dari `_SalaryPeriodSection` + `_YearGroupHeader` memakai `AppSubViewScaffold`, tanpa mengubah logika, dan `categories_screen.dart` (feature `categories`) dari `_CategorySection`; verifikasi dengan widget test smoke per layar (judul dan tombol kembali tampil, daftar tampil, tombol tambah membuka form sheet) dan test periode/kategori yang sudah ada tetap hijau.
- [x] 2.2 Buat `accounts_screen.dart` (feature `accounts`) dari `_AccountSection`, `_ActiveAccountList`, `_AccountRow` tanpa mengubah logika (reorder, arsip, restore tetap); verifikasi dengan widget test smoke (daftar aktif dan arsip tampil, tombol tambah membuka form sheet) dan `flutter test test/features/accounts` hijau.
- [x] 2.3 Tambahkan rute anak di cabang Settings pada `app_router.dart` (`/settings/salary-periods` memakai konstanta yang sudah ada, `/settings/categories`, `/settings/accounts`); verifikasi dengan test router: membuka tiap rute menampilkan layarnya, bar perintah tetap ada dengan tab Settings aktif, dan kembali mengembalikan hub.

## 3. Hub Settings

- [x] 3.1 Buat `settings_row.dart` (baris: ikon, judul, sublabel, trailing, `onTap` nullable, `dimmed`, pemisah garis tipis) dan tulis ulang `SettingsScreen` sebagai hub: header `Settings` + `offline`, kartu `DATA` (tiga baris tautan ke rute anak dengan sublabel dari `settings_summary` dan kotak warna rekening), kartu `BACKUP` (memakai `BackupSection`), kartu `SECURITY` (lihat 3.3); hapus kode bagian lama dan `_SectionLabel`; verifikasi dengan widget test `test/features/settings/settings_screen_test.dart`: tiga kartu tampil, sublabel benar, ketuk baris membuka sub-view, tidak ada tombol `Add ...` di hub, satu sumber data gagal tidak merusak yang lain, dan `grep -n "_SalaryPeriodSection\|_CategorySection\|_AccountSection" lib` kosong.
- [x] 3.2 Ubah `backup_section.dart` menjadi kartu ringkas (belum terhubung: satu baris `Connect Google Sheets`; terhubung: email + lencana status tiga keadaan, toggle Auto-backup, `Backup Now` dan `Restore` sejajar, `Disconnect` kecil bergaya danger, banner keputusan restore tetap) tanpa mengubah alur dan teks dialog; perbarui `backup_section_test.dart` bila finder berubah; verifikasi `flutter test test/features/backup` hijau.
- [x] 3.3 Bangun kartu `SECURITY`: `Lock App` hanya bila `pinControllerProvider == true` dan memanggil `lock()`, `Auto-lock` redup bernilai `Off` tanpa `onTap` dan `Semantics` tidak tersedia, `Reset PIN` memakai `showAppConfirm` + `clearPin()` yang ada; verifikasi dengan widget test: `Lock App` mengubah `authControllerProvider` menjadi terkunci, tersembunyi saat PIN belum diatur, ketuk `Auto-lock` tidak mengubah apa pun, batal pada konfirmasi Reset PIN tidak memanggil `clearPin`.

## 4. Dokumen dan verifikasi akhir

- [x] 4.1 Perbarui `CLAUDE.md` (struktur `core/widgets`: `app_data_card`, `app_sub_view_scaffold`; catatan bahwa `settings` kini hub dan sub-view ada di feature `salary_period`, `categories`, `accounts`; ubah kalimat "settings_screen.dart adalah permukaan komposisi" bila perlu); verifikasi dengan membaca diff dokumen.
- [x] 4.2 Jalankan `flutter analyze` dan `flutter test` penuh; verifikasi analyze bersih dan semua test hijau (sebelumnya 637), lalu cek manual oleh pengguna di perangkat: hub satu layar tanpa scroll panjang, sublabel benar dan berubah setelah menambah data, tiap sub-view bisa menambah/mengubah/menghapus seperti sebelumnya dan bar perintah tetap ada, backup (hubung, Backup Now, Restore, Disconnect) berfungsi, `Lock App` hanya bila PIN ada, `Auto-lock` redup dan tidak bereaksi, `Reset PIN` meminta konfirmasi. Jangan menjalankan `dart format` ke seluruh proyek dan jangan menyentuh `Package.resolved`.

## Workflow follow-up

- Arsipkan change ini hanya setelah uji manual oleh pengguna selesai.
