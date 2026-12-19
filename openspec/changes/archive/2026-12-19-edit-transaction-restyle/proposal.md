## Why

Sheet edit transaksi (`TransactionFormSheet`) masih berupa form bertumpuk gaya lama (tombol jenis, field bergaris, dropdown, tombol cepat `+5K`, tombol batal). Setelah layar `new entries` menggantikan form tambah, sheet ini hanya dipakai untuk mengedit, dan handoff (`05_edit_flow.png`, `edit-transaction.spec.md`) meminta tampilan yang menyatu dengan Home dan History: nominal besar terbuka, kartu ledger berpemisah tipis, dan penyuntingan nominal atau keterangan langsung di tempat.

## What Changes

- Sheet edit memakai varian `docked`: header `[×]`, judul `Edit entry` atau `Edit transfer`, dan ikon hapus; di bawahnya nominal besar terbuka (`− Rp 67.000`, `→ Rp 500.000`) dengan keterangan di bawahnya, lalu satu kartu ledger berpemisah tipis, dan tombol emas `Save Changes`.
- Kartu ledger: entri berisi `Type` (Expense atau Income), `Account`, `Category`, `Date`; transfer berisi `From`, `To`, `Admin fee`, `Date`. Memilih rekening, kategori, atau jenis lewat daftar; tanggal lewat pemilih tanggal.
- Penyuntingan langsung: mengetuk nominal memunculkan numpad gelap (`000`, `k`, `jt`, `Done`, keypad 3×4) dengan ledger meredup; mengetuk keterangan memunculkan keyboard sistem dengan `Done`; mengetuk `Admin fee` menyunting biaya dengan numpad yang sama.
- Hapus dari header sheet dengan konfirmasi.
- Sheet hanya untuk edit: mode tambah, tombol cepat nominal, saran nominal, dan tombol batal dihapus.
- Komponen baru `AppNumpad` di `core/widgets` (murni, tanpa Riverpod).

## Capabilities

### New Capabilities
- `transaction-edit`: sheet edit transaksi (struktur, hero, ledger, penyuntingan langsung, simpan, hapus, validasi).

### Modified Capabilities
- `shared-ui`: komponen numpad gelap.

## Impact

- Kode: `features/transactions/presentation/screens/widgets/transaction_form_sheet.dart` (ditulis ulang), `core/widgets/app_numpad.dart` (baru), pemanggil di `transaction_screen.dart` (hasil `saved`/`deleted`), `amount_suggestion_chips.dart` dan tombol cepat dihapus bila tidak terpakai.
- Test: `transaction_form_sheet_test.dart` ditulis ulang; test numpad baru.
- Tidak ada perubahan skema, layanan, atau controller transaksi (`edit`, `editTransfer`, `delete` dipakai apa adanya).
