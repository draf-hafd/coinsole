## Why

PIN hanya mengunci aplikasi saat dibuka dingin atau saat `Lock App` diketuk. Selama proses masih ada di memori, kembali dari background tidak meminta PIN lagi, jadi data keuangan terbuka bila ponsel dipinjam atau ditinggal. Baris `Auto-lock` di Settings sudah ada sebagai penanda tempat (redup, nilai `Off`, tidak bisa diketuk) dan handoff desain menetapkan pilihannya: `Immediately`, `After 1 min`, `After 5 min`, `Off`.

## What Changes

- Aplikasi dikunci otomatis saat kembali dari background setelah batas waktu yang dipilih pengguna: `Immediately` mengunci begitu aplikasi masuk background, `1 min` dan `5 min` mengunci bila selisih waktu mencapai batas, `Off` tidak pernah mengunci otomatis.
- Pilihan disimpan di preferensi lokal; nilai awal `After 1 min`, termasuk untuk pengguna yang sudah punya PIN.
- Auto-lock hanya berlaku bila PIN sudah diatur, dan tidak mengunci selama alur login Google untuk backup.
- Baris `Auto-lock` di kartu Security menjadi aktif: nilai emas dengan chevron, mengetuknya membuka sheet `docked` berisi empat pilihan. Baris disembunyikan bila PIN belum diatur.
- Sheet `docked` boleh berupa sheet pilihan tanpa tombol utama.

## Capabilities

### New Capabilities
- `auto-lock`: pilihan batas waktu, penguncian saat kembali dari background, dan pengecualian alur login Google.

### Modified Capabilities
- `settings-hub`: baris `Auto-lock` aktif dengan sheet pilihan, tersembunyi tanpa PIN.
- `shared-ui`: sheet `docked` boleh tanpa tombol utama bila isinya pilihan yang langsung berlaku.

## Impact

- `lib/main.dart` (observer lifecycle), fitur `auth` (aturan murni `shouldLock`, layanan dan pengontrol pengaturan, penanda lewati-kunci), `lib/features/settings/.../settings_screen.dart` (baris dan sheet pilihan), `lib/core/cache/cache_store.dart` (satu kunci preferensi), pemanggil login Google di fitur backup.
- Tidak ada perubahan skema database. Test: logika murni, lifecycle di tingkat widget, baris dan sheet Settings, serta pembaruan test `Auto-lock` lama.
