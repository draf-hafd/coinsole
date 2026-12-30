# Design

## Context

Motivasi dan cakupan ada di proposal.md. Keadaan yang membentuk pendekatan:

- Di `new entries`, teks baris adalah satu-satunya sumber kebenaran (`CaptureLine {id, text}`). Rekening dan kategori dikenali parser dari teks, tidak tersimpan di tempat lain.
- `parseAmount('21,700')` menghasilkan 21,7 karena koma dianggap desimal. Struk Alfamart memakai koma sebagai ribuan.
- Baris yang diawali nama rekening dibaca transfer, kecuali berawalan `-`.
- Judul tanggal berlaku untuk semua baris di bawahnya.
- `CaptureController` memakai `autoDefaults: false`: tanpa kata rekening/kategori, baris berstatus `needs account`/`pick cat`.
- Target native: iOS 13.0, Android minSdk 24 (bawaan Flutter 3.44). iOS memakai Swift Package Manager; `Podfile.lock` hanya berisi Flutter.
- Dua contoh asli ada di luar repo: `~/Desktop/coinsole-sample/` (Jago dan Alfagift, 1080 x 2400, dari HP Android).

## Goals / Non-Goals

**Goals:**
- Aturan baca berupa fungsi murni yang diuji dengan hasil OCR nyata, tanpa perangkat.
- Bagian native sekecil mungkin dan dapat diganti tanpa menyentuh aturan baca.
- Fondasi yang dipakai ulang oleh change riwayat transaksi dan kamera.

**Non-Goals:**
- Mengubah grammar `LineEntryParser` atau arti `parseAmount`.
- Kerangka plugin per app. Dua pembaca khusus dan satu umum cukup berupa fungsi.

## Decisions

### 1. OCR lewat kanal native sendiri

`MethodChannel('coinsole/text_recognition')`, satu metode `recognize(path)` yang mengembalikan daftar `{text, left, top, right, bottom}` per baris teks, dinormalkan 0..1 dari kiri atas.

- **Android:** `com.google.mlkit:text-recognition:16.0.1` (Latin, model dibundel), didaftarkan di `MainActivity.configureFlutterEngine`.
- **iOS:** `VNRecognizeTextRequest` tingkat `accurate`, `usesLanguageCorrection = false` agar singkatan item dan kode tidak "dibetulkan". Didaftarkan di `didInitializeImplicitFlutterEngine`, dijalankan di antrean latar.

Alternatif yang ditimbang (pub.dev, 24 Desember 2026):

| Paket | Alasan tidak dipilih |
|---|---|
| `google_mlkit_text_recognition` 1.0.3 | iOS minimum naik ke 15.0 dan perlu mengatur `-ObjC`, `-all_load`, serta bundle OCR secara manual di Xcode |
| `text_sight` 1.0.1 | iOS 15.0, Xcode 26+, penerbit tidak terverifikasi, model Android diunduh saat pertama dipakai kecuali diatur |
| `flutter_native_ocr` 0.1.0 | Hanya mengembalikan string tanpa posisi, sehingga kolom struk tidak dapat dipasangkan |

Posisi wajib ada: OCR membaca `SEDAAP AYMBWG5S`, `1`, dan `15,500` sebagai potongan terpisah. Bila uji di tugas 1.3 gagal, cadangannya `google_mlkit_text_recognition`; hanya datasource yang berubah.

### 2. Pemilih gambar: `image_picker`

`pickMultiImage(limit: 10, requestFullMetadata: false)` dengan `ImagePickerAndroid.useAndroidPhotoPicker = true`, sehingga tidak perlu izin galeri. `NSPhotoLibraryUsageDescription` tetap diisi karena disyaratkan App Store. Batas sepuluh juga dipotong di Dart karena `limit` tidak selalu dipatuhi di Android lama. Pemanggilan dibungkus `AutoLockController.suspendWhile`, pola yang sama dengan login Google.

Nama file **tidak** dipakai untuk mengenali app sumber, walau screenshot Xiaomi memuat nama paket: pemilih gambar tidak menjamin nama asli dipertahankan.

`image_picker` menyalin gambar ke folder sementara aplikasi. Salinan itu dipertahankan selama sheet hasil terbuka agar gambarnya dapat dilihat, lalu dihapus oleh controller saat sheet ditutup, dibatalkan, atau controller dibuang; hanya bila path-nya berada di folder sementara/cache aplikasi. Alternatif menyimpan byte gambar di memori ditolak: sepuluh screenshot menghabiskan memori tanpa manfaat.

### 3. Susunan kode

