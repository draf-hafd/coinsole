## 1. Logika murni

- [x] 1.1 Tambah model `CaptureLine` dan fungsi murni `composeLineText` (transfer: asal + `>` + tujuan; entri: rekening ditambahkan di belakang bila teks tidak kosong; penanda jenis dipindah ke depan) beserta test (entri, transfer lengkap, transfer tanpa tujuan, penanda, rekening bernama dua kata).
- [x] 1.2 Tambah `extractChipWord` di berkas parser (hanya fungsi baru, aturan parser tidak berubah): kasus asal transfer, tujuan setelah `>`, rekening entri di belakang; tidak mengubah kata pertama baris berpenanda; hanya saat teks berakhir spasi. Test untuk semua skenario spek dan kasus tanpa kecocokan.
- [x] 1.3 Tambah `applyToken` untuk token `+`, `-`, `>`, `adm`, `k`, `jt` (penggantian penanda, penyisipan di kursor) dan helper `readableOn` (kontras minimal 4,5:1) dengan test, termasuk seluruh warna kategori dan rekening bawaan.

## 2. State dan controller

- [x] 2.1 Buat `CaptureState` dan `CaptureController` (family dengan tanggal awal): daftar baris, `_recompute` (komposisi → parse → saran kategori asinkron ber-cache → resolve), aksi `setText`, `enter`, `backspaceEmpty`, `tab`, `insertDateLine`, `pickAccount`, `pickToAccount`, `pickCategory`, `applyToken`, `save`, `discardable`. Rekening terakhir diambil sekali saat dibuat.
- [x] 2.2 Implementasi `save()` sesuai spek (sisa baris dan judul tanggalnya, banner `✓ N saved · M left to fix`, semua tersimpan → tutup + snackbar, gagal → isi tidak berubah). Test controller dengan service palsu: sebagian, semua, gagal, konversi chip saat spasi, filter kategori menurut jenis.

## 3. Widget

- [x] 3.1 Header, panel preview struk (net, baris dua lapis, ikon status, gulir otomatis, strip `↑ N earlier entries`), dan keadaan kosong. Test lebar 390 dan 320.
- [x] 3.2 Editor: `CaptureLineTile` (field dengan karakter penjaga, chip asal/tujuan/rekening/kategori, tampilan judul tanggal, status kata, border merah baris bermasalah), header `~$ INPUT` dengan `OK`/`!FIX`, perilaku Enter dan Backspace-di-baris-kosong. Lakukan spike di simulator iOS untuk Backspace di baris kosong dan laporkan hasilnya ke techlead sebelum melanjutkan. Test lebar nyata chip (390 dan 320).
- [x] 3.3 `CapturePopover` + `CapturePickerList` (kategori terfilter jenis dengan `suggested` dan catatan kaki, daftar rekening) dan penghubungan ketuk chip. Test: filter, urutan, memilih menimpa tebakan, ketuk luar menutup.
- [x] 3.4 `CaptureExtraKeys` (dua baris, `SAVE (N)` emas/redup, token) terhubung ke controller. Test token dan keadaan tombol simpan.

## 4. Perakitan

- [x] 4.1 Rakit `CaptureScreen` (Scaffold + keyboard gelap, tata letak, `PopScope` dan dialog `Close without saving?`), daftarkan `AppRoutes.capture`, dan ganti `_onAdd` agar membuka layar ini dengan tanggal awal yang sama. Test layar penuh: alur ketik → chip → simpan sebagian → simpan semua, dialog tutup (`Keep editing`/`Discard`/tanpa baris), dan tes router/bar perintah yang bergantung pada sheet lama diperbarui.

## 5. Penutup

- [x] 5.1 Perbarui `CLAUDE.md` (layar `new entries`, rute, komposisi teks baris, popover).
- [x] 5.2 Jalankan `flutter analyze` dan `flutter test` penuh; bandingkan render dengan `03_new_entries_main.png` dan `03b_new_entries_states.png` dan catat selisih (nama chip penuh, keyboard sistem, tanpa popover saran ketik).
- [x] 5.3 Uji manual pengguna di perangkat: ketik beberapa baris lintas tanggal, saran rekening dan kategori lewat tombol di sebelah SAVE (ketuk label, ▾, tekan tahan, dan ketuk `pick cat`), transfer dengan biaya admin, simpan sebagian lalu perbaiki sisa, tutup dengan dan tanpa baris, serta dari prompt di tab Home dan History; saran rekening/kategori hanya tertulis ke teks baris saat label tombol diketuk (status `needs account`/`pick cat` sebelum itu), kata rekening/kategori yang diketik tetap di tempatnya dan hanya diwarnai; pastikan Backspace di baris kosong pada keyboard iOS menghapus baris dan memindahkan fokus ke baris sebelumnya (spike simulator tidak dapat dijalankan; bila gagal, cadangan tombol ⌫ baris ditambahkan sebagai perbaikan terpisah).

