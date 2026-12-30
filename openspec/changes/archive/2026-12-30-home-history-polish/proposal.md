# Proposal: home-history-polish

## Why

Hero Home untuk periode yang sudah lewat menonjolkan rata-rata pengeluaran, sedangkan hasil periodenya hanya teks kecil `over by` tanpa penjelasan asal angkanya. Kartu Accounts di bawahnya menampilkan saldo hari ini, bukan saldo di akhir periode itu. Selain itu History dibuka pada satu periode penuh padahal yang paling sering dilihat adalah hari ini, dan setiap sentuhan memunculkan kotak putih bawaan Flutter yang tidak cocok dengan tampilan aplikasi.

## What Changes

- Periode yang sudah lewat menampilkan hasil akhirnya sebagai angka utama: sisa, atau `Over by` bila pengeluaran ditambah target tabungan melebihi uang periode; disertai pengeluaran terhadap jatah belanja dan rata-rata per hari.
- Kartu Accounts menampilkan saldo di akhir periode itu dengan penanda tanggalnya.
- `History ›` dari periode yang sudah lewat membuka History pada periode itu.
- History dibuka pada `Day` hari ini. Membuka pencarian saat rentang `Day` memperluas rentang ke periode berjalan, dan menutupnya mengembalikan hari itu.
- Efek percikan dan sorotan putih dimatikan di seluruh aplikasi, diganti isi yang meredup saat ditekan.
- Tidak berubah: rumus sisa periode, `All Periods`, periode tanpa uang, angka di grid bento, dan data.

## Capabilities

### New Capabilities

Tidak ada.

### Modified Capabilities

- `home-dashboard`: hero periode yang sudah lewat dan saldo rekening di akhir periode.
- `period-budget`: isi hero untuk periode yang sudah lewat.
- `history-screen`: rentang bawaan `Day` dan rentang pencarian.
- `shared-ui`: umpan balik tekan.

## Impact

- `features/budgets` (`allowance_hero_card.dart`), `features/accounts` (DAO, repository, service, state, `accounts_card.dart`), `features/transactions` (`transaction_state.dart`, widget History), `core/theme/app_theme.dart`, satu widget baru di `core/widgets/`, dan sekitar 45 pemakaian `InkWell`.
- Tanpa paket baru, perubahan database, atau perubahan backup.
