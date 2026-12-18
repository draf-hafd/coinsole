## Why

Handoff Home kini memuat frame `Home / 4. Period Picker Sheet` di `02_home_flow.png`. Sheet pemilih periode saat ini masih bergaya lama (kartu melayang, tile bergaris emas, urutan tahun menaik, rentang tanggal ISO `2026-11-25 → 2026-12-24`, tanpa nominal gaji, tanpa jalan ke pengelolaan periode). Spec Home hanya menyebut "sama seperti sebelumnya", jadi bentuk sheet ini belum punya kontrak.

## What Changes

- Sheet pemilih periode memakai varian `docked`: header `[×]`, judul `Select period` di tengah, dan tautan teks `Manage` di kanan; layar Home di belakangnya diredupkan sekitar 68%.
- Kartu mode cepat berisi dua baris berpemisah tipis: `Current Period` (ikon kalender, sublabel `Auto · matches today's date`) dan `All Periods` (sublabel `Combined across all periods`); baris terpilih bernuansa emas redup dengan centang emas.
- Chip tahun berurutan dari yang terbaru (`2026`, `2025`, `2024`), yang aktif berlatar emas redup dan berbingkai emas.
- Daftar periode pada tahun terpilih dalam satu kartu berpemisah tipis: nama periode (+ lencana `CURRENT` untuk periode yang mencakup hari ini), rentang `25 Nov – 24 Dec`, dan gaji ringkas di kanan (`Rp 12,5jt`, atau `—` bila kosong); urut dari yang terbaru.
- `Manage` menutup sheet lalu membuka sub-view Salary Periods.
- Header sheet `docked` menerima aksi kanan berupa tautan teks (bukan hanya tombol 32 x 32) dengan judul tetap di tengah.
- Perilaku pemilihan tidak berubah: memilih baris langsung menerapkan dan menutup sheet; Auto, All, dan periode spesifik tetap sama; keadaan memuat dan gagal tetap ada.

## Capabilities

### New Capabilities
<!-- tidak ada -->

### Modified Capabilities
- `home-dashboard`: kontrak sheet pemilih periode (requirement baru) dan skenario pembukaan sheet.
- `shared-ui`: header sheet `docked` mendukung aksi kanan berupa tautan teks.

## Impact

- Kode: `features/dashboard/.../widgets/period_selector.dart` (sheet), `core/widgets/app_bottom_sheet.dart` (header), pemanggilan `showAppBottomSheet` (redup latar).
- Test: `period_selector_test.dart`, `app_bottom_sheet_test.dart`.
- Tidak ada perubahan data, provider `selectedPeriodProvider`/`effectivePeriodProvider`, atau layar Salary Periods.
