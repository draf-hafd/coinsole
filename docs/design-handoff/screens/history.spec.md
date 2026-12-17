# SCREEN SPEC — History (`Transactions` — Phase 3)

- **Project**: `coinsole`
- **Frame Set in FigCraft**: `History / 1. Default (Heatmap + Feed)`, `History / 2. Day Mode (Sun, 6 Dec)`, `History / 3. Search Active`, `History / 4. Swipe-to-Delete (Reveal)`, & `History / 5. Delete Confirm` (`P1` — Locked)
- **Viewport**: `390×844`
- **Surface Mode**: `Operate`
- **Palette**: **Deep Obsidian** (`#0E0E0F` canvas · `#171719` card surface · `#222225` empty cell / hairline · `#2C2C30` subtle border · `#F0ECE4` primary · `#B0A898` secondary · `#968C82` muted · `#FFD65A` active accent · `#F06464` over-allowance warning)
- **Iconography**: `pixelarticons.com` (`Pixel.search`, `Pixel.chevrondown`, `Pixel.chevronleft`, `Pixel.chevronright`, `Pixel.close`, `Pixel.trash`, `Pixel.cornerdownleft`) + 4-square Live Mini-Map Bento Menu (kotak kanan-atas menyala kuning `#FFD65A`)
- **Primary User Goal**: Melihat pola intensitas pengeluaran harian ala GitHub Contribution Graph, mengetuk satu hari untuk langsung memeriksa transaksinya, mencari/memfilter riwayat transaksi dengan tenang, serta berpindah ke `Edit Transaction` atau `Add Transaction` dengan satu ketukan.

---

## Arsitektur Layar History
1. **Open Top Header (`52px`, sejajar Home, tanpa bar border)**
   - Kiri: **`History`** (`16px` `#F0ECE4`).
   - Kanan: Tombol ikon **`Pixel.search`** (`34×34`, `#171719`, radius `2px`) + pemilih rentang **Open Typographic** **`Period ▾`** (`12px` `#FFD65A` + `Pixel.chevrondown`) untuk berpindah antara `Period / Week / Month / Year / All`.
2. **Kartu Spend Intensity Heatmap (`#171719`, radius `2px`, padding `14px`)**
   - **Header kartu:** `SPEND INTENSITY` (`10px` `#968C82`) · bulan ringkas `Sep · Oct · Nov · Dec` (`9px` `#968C82`) di atas kolom grid.
   - **Grid 16 Minggu (`7 baris Mon–Sun × 16 kolom`, kotak `14×14px`, gap `4px`, radius `1px`):**
     - Label hari ringkas di kiri: `M`, `W`, `F` (`9px` `#968C82`).
     - **5 level warna — `RG-2` (`Bright Green ↔ Red`, metrik intensitas belanja harian relatif terhadap rata-rata/allowance — non-judgmental agar belanja mingguan tidak dianggap "gagal"):**
       - `Lv 0` (`Rp 0` / no spend): `#1F1F23`
       - `Lv 1` (belanja ringan, `< 50%` daily allowance): `#164A2C`
       - `Lv 2` (belanja harian normal, `50–100%` daily allowance): `#2EA043`
       - `Lv 3` (hari belanja besar / mingguan, `1× – 2×` daily allowance): `#C94145`
       - `Lv 4` (lonjakan besar / tagihan, `> 2×` daily allowance): `#F06464`
     - **Legend bawah:** Kiri info ringkas `Avg -184k/day` (mode Period) atau **`-477k · 1.3× daily avg`** (mode Day, netral `#B0A898`); kanan legend `low` `[■][■][■][■][■]` `high`.
     - **Mode Per Hari (`History / 2. Day Mode`):** Header kanan berubah ke **`Day ▾`**, kotak hari aktif (`6 Dec`) mendapat border tajam `1.5px #F0ECE4` di heatmap (berperan sebagai pemilih tanggal visual), baris navigasi berubah ke **`< Sun, 6 Dec 2026 >`** · `5 tx · -477.000`, dan daftar di bawahnya menampilkan seluruh transaksi hari tersebut (atau empty state `No-spend day` pada hari kosong).
3. **Baris Navigasi Rentang & Net (`1 baris tipis tanpa kotak border berat`)**
   - Kiri: `<` **`25 Nov – 24 Dec`** `>` (`Pixel.chevronleft` / `Pixel.chevronright`, `#F0ECE4`).
   - Kanan: Net periode **`-4,98jt`** (`#B0A898`, `tnum`).
4. **Daftar Transaksi per Tanggal — Gaya Receipt Card (selaras `RECENT` di Home & `V3`)**
   - Setiap hari = 1 kartu `#171719` (`radius: 2px`, tanpa double-border di tiap baris):
     - Header hari: **`YESTERDAY · 6 DEC`** (`10px` `#FFD65A` untuk hari aktif/terbaru, `#B0A898` untuk hari sebelumnya) · kanan total harian **`-477.000`** (`11px` `#968C82`, `tnum`), dipisah garis putus-putus struk `- - - - -`.
     - Baris transaksi 2-lapis (tanpa tanggal berulang di tiap baris!):
       - Indikator kotak pixel warna kategori `6×6px` + Nama transaksi (`12px` `#F0ECE4`) / Sub-baris `Category · Account` (`10px` `#968C82`)
       - Nominal kanan putih netral bertanda (`-118.000`, `+5.000.000`, `→ 500.000`, `12px` `#F0ECE4`, `tnum`).
   - Ketuk baris → buka `Edit Transaction`; geser kiri → hapus.
5. **State Search Active (`History / 3. Search Active`)**
   - Heatmap terlipat otomatis saat mode pencarian aktif agar hasil langsung tampil lega di atas layar!
   - Bar input terminal `$ ▮ kopi` (`#171719`, border `1.5px #FFD65A`) + tombol clear `×`.
   - 1 baris chip filter tipe ringan: `All` (aktif `#FFD65A`) · `Expense` · `Income` · `Transfer`.
   - Ringkasan hasil: `3 matches · -82.000 total` + kartu hasil pencarian lintas tanggal (dengan tanggal singkat `11/06` di samping nama item karena lintas tanggal).
6. **Swipe-to-Delete & Delete Confirm (`History / 4` & `History / 5`)**
   - **Reveal (`History / 4. Swipe-to-Delete`):** Menggeser baris ke kiri mengangkat baris transaksi (`#1E1E22`, border `#2C2C30`, radius `4px`) dan menyingkap slot aksi bahaya **Deep Crimson** (`78×44px`, `#2A1315`, border `#C84E50`, `Pixel.trash` + `Delete` `#F06464`) secara rapi di dalam kolom kartu struk tanpa menabrak struktur struk.
   - **Confirm (`History / 5. Delete Confirm`):** Melepas geseran (atau mengetuk `Pixel.trash` di Edit Sheet) memunculkan dialog konfirmasi `#171719` (`scrim 72%`) lengkap dengan **mini receipt preview** item yang akan dihapus (`Supermarket run · Groceries · Cash · 6 Dec · -Rp 180.000`), pesan `This action cannot be undone.`, serta aksi `Cancel` / `Delete`.
7. **Single-Bar Bottom Chrome (`46px`, identik dengan Home)**
   - Kiri: `$ ▮ add transaction... [↵]`
   - Kanan (`46×46`): **4-Square Live Mini-Map Bento Menu** dengan kotak **kanan-atas** menyala kuning `#FFD65A` (menandakan posisi aktif di `History`).
