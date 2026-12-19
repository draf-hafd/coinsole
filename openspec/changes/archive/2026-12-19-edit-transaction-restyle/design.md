## Context

Lihat proposal.md. `TransactionFormSheet` (503 baris) adalah satu form untuk tambah dan edit; setelah layar `new entries` (`/capture`), mode tambah tidak punya titik masuk lagi. Pemanggil edit: `transaction_screen.dart` (`_open`, termasuk biaya admin yang membuka transfer induk) dan satu test shell. Logika penyimpanan sudah ada: `TransactionsController.edit`, `editTransfer`, `delete`. `AmountEditingController` (`amount`, `add`, `appendThousand`, `maxDigits`) sudah menangani nominal. Komponen sheet docked tersedia (`AppBottomSheetFrame(docked, trailing)`, `AppSheetDeleteAction`, `AppSheetFormBody`, `showAppConfirm`), dan daftar pilihan berwarna dibuat di `CapturePickerList`. Rujukan visual: `05_edit_flow.png` (empat frame: entri, transfer, nominal disunting, keterangan disunting) dan `edit-transaction.spec.md`.

## Goals / Non-Goals

**Goals:**
- Sheet edit bergaya Open Hero × Receipt Ledger dengan penyuntingan langsung nominal dan keterangan.
- Numpad gelap sebagai komponen bersama yang murni.
- Perilaku simpan, validasi, dan hapus tidak mundur dari yang sekarang.

**Non-Goals:**
- Layar tambah (`/capture`) dan logika penyimpanan transaksi.
- Perubahan skema atau controller transaksi.
- Ubah jenis antara entri dan transfer, atau pengeditan transaksi `adjustment` (tetap konfirmasi hapus di History).

## Decisions

1. **Sheet khusus edit.** `TransactionFormSheet` ditulis ulang tanpa mode tambah: parameter `existing` menjadi wajib, `initialDate`, `_applyDefaultAccount`, tombol cepat `+5K..`, dan `AmountSuggestionChips` dihapus (`amount_suggestion_chips.dart` dan `frequentAmountsProvider` dihapus bila tidak ada pemakai lain; layanan `frequentAmounts` tetap karena di luar cakupan). `show` mengembalikan `Future<TransactionFormResult?>` (`saved`, `deleted`) agar History dapat menampilkan snackbar.
2. **Kerangka:** `AppBottomSheetFrame(docked: true, title: 'Edit entry' | 'Edit transfer', trailing: AppSheetDeleteAction, maxHeightFactor: 0.92)`; isi `Column[Hero, Ledger, Spacer, Dock]` dengan tinggi awal sekitar 66% (diperbesar saat numpad atau keyboard naik). `Dock` = tombol `Save Changes` atau, saat menyunting, tray numpad/keyboard.
3. **Hero:** nominal `numericXl` dengan tanda di depan (`−`, `+`, `→`) dan keterangan di bawahnya (`bodySecondary`; `Add description...` redup). Keduanya terbungkus `InkWell` yang mengubah mode edit.
4. **Mode edit satu enum** `_Editing { none, amount, description, fee }`: `amount` dan `fee` menampilkan `AppNumpad` terikat ke `AmountEditingController` masing-masing (garis fokus emas, kursor blok emas berkedip, tombol `×` mengosongkan); `description` memfokuskan `TextField` satu baris (`keyboardAppearance: dark`, aksi `done`) dengan garis emas. Selama mode edit ledger berdaya `Opacity(0.45)` dan `IgnorePointer`.
5. **Ledger:** `AppListCard`-serupa (`surface`, pemisah `surfaceVariant`) berisi `_LedgerRow(label, value, onTap)`; nilai rekening dan kategori berupa teks berwarna (`readableOn`), tanggal `d MMM yyyy`, biaya admin `Rp x` atau `—`. Entri: `Type`, `Account`, `Category`, `Date`; transfer: `From`, `To`, `Admin fee`, `Date` (`To` bertanda `→` emas).
6. **Pemilih:** `Type` memakai daftar dua item; `Account`/`From`/`To`/`Category` memakai sheet daftar docked bertumpuk di atas sheet edit (`showAppBottomSheet` + `AppBottomSheetFrame(docked)`) dengan isi `CapturePickerList` (dipindah/diganti nama menjadi daftar pilihan bersama di `transactions/presentation/screens/widgets/`). Kategori difilter menurut jenis (`type == jenis || both`, tanpa Admin Fee); rekening = aktif + arsip yang dipakai transaksi itu (aturan `_accountOptions` yang ada); `To` tidak memuat asal. Mengganti jenis mengosongkan kategori; mengganti asal mengosongkan tujuan bila sama.
7. **`AppNumpad` (core/widgets, murni):** `AppNumpad({required AmountEditingController controller, required VoidCallback onDone})`; baris utilitas `000` (`appendThousand`), `k` (nominal x 1.000), `jt` (nominal x 1.000.000), `Done`; keypad 3 x 4 (`00` menambahkan dua digit); hapus mundur membuang satu digit; menghormati `maxDigits`. Latar tray `AppColors.keyboardTray`. Diuji sebagai widget terpisah.
8. **Simpan dan validasi:** logika `_submit` yang ada dipertahankan (validasi nominal, kategori, rekening, asal/tujuan; `edit`/`editTransfer`) dengan pesan lewat snackbar (tidak lagi `Form` + `validator`); `Navigator.pop(saved)` saat berhasil.
9. **Hapus:** ikon di header memanggil `showAppConfirm` (`Delete transaction?`, `Delete` danger) lalu `controller.delete(id)`; berhasil → `pop(deleted)`; gagal → snackbar dan sheet tetap. `transaction_screen.dart` menampilkan snackbar `Transaction deleted` berdasarkan hasil `deleted` dan tetap memakai alur hapus geser yang sudah ada.
10. **Numpad kustom dapat dipotong:** `AppNumpad` dikerjakan di grup terpisah setelah sheet berfungsi dengan keyboard numerik sistem (`TextInputType.number`) sebagai langkah antara, sehingga bila ada kendala hasil antara tetap dapat dipakai.

## Risks / Trade-offs

- Menulis ulang sheet berarti banyak test lama (`transaction_form_sheet_test.dart`, ~20 kasus) ditulis ulang; perilaku inti (validasi, transfer, rekening arsip, rekening tanpa akun lama) harus tetap tercakup.
- Sheet bertumpuk (daftar pilihan di atas sheet edit) dapat membingungkan tombol kembali dan keyboard; mitigasi: tutup mode edit sebelum membuka daftar dan uji alur kembali.
- Tinggi sheet berubah saat numpad atau keyboard naik; layar kecil (320 x 568) perlu diuji agar `Save Changes` tidak terpotong.
- Menghapus tombol cepat nominal dan saran nominal menghilangkan jalan pintas yang dipakai pengguna lama; digantikan numpad dengan `000`, `k`, `jt`.
