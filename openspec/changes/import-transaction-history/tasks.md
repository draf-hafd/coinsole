# Tasks: import-transaction-history

## 1. Membaca riwayat

- [ ] 1.1 Ambil keluaran asli ML Kit dan Vision dari contoh riwayat Jago menjadi fixture dengan semua nama orang, nama toko, dan nominal diganti berbentuk sama; laporkan perbedaan kedua mesin ke techlead; verifikasi tidak ada nama asli di repo
- [ ] 1.2 Model `HistoryRead`, `HistoryRow`, `ImportKind`; verifikasi switch atas `ImageReadResult` lengkap dan analyze bersih
- [ ] 1.3 `history_reader.dart` dan urutannya di `readPaymentImage`; verifikasi unit test kedua fixture serta skenario `Riwayat transaksi Bank Jago` dan `Baris riwayat yang terpotong`, dan seluruh tes pembaca lama tetap lulus

## 2. Menjadi baris dan pencocokan

- [ ] 2.1 `composeImportLine` untuk pemasukan dan transfer; verifikasi unit test terbaca kembali lewat `LineEntryParser`, termasuk nama yang memuat nama rekening dan kategori
- [ ] 2.2 Hitungan transaksi per tanggal, jenis, dan nominal di DAO sampai service; verifikasi tes DAO untuk pengeluaran, pemasukan, dan transfer dua arah
- [ ] 2.3 Penanda `Already recorded` dan `In another image`; verifikasi unit test seluruh skenario `Riwayat yang sudah tercatat` dan `Riwayat yang tumpang tindih`

## 3. Sheet hasil

- [ ] 3.1 Pilihan per baris di state dan controller (centang, jenis, rekening lawan, hitungan, penahan tombol utama); verifikasi unit test skenario `Memilih baris riwayat`, `Jenis baris riwayat`, dan `Rekening transfer harus lengkap`
- [ ] 3.2 Kartu riwayat dan sheet `Edit row` sesuai design bagian 4; verifikasi widget test area ketuk minimal 44, semantik centang, dan lebar 320 dengan 11 baris tanpa overflow
- [ ] 3.3 Alur penuh dari gambar sampai tersimpan; verifikasi tes alur dengan campuran pengeluaran, pemasukan, dan transfer, urutan tanggal, serta salinan gambar terhapus

## 4. Penutup

- [ ] 4.1 Perbarui `CLAUDE.md` bagian scan; verifikasi terhadap kode
- [ ] 4.2 `flutter analyze` bersih, `flutter test` lulus, `flutter build apk --release` lulus, `openspec validate import-transaction-history --strict` valid, dan alurnya dicoba di emulator
- [ ] 4.3 Uji manual oleh pengguna di HP: riwayat Jago satu layar dan dua layar tumpang tindih, ganti jenis, top up ke rekening lain, nominal tanpa tanda, scan ulang setelah disimpan, serta bukti Jago dan struk Alfagift tetap terbaca
