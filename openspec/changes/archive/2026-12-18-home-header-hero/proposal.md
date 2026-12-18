## Why

Fase 3 redesign: Home masih memakai tata letak lama (header judul + tombol lock, kartu `PERIOD` penuh lebar, hero berbentuk kartu bergaris). Handoff `02_home_flow.png` meminta header terbuka dengan pemilih periode tipografis, hero tanpa kartu, bar hari berdither, dan satu baris ringkasan In/Out/Saved. Fase ini dibagi dua: 3A (header + hero, change ini) dan 3B (kartu Accounts, Budget, Recent).

## What Changes

- Header Home: label brand `~$ coinsole.log` (huruf kecil, satu baris, tidak membungkus) di kiri; pemilih periode terbuka di kanan (nama periode emas 12px + rentang tanggal muted 10px + chevron emas). Tombol lock dihapus dari header Home (Lock App tetap ada di Settings dan di grid bento).
- Kartu `PERIOD` penuh lebar dihapus dari Home; pemilih periode di header membuka sheet pemilihan periode yang sudah ada tanpa perubahan isi.
- Hero tanpa permukaan kartu: baris judul + `Day N / M`, nominal besar dengan ikon mata di sisi kanan nominal, subline, `AppDitherBar` sebagai bar hari, dan satu baris ringkasan `In` / `Out` kiri serta `Saved` kanan dengan pemformat ringkas tanpa `Rp` (`+12,5jt`, `-4,98jt`, `600k/1jt`).
- Blok INCOME/EXPENSE dua kolom dan baris SAVINGS terpisah diganti oleh baris ringkasan tunggal itu.
- Margin horizontal Home 22 dan jarak antarbagian mengikuti mockup; token global `AppSpacing.screen` tidak diubah.
- Pemformat baru `CurrencyFormatter.compactBare` (tanpa `Rp` dan spasi); `CurrencyFormatter.compact` tidak diubah.
- Perilaku hero per mode periode (berjalan, lewat, belum mulai, tanpa periode, semua periode), privasi angka, dan aturan tampil Saved tetap sama; hanya bentuk tampilannya yang berubah.

## Capabilities

### New Capabilities
- `home-dashboard`: tata letak header Home, pemilih periode di header, bentuk hero tanpa kartu, baris ringkasan In/Out/Saved, dan margin Home.

### Modified Capabilities
- `period-budget`: requirement hero card mengikuti periode (rujukan ke filter periode berubah menjadi pemilih di header) dan privasi angka (mencakup baris ringkasan).
- `period-savings`: baris SAVINGS di hero card menjadi bagian `Saved` pada baris ringkasan.

## Impact

- Kode: `features/dashboard/presentation/screens/dashboard_screen.dart`, `widgets/period_filter_card.dart` (menjadi pemilih header), `features/budgets/presentation/screens/widgets/allowance_hero_card.dart`, `core/utils/currency_formatter.dart`.
- Test: hero card, dashboard, pemilih periode, pemformat.
- Tidak ada perubahan skema, provider data, atau perhitungan sisa per hari. Kartu Accounts, Budget, Recent tidak disentuh (fase 3B).
