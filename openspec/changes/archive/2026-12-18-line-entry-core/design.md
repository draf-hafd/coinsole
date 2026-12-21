## Context

Lihat proposal.md. Form tambah lama (`TransactionFormSheet`, 503 baris) membuat satu transaksi per pengisian lewat `TransactionService.create` / `createTransfer`; `TransactionDao.createTransfer` sudah memakai `_db.transaction` (aman bersarang). Pencadangan ditandai lewat `autoBackupCoordinatorProvider.markDirty()` di `TransactionsController`. Skema versi 6; riwayat transaksi menyimpan `description`, `categoryId`, `accountId`, `linkedTransactionId` (biaya admin bertaut). Tabel `transactions` tidak punya indeks pada deskripsi.

## Goals / Non-Goals

**Goals:**
- Inti baris yang murni, deterministik, dan teruji rapat (parser dan resolver tanpa Flutter/Riverpod/database).
- Penyimpanan batch atomik yang memakai logika transaksi dan transfer yang sudah ada.
- Ingatan kategori tanpa perubahan skema.

**Non-Goals:**
- Layar, chip, dropdown, keyboard, extra-keys, atau titik masuk (change `terminal-capture-screen`).
- Restyle sheet edit (change berikutnya).
- Pengubahan skema, backup, wipe, atau Forgot PIN.

## Decisions

1. **Ingatan kategori = riwayat transaksi, bukan tabel `item_categories`.** Rencana awal (dokumen desain lama) memakai tabel baru di skema v7. Menurunkan saran dari transaksi terbaru bernama sama membuat saran otomatis ikut perubahan edit dan penghapusan kategori, dan menghindari migrasi, tab backup baru, serta penyesuaian `replaceAll`, `wipeAllData`, dan Forgot PIN. Biaya: bila semua transaksi bernama sama dihapus, ingatannya ikut hilang (diterima). Alternatif tabel eksplisit tetap bisa ditambahkan nanti tanpa mengubah antarmuka resolver.
2. **Kueri saran satu kali per sesi dan per nama:** `TransactionDao.suggestCategoryIds(List<({String key, String type})>)` mengembalikan peta `key|type → categoryId` dengan satu `SELECT` per pasangan unik (`LOWER(TRIM(description)) = ?`, `transaction_type = ?`, `linked_transaction_id IS NULL`, `category_id IS NOT NULL`, `ORDER BY id DESC LIMIT 1`). Penormalan spasi ganda dilakukan di Dart (kunci dinormalkan lebih dulu; deskripsi tersimpan tidak diubah, jadi kueri memakai `LOWER(TRIM(...))` dan pembanding yang dinormalkan sama seperti kasus dasar; kasus spasi ganda di tengah deskripsi tersimpan tidak dijamin cocok). Tanpa indeks baru; diukur pada data demo 192 transaksi dan dikaji ulang bila lambat.
3. **Parser murni:** `LineEntryParser.parse(String line, {required DateTime today, required List<AccountAlias> accounts})` mengembalikan `ParsedLine` bertipe tertutup (`BlankLine`, `DateLine`, `EntryLine`, `TransferLine`) dengan daftar `LineIssue`. `AccountAlias` = `{id, normalizedName, uniqueWords}` dihitung sekali oleh pemanggil dari rekening aktif (kata nama yang tidak muncul di rekening aktif lain). Tokenisasi berdasarkan spasi dengan `>` dipecah sebagai token sendiri.
4. **Nominal:** fungsi murni `parseAmount(String token)` → `double?`. Aturan berurutan: akhiran `jt`/`k` (desimal koma atau titik) → kalikan; tanpa akhiran: bila cocok `^\d{1,3}(\.\d{3})+$` → hapus titik; selain itu parse desimal (koma→titik) lalu bila `< 1000` kalikan 1000. Hasil `<= 0` atau lebih dari 12 digit → `null` (masalah tanpa harga).
5. **Resolver murni:** `LineEntryResolver.resolve(List<ParsedLine>, ResolveContext)` dengan `ResolveContext{today, startDate, accounts, categories, lastAccountId, suggestedCategoryIds, userCategoryByLine, userAccountByLine}` → `ResolvedSession{lines, readyCount, fixCount, net}`. Pemilihan pengguna (chip) disuntik lewat `userCategoryByLine`/`userAccountByLine` (indeks baris) agar UI hanya menyimpan pilihan, bukan logika.
6. **Rekening terakhir:** `TransactionDao.latestNonTransferAccountId()` (`WHERE transaction_type IN ('income','expense') AND account_id IS NOT NULL AND linked_transaction_id IS NULL ORDER BY id DESC LIMIT 1`) lalu divalidasi terhadap rekening aktif oleh resolver.
7. **Simpan batch atomik:** `TransactionService.saveEntries(List<EntryToSave>)` → `TransactionDao.createBatch` dalam satu `_db.transaction` yang memanggil logika `create`/`createTransfer` yang sama (bukan menyalin SQL). Gagal → lempar `Failure` dan transaksi DB di-rollback. `TransactionsController.saveEntries` memanggil service, lalu `ref.invalidate` provider turunan dan `markDirty()` satu kali bila minimal satu tersimpan.
8. **Lokasi berkas:** domain di `transactions/domain/models/line_entry.dart` (kelas data murni); parser dan resolver di `transactions/application/services/` tanpa Riverpod; metode DAO di `transaction_dao.dart`; repository meneruskan; tidak ada berkas presentation baru kecuali metode controller.

## Risks / Trade-offs

- Tebakan rekening pada kata pertama (transfer) dapat salah bila nama barang sama dengan nama rekening; mitigasi sudah di spek (`-` memaksa pengeluaran) dan chip dapat dikoreksi di layar.
- Saran kategori mengikuti transaksi terbaru, termasuk yang sengaja diubah sekali; "pilihan terakhir menang" memang perilaku yang diminta.
- `LOWER(TRIM(description))` tanpa indeks memindai tabel; aman untuk puluhan ribu baris lokal, tetapi perlu diukur bila data membesar.
- Hasil resolver bergantung pada urutan baris (rekening bawaan mengikuti baris sebelumnya); mengubah urutan baris mengubah hasilnya, sesuai spek.
