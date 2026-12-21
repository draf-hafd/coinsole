# Tasks

## 1. Database dan model

- [x] 1.1 Tambah `categories.is_archived`, `CategoryModel.isArchived`, naikkan `schemaVersion` ke 7 dengan urutan migrasi di design.md, jalankan build_runner; verifikasi `migration_test.dart` lulus untuk upgrade dari v1, v2, dan v6 ke 7
- [x] 1.2 Bersihkan `category_id` dan budget yatim di migrasi dan `replaceAll`; verifikasi tes: transaksi yatim jadi tanpa kategori, nominal utuh
- [x] 1.3 Tambah kolom `is_archived` pada serialisasi backup kategori; verifikasi tes round-trip dan baris lama 4 kolom terbaca aktif

## 2. Logika kategori

- [x] 2.1 `isUsed`, `setArchived`, `remove` (arsip atau hapus), dan `restore` di DAO, repository, service, controller (termasuk `markDirty` dan revisi budget); verifikasi tes DAO/service untuk kedua hasil, budget tetap saat arsip
- [x] 2.2 Tolak create/update dengan nama kategori arsip; verifikasi tes (beda huruf besar, spasi tepi, beda jenis)
- [x] 2.3 `activeCategoriesProvider` dan turunkan `expense/incomeCategoriesProvider` darinya; verifikasi tes provider

## 3. Sub-view Categories dan Settings

- [x] 3.1 Dialog arsip/hapus untuk geser dan sheet ubah, pesan hasil, teks bantuan baru; verifikasi widget test kedua jalur
- [x] 3.2 Bagian `ARCHIVED · n` dengan `Restore`, angka filter hanya aktif; verifikasi widget test
- [x] 3.3 Ringkasan Settings hanya kategori aktif; verifikasi tes ringkasan

## 4. Titik pilihan

- [x] 4.1 Capture memakai kategori aktif dan `suggestCategoryIds` melewati arsip; verifikasi tes controller dan DAO sesuai skenario spec
- [x] 4.2 Daftar kategori sheet edit tanpa arsip, kategori arsip lama tetap tampil dan bisa disimpan; verifikasi widget test
- [x] 4.3 Form budget (aktif + ber-budget) dan `copyFromPreviousPeriod` tanpa arsip; verifikasi tes simpan tidak menghilangkan budget arsip
- [x] 4.4 Verifikasi tes bahwa Home, budget card, dan Chart tetap memakai nama kategori arsip

## 5. Penutup

- [x] 5.1 Perbarui `CLAUDE.md` (skema 7, arsip kategori, provider aktif); verifikasi isinya cocok dengan kode
- [x] 5.2 `flutter analyze` bersih, `flutter test` lulus, `openspec validate category-archive --strict` lulus
- [x] 5.3 Uji manual oleh pengguna: arsip, restore, hapus kategori baru, entri baru, budget, dan upgrade di atas data lama tanpa kehilangan transaksi
