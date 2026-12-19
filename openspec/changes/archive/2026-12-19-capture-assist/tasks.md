## 1. Tempel banyak baris

- [x] 1.1 Tulis `splitPaste` murni (normalisasi pemisah baris, tab menjadi spasi, buang baris kosong, penggabungan segmen pertama/terakhir dengan teks sekitar kursor, batas 300 baris) beserta unit test untuk semua skenario spek.
- [x] 1.2 Ganti pemfilter baris baru di field dengan formatter yang meloloskan tempelan (pertambahan lebih dari satu karakter berisi baris baru) dan sambungkan `_onChanged` ke `CaptureController.paste`; controller menyisipkan baris baru, memindahkan fokus ke akhir baris terakhir, dan memicu resolusi. Test controller dan test widget (tempel tiga baris, baris tanggal, baris kosong dibuang, tempel di tengah teks, tempel satu baris, `\r\n`) pada lebar 390 dan 320.

## 2. Petunjuk kontekstual

- [x] 2.1 Tambah `captureHintFor` murni dan tampilkan petunjuk redup di bawah baris berfokus di `CaptureEditor` (tiga teks sesuai spek; hilang saat masalah teratasi; mengikuti pindah fokus; tanpa overflow di 320). Test unit dan widget.

## 3. Penutup

- [x] 3.1 Perbarui `CLAUDE.md` bila perlu, jalankan `flutter analyze` dan `flutter test` penuh.
- [x] 3.2 Uji manual pengguna di perangkat: salin beberapa baris catatan (dengan dan tanpa baris tanggal) dari aplikasi lain lalu tempel di editor; cek petunjuk kontekstual saat mengetik `bca`, `kopi 18k`, dan `nasi uduk 25k cash`.