```
transactions/
├── domain/models/payment_image.dart        <- RecognizedLine, ImageReadResult (sealed), ImportedItem
├── data/datasources/text_recognizer.dart   <- MethodChannel
├── data/datasources/gallery_picker.dart    <- image_picker + hapus salinan
├── data/repositories/payment_image_repository.dart
├── application/services/
│   ├── receipt_rows.dart                   <- potongan OCR -> baris visual (murni)
│   ├── receipt_values.dart                 <- nominal dan tanggal (murni)
│   ├── payment_image_reader.dart           <- jenis gambar + tiga pembaca (murni)
│   ├── import_line_composer.dart           <- hasil -> teks baris (murni)
│   └── payment_image_service.dart          <- baca, cek dobel, saran kategori
└── presentation/
    ├── states/payment_import_state.dart
    ├── controllers/payment_import_controller.dart
    └── screens/widgets/capture/import_sheet.dart
```

`ImageReadResult` tertutup: `PaymentRead` (satu entri), `ReceiptRead` (item, total?), `UnreadableImage`, `IncompletePayment`. `SourceApp` hanya `jago`, `alfamart`, `other`.

### 4. Aturan baca

**Baris visual.** Potongan dikelompokkan menjadi satu baris bila pusat vertikalnya terpaut kurang dari setengah tinggi teks, lalu diurutkan dari kiri. Toleransi relatif membuat aturan tidak bergantung pada resolusi.

**Urutan pengenalan:** status tidak selesai → Alfamart → Jago → umum → tidak terbaca. Kata status tidak selesai (`gagal`, `dibatalkan`, `pending`, `menunggu`, `diproses`, `failed`) hanya dihitung bila tidak ada kata berhasil. Pengecualian: `berhasil dibatalkan` dan `pembatalan berhasil` selalu berarti tidak selesai.

- **Alfamart:** ada `alfamart` dan minimal satu baris berbentuk item. Item = nama di kiri dan dua nominal di kanan (harga satuan, jumlah harga), sebelum baris `Total Item` atau, bila baris itu tidak ada, sebelum baris berlabel lain (`QRIS`, `Tunai`, `Kembalian`, `PPN`). Kolom jumlah opsional karena ML Kit melewatkan angka tunggal; bila tidak terbaca, jumlah = jumlah harga / harga satuan bila bulat, selain itu tanpa `xN`. Total dari angka terakhir baris `Total Item`. Tanggal dari `Tgl.`. Item berharga nol dilewati.
- **Jago:** ada `Pembayaran Berhasil`, `Tanggal Transfer`, dan salah satu dari `Kirim resi`/`Lihat Rincian`. Semua di atas judul berhasil diabaikan (notifikasi). Merchant = baris di antara judul dan nominal, tanpa baris terakhir yang tulisannya lebih kecil (kota) dan tanpa inisial di kolom kanan. Awalan kode toko `<kode berangka> MPM|CPM` dibuang.
- **Umum:** ada kata berhasil (`berhasil`, `sukses`, `success`, `successful`) dan nominal `Rp`. Merchant dari nilai di sebelah atau di bawah label (`Penerima`, `Merchant`, `Nama Merchant`, `Kepada`, `Tujuan`, `Dibayar ke`).

**Huruf O.** ML Kit membaca `330ML` sebagai `33OML`. Perbaikannya sempit (lihat spec) agar `OZ` dan kode berhuruf O tidak berubah. Memperbesar gambar sebelum OCR sudah dicoba (1,5x sampai 3x) dan tidak konsisten, jadi tidak dipakai.

**Nominal** memakai fungsi sendiri, bukan `parseAmount`: buang `Rp` dan spasi, buang akhiran desimal dua angka, lalu semua titik dan koma dianggap ribuan. Mengubah `parseAmount` akan merusak ketikan seperti `1,5jt`.

### 5. Menyusun teks baris

Format: `- <keterangan> <nominal bertitik> <Rekening> <Kategori>`.

- `-` mencegah merchant berawalan nama rekening terbaca transfer.
- Rekening dan kategori di akhir karena parser memilih kecocokan paling kanan.
- Keterangan dikecilkan hurufnya, spasi dirapikan, dan `>`, `+`, `-` di awal dibuang.
- Kategori dari `TransactionService.suggestCategoryIds`, dicari dengan keterangan lengkap lalu tanpa akhiran `xN`.

Tes bolak-balik wajib: teks yang disusun, bila dibaca `LineEntryParser`, menghasilkan pengeluaran dengan nominal dan rekening yang sama. Bila nama kategori saran membuat rekening atau nominal berubah, kategori tidak ditulis.

Kata di keterangan yang kebetulan sama dengan nama kategori, atau dengan nama rekening bila rekening dibiarkan kosong, akan dikenali sebagai kategori atau rekening. Perilaku itu sama seperti mengetik, jadi dibiarkan.

### 6. Masuk ke sesi

`CaptureController.importEntries(...)` menambahkan baris di akhir sesi dan menghitung tanggal berlaku dari `session` yang sudah dibaca. Menambah di akhir (bukan di kursor) menjamin tanggal baris yang ada tidak bergeser. Konsekuensinya, baris yang diketik sesudahnya mengikuti tanggal hasil scan terakhir, sama seperti judul tanggal yang diketik sendiri, dan judul itu terlihat.

