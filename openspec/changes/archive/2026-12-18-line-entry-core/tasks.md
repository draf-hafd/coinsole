## 1. Model dan pembaca baris

- [x] 1.1 Tambah model murni `line_entry.dart` (`ParsedLine` bertipe tertutup, `LineIssue`, `AccountAlias`, `ResolvedLine`, `ResolvedSession`, `EntryToSave`) tanpa Flutter/Riverpod/Drift.
- [x] 1.2 Tulis `parseAmount` dan tokenizer, lalu `LineEntryParser` (jenis baris, tanggal, penanda jenis, nominal, rekening, transfer, `adm`) sesuai spek `line-entry-parser`. Unit test memakai semua contoh di spek ditambah kasus tepi (`bca>gopay 100`, `+gaji 5jt`, `18.500`, `1.5jt`, `1500`, `0`, angka tunggal, token ambigu, `- cash 50 gopay`).

## 2. Penentu hasil sesi

- [x] 2.1 Tulis `LineEntryResolver`: tanggal blok dan tanggal awal sesi, rekening bawaan (baris sebelumnya, riwayat, rekening aktif pertama, `perlu rekening`), saran kategori dengan aturan kecocokan jenis, status baris, hitungan siap/perlu diperbaiki, dan net sesi sesuai spek `line-entry-resolution`.
- [x] 2.2 Unit test resolver: dua blok tanggal, judul tidak valid, rekening mengikuti baris sebelumnya, kategori tidak cocok, pilihan pengguna menimpa saran, hitungan sesi, net dengan dan tanpa biaya admin.

## 3. Data dan simpan

- [x] 3.1 Tambah `TransactionDao.suggestCategoryIds` dan `latestNonTransferAccountId` (meneruskan lewat repository dan service) dengan test database dalam memori: kecocokan huruf besar/kecil, jenis, biaya admin tidak ikut, id terbesar menang, kategori yang dihapus.
- [x] 3.2 Tambah `TransactionDao.createBatch` / `TransactionService.saveEntries` (atomik) dan `TransactionsController.saveEntries` (invalidate state turunan dan `markDirty` sekali). Test: semua siap, sebagian, nol baris, gagal di tengah tidak menyimpan apa pun, transfer dengan dan tanpa biaya admin, ingatan kategori setelah simpan.

## 4. Penutup

- [x] 4.1 Perbarui `CLAUDE.md` (domain/application baris, tanpa tabel baru, skema tetap 6).
- [x] 4.2 Jalankan `flutter analyze` dan `flutter test` penuh; pastikan tidak ada perubahan pada `core/database` dan tidak ada berkas presentation baru.
