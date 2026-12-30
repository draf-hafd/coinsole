# Proposal

## Why

Mencatat transaksi yang sudah punya bukti digital masih berarti menyalin nominal, tanggal, dan nama merchant dengan tangan. Membaca teks dari screenshot bukti pembayaran langsung menjadi baris di `new entries` menghilangkan penyalinan itu, sementara pengguna tetap memeriksa hasilnya sebelum disimpan.

## What Changes

- Tombol `Scan receipt` baru di bagian bawah kartu input layar `new entries`: memilih satu atau beberapa gambar dari galeri, membaca teksnya di perangkat, lalu menampilkan hasilnya untuk diperiksa.
- Tiga jenis gambar dikenali otomatis:
  - status pembayaran berhasil **Bank Jago**: satu baris;
  - struk digital **Alfamart (Alfagift)**: satu baris per item, dengan pilihan `Total only`;
  - status pembayaran atau transfer berhasil dari **app lain**: satu baris memakai aturan umum, bagian yang tidak terbaca dibiarkan kosong.
- Sheet hasil scan: gambar aslinya dapat dilihat untuk dibandingkan, rekening dipastikan sekali per gambar, dan peringatan tampil bila jumlah item tidak sama dengan total, tanggal tidak terbaca, atau transaksi mungkin sudah tercatat.
- Hasil yang diterima menjadi baris teks biasa di `new entries`, dikelompokkan per tanggal. Tidak ada yang tersimpan tanpa `SAVE`.
- Tombol scan yang sama di sheet `New entry` (mode `Form`) membuka `new entries` dan langsung memulai pemilihan gambar.
- Auto-lock tidak mengunci aplikasi selama pemilih gambar terbuka.

Tidak termasuk: screenshot daftar riwayat transaksi, kamera dan struk fisik, struk Indomaret, menerima gambar lewat menu Share, menggabungkan satu struk yang terpotong di beberapa gambar, aturan pembagian diskon, dan pengenalan otomatis transfer antar rekening sendiri. Skema database dan format backup tidak berubah.

## Capabilities

### New Capabilities
- `payment-image-import`: membaca gambar bukti pembayaran di perangkat, mengenali jenisnya, memeriksa hasilnya bersama pengguna, dan mengubahnya menjadi baris entri.

### Modified Capabilities
- `capture-screen`: kartu input mendapat baris scan di bagian bawahnya; preview struk mengecil bila area ketik terlalu sempit; baris hasil scan ditambahkan ke sesi yang sedang berjalan.
- `entry-form`: header sheet mendapat tombol scan yang berpindah ke `new entries`.
- `auto-lock`: aplikasi tidak terkunci selama memilih gambar.

## Impact

- **Kode:** `features/transactions` (pembaca teks, aturan baca, penyusun baris, sheet hasil, `CaptureController`, header), `core/router/app_router.dart` (argumen rute `/capture`), `AutoLockController` (dipakai ulang, tidak diubah).
- **Native:** kanal kecil untuk OCR di `MainActivity.kt` (ML Kit, model dibundel) dan iOS (Apple Vision); `NSPhotoLibraryUsageDescription` di `Info.plist`.
- **Dependensi baru:** `image_picker`, `image_picker_android` dan `image_picker_platform_interface` (untuk mengaktifkan Android Photo Picker), dan `com.google.mlkit:text-recognition` di Android. Ukuran app Android bertambah sekitar 4 MB per arsitektur.
- **Privasi:** gambar dan teksnya tidak meninggalkan perangkat dan tidak disimpan. SDK ML Kit dapat mengirim metrik pemakaian ke Google, sehingga isian Data safety di Play Console perlu ditinjau sebelum rilis.