## 6. Aturan nominal tanpa kali otomatis

- [x] 6.1 Ubah `parseAmount` sesuai spek `line-entry-parser` yang diubah: angka tanpa akhiran dibaca apa adanya (hapus aturan "di bawah 1.000 dikali 1.000"), `k`/`jt` tetap mengalikan, titik pemisah ribuan tetap dikenali, nominal di bawah 1 = tanpa harga. Perbarui test parser/resolver/komposer/simpan yang memakai angka kecil sebagai ribuan (`kopi 18` menjadi `kopi 18k`, `bca > jago 500` menjadi `500k`, `adm 2,5` menjadi `adm 2,5k`, dan sebagainya) dan tambah test baru: `200` = Rp 200, `18` = Rp 18, `2,5` = 2,5, `2,5k` = 2.500.
- [x] 6.2 Perbarui teks contoh di layar: placeholder `kopi 18k gopay` dan petunjuk sintaks (`+ gaji 5jt bca`, `bca > jago 500k`, `11`, `11/02`) agar sesuai aturan baru; periksa seluruh teks UI dan test yang memuat contoh nominal tanpa akhiran. Jalankan `flutter analyze` dan `flutter test` penuh.

## 7. Biaya admin yang terlihat

- [x] 7.1 Tampilkan biaya admin di preview sebagai baris transaksi sendiri tepat di bawah transfernya (`Admin fee · dd/MM`, `Admin Fee · rekening asal`, `-N`, centang saat transfer siap; hanya untuk transfer siap; tidak menambah hitungan baris header atau `OK`/`!FIX`; net tidak berubah) dan test lebar 390/320.
- [x] 7.2 Nonaktifkan tombol `adm` di extra-keys kecuali pada baris transfer (redup, tidak dapat ditekan) dengan test.
- [x] 7.3 Buat teks contoh baris bergantung jenis baris (sesi kosong `kopi 18k gopay`; asal transfer saja `> gopay 500k`; asal dan tujuan `500k adm 2,5k`; baris kosong lain tanpa chip tanpa teks contoh) dengan test.
- [x] 7.4 Perbaiki Backspace pada baris yang teksnya kosong: hapus chip dari paling kanan (tujuan, asal; kategori pilihan, rekening) sebelum menghapus baris; aturan ada di `CaptureController` (`backspaceEmpty` kini tidak menyentuh chip). Test controller dan layar untuk transfer `[bca] → [gopay]` dan entri berchip.
- [x] 7.5 Tambah tombol `⌫` di extra-keys (menghapus karakter sebelum kursor bila teks tidak kosong, selain itu perilaku 7.4) agar tidak bergantung keyboard sistem. Coba juga ganti karakter penjaga `\u200B` dengan spasi biasa (keyboard iOS asli diduga tidak memicu perubahan teks saat menghapus karakter lebar nol); simpan sebagai konstanta tunggal dan pastikan teks yang disimpan dan di-parse tidak memuat spasi penjaga. Laporkan penjaga mana yang dipakai.

## 8. Pilihan rekening dan kategori di extra-keys

- [x] 8.1 Ganti chip di baris dengan teks berwarna tanpa latar (`CaptureColoredText`; kontras ≥ 4,5:1 lewat `readableOn` terhadap latar editor; abu bila tanpa warna; mengetuknya hanya memfokuskan baris) dan hapus widget chip yang tidak terpakai. Test lebar nyata 390/320 (elipsis, status tetap di kanan, tanpa overflow).
- [x] 8.2 Tambah `CapturePickerButtons` di baris 1 extra-keys di sebelah kiri `SAVE` (kontekstual: entri rekening + kategori; transfer asal + tujuan; nonaktif untuk baris kosong tanpa pilihan dan baris tanggal; menampilkan nilai terpilih berwarna atau petunjuk; `SAVE (N)` lebar tetap dan tombol pilihan menyusut dengan elipsis). Test lebar 390/320.
- [x] 8.3 Hubungkan tombol ke `CapturePopover` yang di-anchor ke bar (membuka ke atas, tinggi dijepit di atas keyboard, ketuk luar atau ganti baris menutup) dengan `CapturePickerList` yang sudah ada; jadikan status `pick cat` dapat diketuk (memfokuskan baris dan membuka daftar kategori). Test: filter jenis, `suggested` paling atas, memilih menimpa tebakan, transfer memakai asal/tujuan, baris kosong nonaktif.
- [x] 8.4 Perbarui test layar penuh, `CLAUDE.md`, dan jalankan `flutter analyze` serta `flutter test` penuh.

## 9. Teks panjang membungkus

