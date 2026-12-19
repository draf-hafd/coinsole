## Context

Lihat proposal.md. Field baris (`capture_line_tile.dart`) memakai `FilteringTextInputFormatter.deny(RegExp(r'[\r\n]'))`; karena Return pada keyboard memicu `onSubmitted` (field multi-baris dengan `keyboardType: text`), karakter baris baru hanya masuk lewat tempelan, sehingga formatter itu justru membuang pemisah baris pada tempelan. Model baris sudah hanya `{id, text}` dengan penguraian dari teks, sehingga memecah tempelan menjadi banyak baris cukup membuat `CaptureLine` baru.

## Goals / Non-Goals

**Goals:**
- Tempel banyak baris menjadi banyak entri tanpa mengubah cara kerja parser atau resolver.
- Petunjuk kontekstual sederhana yang diturunkan dari status baris yang sudah ada.

**Non-Goals:**
- Popover saran saat mengetik dan saran `> transfer` di extra-keys.
- Perubahan aturan parser, resolver, atau penyimpanan.

## Decisions

1. **Fungsi murni `splitPaste(before, pasted, after)`** → `PasteResult{List<String> lines, int focusLine, int cursor}`: normalkan `\r\n` dan `\r` menjadi `\n`, pecah, ganti tab dengan spasi, buang segmen kosong (tetapi bila hanya ada satu segmen, kembalikan satu baris `before + segmen + after`); segmen pertama digabung dengan `before`, segmen terakhir dengan `after`, kursor di akhir segmen terakhir sebelum `after`. Diuji unit.
2. **Pemfilter tempelan:** ganti `deny([\r\n])` dengan formatter yang membiarkan karakter baris baru lolos hanya bila `newValue` bertambah lebih dari satu karakter (tempelan), selain itu membuang karakter baris baru seperti sekarang (menjaga Enter dari keyboard perangkat keras tetap tidak menyisipkan baris). `_onChanged` mendeteksi `\n` pada nilai, memanggil `controller.paste(lineId, before, pasted, after)` dengan bagian dihitung dari seleksi sebelum perubahan, lalu mengembalikan field ke teks baris yang sudah digabung.
3. **`CaptureController.paste(...)`:** memakai `splitPaste`, mengganti teks baris aktif dan menyisipkan baris baru berikutnya dengan `CaptureLine(id: _nextId++)`, lalu `_commit(next, focus: id baris terakhir)` sehingga resolusi, saran kategori, dan preview berjalan seperti biasa.
4. **Petunjuk kontekstual:** fungsi murni `captureHintFor(ResolvedLine?, ParsedLine?)` → `String?` (status `needTarget` dari baris yang hanya berisi nama rekening, `needCategory`, `needAccount`; selain itu null). `CaptureEditor` menampilkan `Padding` + `Text(hint, style: AppTextStyles.meta, color textMuted)` tepat di bawah baris berfokus; teks membungkus dengan `softWrap`. Teks dalam bahasa Inggris mengikuti antarmuka.
5. **Tanpa perubahan model atau layanan:** semua perubahan di `presentation` dan fungsi murni baru di `application/services/` atau berkas util layar.

## Risks / Trade-offs

- Formatter yang membedakan "tempelan" dari "ketikan" lewat selisih panjang adalah heuristik; tempelan satu karakter tidak mungkin mengandung pemisah baris yang berarti, dan input method yang menyisipkan beberapa karakter sekaligus (misalnya koreksi otomatis) tidak membawa karakter baris baru, jadi risikonya rendah.
- Tempelan sangat besar (ratusan baris) membuat banyak field sekaligus; batas pengaman 300 baris diterapkan dengan memotong sisanya dan menampilkan snackbar.
