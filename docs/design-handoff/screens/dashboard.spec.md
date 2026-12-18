# SCREEN SPEC — Home (`Dashboard` — Locked)

- **Project**: `coinsole`
- **Frame Set in FigCraft**: `Home / 1. Default (Closed)`, `Home / 2. Bento 2×2 Menu Open`, `Home / 3. Accounts Expanded`, & `Home / 4. Period Picker Sheet` (`P1` — Locked)
- **Viewport**: `390×844`
- **Surface Mode**: `Operate`
- **Palette**: **Deep Obsidian** (`#0E0E0F` canvas · `#171719` surface · `#222225` elevated · `#2C2C30` border · `#F0ECE4` primary · `#B0A898` secondary · `#968C82` muted · `#FFD65A` accent)
- **Primary User Goal**: Melihat sisa jatah harian (`Today's allowance`), saldo rekening, laju budget, dan 3 transaksi terakhir ala struk dalam satu pandangan yang **tenang, dalam, dan tidak ramai**, lalu masuk ke `new entries` atau berpindah halaman lewat 1 bar tunggal di bawah.

---

## Arsitektur Layar Home (Terkunci)
1. **Open Top Header (`52px`, langsung di atas `#0E0E0F`, tanpa bar border & tanpa kotak pill)**
   - Kiri: **`~$ coinsole`** (`18px` Medium `#F0ECE4`) — header terminal untuk brand baru **`Coinsole`** (`Coin` + `Console`).
   - Kanan: Pemilih periode **Open Typographic** (tanpa kotak pill) — **`December 2026`** (`12px` `#FFD65A`) + sub-label rentang periode gajian **`25 Nov - 24 Dec`** (`10px` `#968C82`) rata kanan, didampingi `Icon-Gold/ChevronDown` (`Pixel.chevrondown`).
   - **Keamanan (Lock PIN):** Dipindah dari header Home ke tab `Settings` (`Security`: **`Lock App`** manual, **`Auto-lock`** saat keluar app atau diam beberapa menit, dan **`Reset PIN`**) + pintasan cepat `Lock app (PIN)` di dalam 2×2 Bento Menu.
2. **Hero Terbuka — `Today's allowance` (tanpa kartu kotak)**
   - Baris atas: `Today's allowance` (kiri) · **`Day 13 / 30`** (kanan `#968C82`).
   - Headline: **`Rp 362.111 / day`** (`24px` `#F0ECE4`, `tnum`) + ikon mata sembunyikan nominal (`Icon/Eye` `24×24` `Pixel.eye`) tepat di sebelah kanan nominal.
   - Subline: `18 days left · Rp 6.518.000 left` (`#B0A898`) + **Bayer Pixel Dither Progress Bar** `8px` (`#FFD65A` solid meluruh 5 kolom titik ke raster `#34343A`).
   - 1 baris kompak terbuka (`Opt F`): kiri `■ In +12,5jt` (`#2EA043`) & `■ Out -4,98jt` (`#F06464`) · kanan `■ Saved 600k/1jt` (`#FFD65A`).
3. **Panel `Accounts · 5` (`#171719`, radius `2px`, tanpa border)**
   - Atas: `Accounts · 5` | **`Rp 19.762.000 ▾`** (ketuk untuk expand ke saldo detail per akun).
   - Bawah *(Collapsed)*: 1 baris chip akun data-tinted (`bca`, `jago`, `gopay`, `dana`, `cash`).
   - State *Expanded* (`Home / 3. Accounts Expanded`): Chevron berubah menjadi `▴`, chip diganti 5 baris detail saldo per akun (`BCA Rp 8.450.000`, `Bank Jago Rp 5.200.000`, `GoPay Rp 3.120.000`, `DANA Rp 1.842.000`, `Cash Rp 1.150.000`) dengan indikator kotak pixel warna data + `›` menuju `Account Detail`.
4. **Panel `Budget · 3` (`#171719`, radius `2px`, tanpa border)**
   - Atas: `Budget · 3` | `Edit ›` (`#968C82`).
   - 3 baris kategori dengan **Bayer Pixel Dither Progress Bar** `8px` (warna lembut kategori meluruh 5 kolom titik ke raster `#34343A`) + **vertical pace marker** putih `#F0ECE4` (`12px`): `Housing` (`2,37jt / 2,5jt · 95%`), `Meal` (`1,12jt / 1,5jt · 75%`), `Coffee` (`335k / 500k · 67%`).
5. **Panel `RECENT` — Gaya `LIVE RECEIPT PREVIEW` (`#171719`, radius `2px`, tanpa border)**
   - Header: `RECENT` (kiri) · `History ›` (kanan `#968C82`), dipisah garis putus-putus struk `- - - - - - -`.
   - Maksimal **3 baris 2-lapis** persis seperti `LIVE RECEIPT PREVIEW` di `V3`:
     - `Ramen · 12/06` / `Meal · DANA` — `-67.000`
     - `Kopi · 11/06` / `Coffee · GoPay` — `-18.000`
     - `Nasi uduk · 11/06` / `Meal · Cash` — `-25.000`
6. **Single-Bar Bottom Chrome (`46px`, tanpa navbar 4-tab bertumpuk)**
   - **Kiri (`fill`):** Bar prompt **`$ ▮ add transaction...  [↵]`** (`#171719`, border `1.5px #2C2C30`, tombol kuning `↵`) — ketuk langsung membuka layar `new entries` + keyboard naik.
   - **Kanan (`46×46px`):** **Tombol Bento 4-Kotak (Live Mini-Map)** — 4 kotak pixel 2×2 (bukan ikon `+`!). 1 kotak menyala kuning `#FFD65A` sesuai halaman aktif (kiri-atas = `Home`, kanan-atas = `History`, kiri-bawah = `Chart`, kanan-bawah = `Settings`).
   - **State Terbuka (`Home / 2. Bento 2×2 Menu Open`):** Tombol berubah menjadi **`[ × ]`** kuning dan memunculkan **2×2 Command Grid** tepat di atas jempol (`Home · Rp 362k/day`, `History · 14 entries`, `Chart · 67% pace`, `Settings · accounts · pin`) + footer `Lock app (PIN)` & `swipe bar ↔ switch`.
7. **Period Picker Bottom Sheet (`Home / 4. Period Picker Sheet` — `period_selector.dart`)**
   - Dibuka saat mengetuk pemilih periode **`December 2026 / 25 Nov - 24 Dec ▾`** di kanan atas Home (chevron berputar `▴`, layar Home diredupkan `68%`).
   - Template bottom sheet seragam (`#0E0E0F`, top radius `14px`, border atas `1.5px #2C2C30`, handle `36×3`, header `[×]` · **`Select period`** · `Manage`).
   - **Quick Mode Card (`#171719`, 2 baris hairline):**
     - **`Current Period`** (terpilih default `AutoPeriod`: aksen latar `#1D1A12`, `Pixel.calendar` `#FFD65A`, sublabel `Auto · matches today's date`, ikon centang `Pixel.check` `#FFD65A`).
     - **`All Periods`** (`Pixel.menu` `#968C82`, sublabel `Combined across all periods`).
   - **Year Filter Chips:** `2026` (aktif `#332B14` / border `#FFD65A`) · `2025` · `2024`.
   - **Daftar Periode Tahun Terpilih (`#171719`, hairline `#222225`, scrollable):** `December 2026` + badge **`CURRENT`** (`25 Nov – 24 Dec`), `November 2026` (`25 Oct – 24 Nov`), `October 2026` (`25 Sep – 24 Oct`), `September 2026` (`25 Aug – 24 Sep`).