- [x] 9.1 Ubah field baris menjadi multi-baris yang membungkus (`maxLines: null`) tanpa mengubah arti Enter: Return pada keyboard tetap membuat entri baru (pakai `keyboardType: TextInputType.text` dengan `textInputAction` sehingga `onSubmitted` tetap terpanggil; verifikasi di simulator dan perilaku Enter keyboard perangkat keras), karakter penjaga dan penjepitan seleksi tetap bekerja pada teks yang membungkus, dan kursor selalu dijaga terlihat di atas extra-keys (gulir otomatis saat kursor pindah baris visual).
- [x] 9.2 Atur tata letak baris: status di kanan sejajar baris visual pertama, rekening dan kategori berwarna mengikuti setelah teks (bila teks muat satu baris visual tampil di baris yang sama; bila membungkus tampil di bawah teks), asal → tujuan transfer tetap di depan, baris tanggal tidak membungkus. Test lebar nyata 390 dan 320 dengan teks sangat panjang dan nama rekening/kategori panjang, test Enter pada teks yang membungkus, dan perbarui test layar yang mengandalkan satu baris visual.

## 10. Saran lewat tombol, bukan otomatis di baris

- [x] 10.1 Pisahkan pilihan eksplisit dari saran: tambah opsi pada `ResolveContext` (mis. `autoDefaults`, bawaan `true` sehingga perilaku, spek, dan test 4A tidak berubah) yang menonaktifkan rekening bawaan dan saran kategori otomatis; layar `new entries` memakai mode eksplisit (rekening hanya dari kata yang diketik atau pilihan, kategori hanya dari pilihan) sehingga baris tanpa pilihan berstatus `needs account` / `pick cat`, dan `CaptureState` mengekspos saran per baris (rekening bawaan sesi, kategori dari riwayat) untuk tombol. Test resolver (mode eksplisit vs bawaan) dan controller.
- [x] 10.2 Ubah `CapturePickerButtons` menjadi tombol terbagi: label = nilai terpilih (solid berwarna) atau saran (redup bergaris putus) atau petunjuk; ketuk label tanpa pilihan dan ada saran = masukkan saran; ketuk `▾` atau tekan tahan label = daftar lengkap; ketuk label saat sudah ada pilihan atau tanpa saran = daftar lengkap; transfer asal/tujuan membuka daftar langsung. Test lebar nyata 390/320 (label elipsis, area ketuk `▾` minimal 36).
- [x] 10.3 Perbarui preview (baris tanpa rekening bertanda `! NEEDS ACCOUNT`), test layar penuh yang mengandalkan tebakan otomatis, teks 5.3, dan `CLAUDE.md`; jalankan `flutter analyze` dan `flutter test` penuh.

## 11. Teks sebagai sumber kebenaran

- [x] 11.1 Parser: terima daftar kategori (`CategoryAlias` dengan nama penuh dan kata unik per jenis) dan kenali kategori sesuai spek `line-entry-parser` (kecocokan paling kanan, bukan kata pertama, bukan kata rekening, jenis cocok, tanpa Admin Fee; nama beberapa kata seperti `food & drink`); tambahkan `categoryId` pada `EntryLine` dan daftar `highlights` (rentang rekening dan kategori terhadap teks asli, termasuk asal dan tujuan transfer). Test untuk semua skenario spek dan kasus tepi.
- [x] 11.2 Resolver: dalam mode eksplisit pakai kategori dari teks (menimpa saran), tanpa perubahan pada mode bawaan 4A. Test.
- [x] 11.3 Sederhanakan model layar: `CaptureLine{id, text}`; hapus `fromAccountId`/`toAccountId`/`accountId`/`categoryId`, `composeLineText`, `extractChipWord`, pengupasan chip pada Backspace, dan pilihan per-baris di controller; tambahkan fungsi murni `applyPick` (ganti kata sejenis yang dikenali atau sisipkan di kursor dengan spasi rapi). Hapus test yang tidak relevan, perbarui test controller.
- [x] 11.4 Widget: pewarnaan kata dikenali di dalam field (`buildTextSpan` dari `highlights`), hapus baris pilihan terpisah (`CaptureColoredText`) dan tata letak pilihan di bawah teks, status tetap di kanan; tombol pilihan menulis teks lewat `applyPick` (label = kata dikenali solid / saran redup bergaris putus), `adm` aktif bila baris terbaca transfer, teks contoh hanya di baris pertama sesi kosong. Test lebar nyata 390/320 termasuk teks membungkus dengan kata berwarna.
- [x] 11.5 Perbarui test layar penuh (alur: ketik atau ketuk saran lalu simpan), teks 5.3, `CLAUDE.md`, dan jalankan `flutter analyze` serta `flutter test` penuh.
