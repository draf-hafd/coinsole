# Tasks

## 1. OCR di perangkat

- [x] 1.1 `RecognizedLine` dan datasource `text_recognizer.dart` dengan kanal `coinsole/text_recognition`; verifikasi unit test dengan mock channel (hasil normal, kosong, galat menjadi `Failure`)
- [x] 1.2 Implementasi Android (ML Kit dibundel) dan iOS (Vision tanpa koreksi bahasa); verifikasi `flutter build apk --debug` dan `flutter build ios --no-codesign --debug` lulus tanpa menaikkan target iOS 13.0
- [x] 1.3 Jalankan kedua gambar `~/Desktop/coinsole-sample/` di emulator Android (mode pesawat) dan simulator iOS, lalu simpan keluarannya sebagai fixture JSON di `test/fixtures/payment_images/` dengan nama member dan nomor telepon diganti; verifikasi nominal, tanggal, merchant, dan nama item ada di keempat fixture (salah baca mesin dipertahankan apa adanya), gambar tidak ikut di repo, dan **laporkan hasilnya ke techlead sebelum grup 2**

## 2. Aturan baca

- [x] 2.1 `receipt_values.dart` (nominal, tanggal, dan perbaikan huruf O); verifikasi unit test skenario `Pembacaan angka dan tanggal` (termasuk tanggal masa depan) dan `Huruf O yang terbaca di dalam angka`
- [x] 2.2 `receipt_rows.dart` (potongan menjadi baris visual); verifikasi unit test dengan fixture Alfamart: nama dan kedua harga berada di baris yang sama di kedua mesin
- [x] 2.3 Pembaca Alfamart; verifikasi unit test kedua fixture dan skenario `Struk Alfamart per item`
- [x] 2.4 Pembaca Jago; verifikasi unit test kedua fixture, dengan dan tanpa potongan notifikasi
- [x] 2.5 Pembaca umum, status tidak selesai, dan gambar tidak terbaca; verifikasi unit test skenario `Status berhasil dari app lain` dan `Gambar yang tidak dapat dipakai`

## 3. Menjadi baris entri

- [x] 3.1 `import_line_composer.dart`; verifikasi unit test skenario `Hasil menjadi baris teks` dan tes bolak-balik lewat `LineEntryParser` (merchant berawalan nama rekening, keterangan berisi angka, keterangan kosong, tanpa rekening)
- [x] 3.2 `TransactionDao.amountsByDate` dan cek dobel di `payment_image_service.dart` (basis data, sesi, antar gambar, total struk); verifikasi unit test skenario `Peringatan kemungkinan dobel`
- [x] 3.3 Saran kategori dari riwayat, termasuk tanpa akhiran `xN` dan tanpa kategori arsip; verifikasi unit test
- [x] 3.4 `CaptureController.importEntries`; verifikasi unit test skenario `Baris hasil scan masuk ke sesi`

## 4. Memilih dan memeriksa

- [x] 4.1 Tambah `image_picker` dan `gallery_picker.dart` (maksimal sepuluh, Android Photo Picker, `NSPhotoLibraryUsageDescription`, hapus salinan sementara di `finally`); verifikasi unit test penghapusan saat berhasil dan gagal, serta file di luar folder sementara tidak dihapus
- [x] 4.2 `PaymentImportController` dengan `suspendWhile` saat memilih; verifikasi unit test batal, sebagian terbaca, dan auto-lock `Immediately` tidak mengunci lalu berlaku lagi
- [x] 4.3 `import_sheet.dart`: ringkasan per gambar, rekening, `Total only`, peringatan, keluarkan hasil, `Add N lines`; verifikasi widget test skenario `Memeriksa hasil scan`, `Rekening per gambar`, `Total only`, dan `Peringatan hasil baca`
- [x] 4.4 Tombol scan di `CaptureHeader` dan sambungan ke sheet; verifikasi widget test dari ketukan sampai baris masuk sesi, serta lebar 320 tanpa overflow
- [x] 4.5 `CaptureArgs` di rute `/capture` dan tombol scan di `EntryFormSheet`; verifikasi router test (argumen baru, `DateTime`, null) dan widget test skenario `Scan dari sheet entri`
- [x] 4.6 Salinan sementara bertahan sampai sheet hasil ditutup; verifikasi unit test terhapus saat ditambahkan, ditutup, ditutup di tengah pembacaan, dan controller dibuang, serta masih ada selama sheet terbuka
- [x] 4.7 Gambar kecil di tiap kartu dan layar penuh yang dapat diperbesar; verifikasi widget test skenario `Melihat gambar asli`, area ketuk minimal 44, dan lebar 320 tanpa overflow
- [x] 4.8 Pindahkan tombol scan dari header ke baris bawah kartu `~$ INPUT`; verifikasi widget test skenario `Baris scan di kartu input`, header tanpa tombol scan, dan tinggi layar kecil (320 x 568 dengan keyboard) tanpa overflow serta baris yang diketik tetap terlihat
- [x] 4.9 Preview mengecil bertahap saat ruang sempit; verifikasi widget test skenario `Preview mengalah pada area ketik` di 320 x 568, 375 x 667, 390 x 844, dan 411 x 914 dengan preview kosong, satu, dan tujuh baris
- [x] 4.10 Kegagalan sebagian di pemilih gambar: hapus salinan yang baru muncul dan tampilkan `Couldn't load one of the images`; verifikasi unit test untuk pola Android (folder UUID) dan iOS (berkas `image_picker_*`) bahwa salinan lama, folder lain, dan berkas lain di folder sementara tidak tersentuh, lalu ulangi kasusnya di emulator
- [x] 4.11 Baris tombol bawah `new entries` di atas bar navigasi sistem; verifikasi widget test dengan inset bawah 48 saat keyboard tertutup dan terbuka, serta popover pilihan tetap menempel di bar

## 5. Pemeriksaan akhir

- [x] 5.1 Perbarui `CLAUDE.md` (stack, struktur folder, alur scan, aturan baca); verifikasi nama file dan perilakunya cocok dengan kode
- [x] 5.2 `flutter analyze` bersih, `flutter test` lulus, `flutter build apk --release` lulus, `openspec validate import-payment-image --strict` lulus
- [x] 5.3 Uji manual oleh pengguna di HP Android: screenshot Jago, struk Alfagift per item dan `Total only`, beberapa gambar sekaligus, melihat gambar asli dari sheet hasil, status berhasil dari app lain, foto biasa, peringatan dobel, mode pesawat, mode `Form`, dan auto-lock `Immediately`

## Workflow follow-up

- Archive setelah pengguna mengonfirmasi uji manual.
- Tinjau isian Data safety di Play Console sebelum rilis.
