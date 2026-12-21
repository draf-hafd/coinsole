# SCREEN SPEC — Chart (`Analytics` — Phase 3)

- **Project**: `coinsole`
- **Frame Set in FigCraft**: `Chart / 1. Line (Year + By Account)` & `Chart / 2. Bar (Period + By Category)` (`P1` — Locked)
- **Viewport**: `390×844`
- **Surface Mode**: `Operate`
- **Palette**: **Deep Obsidian** (`#0E0E0F` canvas · `#171719` card surface · `#222225` gridlines/hairlines · `#2C2C30` subtle border · `#F0ECE4` primary · `#B0A898` secondary · `#968C82` muted · `#FFD65A` active toggle/accent · `#2EA043` Income · `#F06464` Expense)
- **Iconography**: `pixelarticons.com` (`Pixel.chevrondown`, `Pixel.cornerdownleft`) + 4-square Live Mini-Map Bento Menu (kotak **kiri-bawah** menyala kuning `#FFD65A`)
- **Primary User Goal**: Melihat tren arus kas (`Income vs Expense`), net cashflow + save rate, serta porsi pengeluaran terbesar per **Account** maupun per **Category** secara cepat dan tenang tanpa sumbu grafik yang terpotong atau kartu KPI yang sempit.

---

## Arsitektur Layar Chart
1. **Open Top Header (`50px`, sejajar Home & History)**
   - Kiri: **`Chart`** (`16px` `#F0ECE4`).
   - Kanan: Pemilih rentang **Open Typographic** **`Year ▾`** / **`Period ▾`** (`#FFD65A` + `Pixel.chevrondown`) untuk berpindah antara `Week / Month / Year / Period`.
2. **Open Receipt Hybrid Hero (Opsi 4 — terkunci, tanpa kotak kartu tambahan di `#0E0E0F`)**
   - Baris atas: `NET CASHFLOW · 2026` / `NET CASHFLOW · 25 NOV - 24 DEC` (kiri `#968C82`) · **`34% saved`** / **`60% saved`** (kanan `#2EA043`).
   - Headline: **`+Rp 57.416.000`** (`Year`) / **`+Rp 7.518.000`** (`Period`) (`23px` `#F0ECE4`, `tnum`).
   - Garis putus-putus struk halus (`#2C2C30`).
   - 2 baris ledger nominal penuh sejajar kiri-kanan:
     - `■ Income` (`#2EA043`) … **`+Rp 170.920.000`** / **`+Rp 12.500.000`**
     - `■ Expense` (`#F06464`) … **`-Rp 113.504.000`** / **`-Rp 4.982.000`**
3. **Kartu Grafik `Income vs Expense` (`#171719`, radius `2px`, padding `14×16`)**
   - Header: Legend `[■] In` (`#2EA043`) + `[■] Out` (`#F06464`) di kiri · segmented kecil **`Line | Bar`** di kanan (aktif kuning `#FFD65A`).
   - **Interactive Inspect Strip (`#222225`, 1 baris):** Menampilkan angka pasti titik/batang yang sedang diketuk (mis. `Nov 2026 · In +24,8jt · Out -14,2jt` atau `W2 · 2–8 Dec · In +1,5jt · Out -1,82jt`).
   - **Plot area bersih:** Label sumbu Y 1 baris (`30jt / 20jt / 10jt / 0`, tidak pernah wrap 2 baris), label sumbu X ringkas (`Jul Aug Sep Oct Nov Dec` atau `W1 W2 W3 W4`), garis grid tipis `#222225`, highlight vertikal tipis pada kolom terpilih, dan node kotak pixel pada `Line` / batang tajam pada `Bar`.
4. **Kartu `EXPENSE BREAKDOWN` dengan Bayer Pixel Dither Bar (`#171719`, radius `2px`)**
   - Header: `EXPENSE BREAKDOWN` (kiri `#968C82`) · toggle ringkas **`Account | Category`** (kanan).
   - Setiap baris memakai **Bayer Pixel Dither Progress Bar `8px`** (identik dengan `Budget` di Home — solid warna data meluruh 5 kolom titik ke raster `#34343A`) + nominal & persentase di kanan:
     - Mode **Account**: `BCA 50.3%`, `GoPay 19.1%`, `Cash 18.0%`, `DANA 12.6%`.
     - Mode **Category**: `Housing 47.6%`, `Meal 22.5%`, `Groceries 12.8%`, `Coffee 6.7%`.
5. **Single-Bar Bottom Chrome (`46px`)**
   - Prompt `$ ▮ add transaction... [↵]` + **4-Square Bento Menu** dengan **kotak kiri-bawah menyala kuning `#FFD65A`**.
