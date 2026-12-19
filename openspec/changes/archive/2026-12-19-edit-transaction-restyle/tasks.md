## 1. Pembersihan dan kerangka

- [x] 1.1 Jadikan `TransactionFormSheet` khusus edit: hapus mode tambah (`initialDate`, rekening bawaan, tombol cepat `+5K..`, `AmountSuggestionChips` dan `frequentAmountsProvider` bila tak terpakai), `show` mengembalikan `TransactionFormResult?` (`saved`/`deleted`), dan perbarui pemanggil di `transaction_screen.dart` (snackbar `Transaction deleted` untuk hasil `deleted`) serta test shell.
- [x] 1.2 Tulis ulang kerangka: `AppBottomSheetFrame(docked, trailing: AppSheetDeleteAction)`, hero (nominal bertanda + keterangan), kartu ledger berpemisah tipis per jenis (entri: Type/Account/Category/Date; transfer: From/To/Admin fee/Date), dan tombol `Save Changes`. Test lebar 390 dan 320 serta tinggi layar kecil (tombol simpan tidak terpotong).

## 2. Pilihan dan simpan

- [x] 2.1 Pemilih: `Type` (Expense/Income, transfer terkunci, ganti jenis mengosongkan kategori), daftar rekening dan kategori (reuse daftar pilihan bersama, kategori difilter jenis dan both tanpa Admin Fee, rekening aktif + arsip yang dipakai, `To` tanpa asal), dan pemilih tanggal. Test.
- [x] 2.2 Simpan dan validasi (nominal, kategori, rekening, asal/tujuan, kegagalan simpan lewat snackbar) memakai `edit`/`editTransfer`; hapus dari header dengan konfirmasi dan hasil `deleted`. Test semua skenario spek, termasuk rekening arsip, transaksi lama tanpa rekening, dan transfer dengan biaya admin.

## 3. Penyuntingan langsung

- [x] 3.1 Mode edit nominal, keterangan, dan biaya admin (garis fokus emas, kursor blok, `×`, ledger meredup, `Done`), memakai keyboard sistem (`TextInputType.number`/teks) sebagai langkah antara. Test.
- [x] 3.2 Buat `AppNumpad` murni (`000`, `k`, `jt`, `Done`, keypad 3 x 4, hapus mundur, batas digit) dengan test widget, lalu ganti keyboard numerik sistem pada mode nominal dan biaya admin dengan numpad ini. Test lebar nyata 390/320.

## 4. Penyesuaian dari uji manual

- [x] 4.4 Ubah pemilih `Type` menjadi dropdown kecil yang menempel di baris (bukan sheet), berisi Expense dan Income dengan kotak berwarna (merah `AppColors.expense`, hijau `AppColors.income`), dan tampilkan kotak berwarna yang sama pada nilai `Type` di ledger. Perbarui test.
- [x] 4.5 Chevron di baris `Type` berbalik arah (animasi singkat seperti chevron lain) selama dropdown terbuka dan kembali saat menutup. Perbarui test.

## 5. Penutup

- [x] 5.1 Perbarui `CLAUDE.md` (sheet edit khusus edit, `AppNumpad`) dan jalankan `flutter analyze` serta `flutter test` penuh.
- [x] 5.2 Bandingkan render dengan `05_edit_flow.png` (empat frame) dan catat selisih.
- [x] 5.3 Uji manual pengguna di perangkat: edit pengeluaran dan transfer dari History, ganti jenis, rekening, kategori, tanggal, sunting nominal dengan numpad, sunting keterangan, ubah biaya admin, hapus dari header (batal dan konfirmasi), serta edit dari biaya admin tertaut.