### 7. Cek dobel

`TransactionDao.amountsByDate(dates)` mengembalikan nominal `expense` dan `transfer` per tanggal dalam satu query. Perbandingan dilakukan di service terhadap basis data, sesi, dan gambar lain. Hasilnya hanya penanda, bukan penyaringan: dua pembelian kecil yang sama di satu hari adalah hal wajar.

### 8. Sheet hasil dan rute

Tombol scan berada di baris bawah kartu `~$ INPUT` (permintaan pengguna saat uji manual), bukan di header: lebih dekat ke jempol dan berlabel jelas. Tinggi baris 44 dengan garis atas `border` di atas `surface`; tombol datar berlatar `primary` dengan ikon dan teks `textDark`, tanpa bingkai, cincin, atau bayangan, radius `radiusControl`; keterangan `textMuted` di kiri. Sheet `New entry` tetap memakai ikon di header karena dock-nya sudah dipakai numpad dan tombol simpan.

Baris itu mengambil 44 poin dari area ketik. Di 390 x 844 dengan keyboard dan tiga entri, sisanya hanya 26 poin, dan layar pendek bahkan sudah overflow sebelumnya. Yang mengalah adalah preview, karena isinya ulangan dari baris yang diketik dan net tetap terlihat paling lama. Menyembunyikan baris scan saat keyboard terbuka ditolak: keyboard selalu terbuka saat layar dibuka, sehingga tombolnya praktis tidak pernah terlihat.

Sheet `docked` memakai `AppBottomSheetFrame`: satu bagian per gambar, `LedgerRow` rekening (pemilih `CapturePickerList` di sheet bertumpuk, seperti sheet edit), `AppToggle` `Total only` untuk struk, dan tombol `Add N lines`. Keyboard ditutup sebelum sheet terbuka. Selama membaca, sheet menampilkan `Reading 1 of 3...`.

Gambar kecil di kartu didekode sesuai ukuran tampilnya (`cacheWidth`), bukan resolusi penuh. Layar penuh memakai `InteractiveViewer` di atas latar `background` dengan tombol tutup 44 poin; tanpa paket baru. Gambar tidak ditampilkan besar di kartu karena screenshot HP sangat tinggi dan mendorong hasil baca ke bawah.

`extra` rute `/capture` menjadi `CaptureArgs {startDate, startScan}`. Nilai `DateTime` atau null tetap diterima agar pemanggil lama tidak berubah.

## Risks / Trade-offs

- [Hanya satu contoh per app; tata letak lain bisa berbeda] → pembaca khusus yang tidak yakin jatuh ke aturan umum, dan hasil selalu diperiksa pengguna.
- [Struk dengan diskon belum pernah dilihat] → tidak ditebak; peringatan jumlah vs total dan `Total only` menanganinya.
- [ML Kit dan Vision memotong baris secara berbeda] → fixture tes diambil dari kedua mesin untuk kedua contoh.
- [Struk terpotong di beberapa gambar] → tiap gambar dibaca sendiri; bagian tanpa total diberi peringatan. Item yang tumpang tindih dalam satu pemilihan tertandai `Possible duplicate`.
- [Peringatan dobel sering muncul untuk nominal kecil] → hanya penanda, tidak menghalangi.
- [Android dapat mematikan app saat pemilih terbuka] → sesi `new entries` memang hanya di memori; dianggap sama seperti app ditutup sistem, tanpa pemulihan khusus.
- [`image_picker` membatalkan semua pilihan bila satu gambar gagal dibuka dan tidak memberi tahu path yang sudah disalin] → `GalleryPicker` mencatat isi folder sementara sebelum memilih, lalu saat gagal menghapus hanya yang baru muncul dan bernama sesuai pola paket: folder UUID di cache (Android) atau berkas `image_picker_*` di `tmp` (iOS, dibuktikan dari kode paket dan unit test, belum di perangkat). Gambar yang baik harus dipilih ulang. Pemilih native sendiri ditolak untuk saat ini: terlalu besar untuk kasus yang jarang.
- [Aplikasi dimatikan paksa saat sheet hasil terbuka meninggalkan salinan di cache] → diterima: folder itu privat, tidak ikut backup, dan dibersihkan sistem.
- [Di 320 x 568 dengan keyboard tinggi, banner simpan sebagian menyisakan area ketik sekitar 4 poin] → diterima: hanya sesudah simpan sebagian di layar terkecil, tanpa overflow, dan pulih setelah banner hilang atau keyboard ditutup.
- [Fixture dapat memuat data pribadi] → nama member dan nomor telepon diganti sebelum masuk repo; gambar asli tidak di-commit.

## Migration Plan

Tidak ada migrasi data. Untuk membatalkan, hapus tombol scan dan kanal native; transaksi yang sudah disimpan adalah transaksi biasa. Sebelum rilis, tinjau isian Data safety Play Console terkait metrik ML Kit.
