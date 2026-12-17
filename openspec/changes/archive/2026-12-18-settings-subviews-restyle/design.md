## Context

Sub-view Settings (Accounts, Categories, Salary Periods) saat ini anak rute `/settings` di dalam `StatefulShellRoute`, sehingga bar perintah ikut tampil. Aksi tambah memakai `AppAddButton` di slot aksi `AppSubViewScaffold`. Semua form memakai `AppBottomSheetFrame` berbentuk kartu melayang dengan margin 16, dan tombol `AppButton` selalu berhuruf kapital. Hub membuka sub-view dengan `context.push`, jadi tombol kembali sudah berbasis tumpukan navigasi. `accountDetail` sudah menjadi rute tingkat atas di luar shell. Tipe kategori `both` sudah ada di model dan form, jadi sheet Category tidak perlu perubahan data.

Rujukan visual: `docs/design-handoff/assets/07_settings_flow.png` (tiga sub-view) dan `08_settings_forms.png` (enam sheet), serta `screens/settings.spec.md`.

## Goals / Non-Goals

**Goals:**
- Tiga sub-view tampil di luar shell dengan FAB, top bar bersih, dan sheet `docked` sesuai mockup.
- Daftar Accounts baru dengan saldo, kartu arsip, dan geser untuk arsip tanpa kehilangan kemampuan yang ada.
- Komponen bersama (`AppFab`, sheet `docked`) dapat dipakai fase berikutnya tanpa diubah lagi.

**Non-Goals:**
- Memangkas palet warna menjadi 8 swatch seperti mockup (mengubah warna yang boleh dipilih pengguna).
- Memindahkan sheet lain (transaksi, transfer, budget, adjust balance) ke varian `docked`; itu fase 5.
- Mengubah `AppButton` secara global menjadi huruf biasa.
- Auto-lock fungsional (2C), perubahan skema, atau logika domain.

## Decisions

1. **Rute di luar shell.** `settingsChildRoutes` dipindah dari `routes:` cabang Settings ke daftar rute tingkat atas, path tetap (`/settings/accounts` dan seterusnya) sehingga konstanta `AppRoutes` dan `context.push` di hub tidak berubah. Alternatif (rute bernama baru seperti `/manage/accounts`) ditolak karena memaksa mengubah semua pemanggil tanpa manfaat. Redirect autentikasi tetap berlaku karena rute berada di router yang sama. Test yang memasang `settingsChildRoutes` di bawah shell diubah menjadi memasangnya di tingkat atas dan menegaskan bar tidak tampil.
2. **`AppFab` dan slot FAB di scaffold.** `AppSubViewScaffold` kehilangan parameter `action` dan mendapat `fab` (opsional). Scaffold meletakkannya dengan `Stack` + `Positioned(right: 20, bottom: 24 + inset aman)`. Ruang bawah 84 diberikan lewat helper di scaffold agar tiap layar tidak mengulang angkanya. Border FAB (`#B8922A`) menjadi token `AppColors.goldDeep` karena belum ada token yang cocok (`goldBorder` terlalu gelap, `goldFrame` untuk bingkai grid).
3. **Sheet `docked` sebagai opsi `AppBottomSheetFrame`.** Parameter `docked` (default `false`), `trailing` opsional, dan `showHandle`. Saat `docked`, frame tidak memakai `AppCard` dan margin, melainkan `Container` selebar layar berlatar kanvas dengan radius atas 14 dan border atas 1,5. `showAppBottomSheet` tidak berubah. Sheet lain tetap `docked: false`.
4. **Hapus dari header sheet.** Sheet Edit mengembalikan hasil `delete` lewat `Navigator.pop`, dan layar pemanggil menjalankan alur hapus/arsip yang sudah ada (konfirmasi + pesan). Dengan begitu logika konfirmasi tidak digandakan di sheet. Hasil `show` berubah dari `bool?` menjadi enum kecil per fitur (`saved`, `deleted`).
5. **Tombol utama huruf biasa.** `AppButton` mendapat parameter `uppercase` (default `true`); hanya CTA sheet `docked` yang mengisi `false`. Ini menghindari mengubah 42 pemakaian tombol lain, yang diputuskan terpisah. Tinggi 44 sudah sama dengan tinggi tombol penuh yang ada.
6. **Daftar Accounts.** Dua `AppListCard` (aktif dan arsip). Baris aktif: `Dismissible` (geser kiri memicu alur arsip/hapus yang ada, lalu daftar dimuat ulang) dibungkus `ReorderableListView` memakai handle `ReorderableDragStartListener`; kombinasi ini sudah dipakai di Categories/Periods untuk geser. Saldo dari `accountBalancesProvider` yang sudah ada; bila gagal, baris menampilkan `--`. Rekening terarsip tidak memiliki saldo di daftar.
7. **Sheet Category dan Period.** Segmented 3 arah memakai `AppSegmentedFilter`-style bergaya mockup (aktif diberi tint warna jenisnya); dua kolom tanggal memakai `Row` dengan `_DateField` yang sudah ada dan label hari memakai fungsi panjang periode di domain `salary_period`.

## Risks / Trade-offs

- **Hasil sheet berubah tipe** dapat merusak test yang mengharapkan `true`. Mitigasi: ubah test sheet bersama kodenya, dan jalankan test penuh sebelum selesai.
- **`Dismissible` di dalam `ReorderableListView`** bisa bentrok dengan gestur seret. Mitigasi: handle drag hanya di ikon `≡`, dan test mensimulasikan geser dan seret terpisah.
- **Sheet `docked` + papan ketik**: tinggi isi bertambah saat keyboard muncul. Mitigasi: isi dibungkus scroll view dan CTA tetap di dasar; diuji di layar kecil.
- **Pindah rute** membuat tombol kembali bergantung pada `push`. Bila ada pemanggil yang memakai `go`, tumpukan hilang. Mitigasi: hub sudah memakai `push`; tambahkan test tombol kembali.
- **Selisih visual yang disengaja**: palet warna lebih banyak dari mockup, dan CTA sheet lain masih kapital sampai tipografi tombol diputuskan.

## Open Questions

- Apakah huruf biasa di seluruh tombol non-utama (bukan hanya sheet `docked`) akan diadopsi nanti? Bila ya, parameter `uppercase` bisa dibalik default-nya tanpa mengubah sheet ini.
