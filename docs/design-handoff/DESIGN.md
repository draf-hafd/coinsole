# DESIGN — Coinsole (`~$ coinsole` · Rebrand dari Pixel Pocket)

> **Status:** `Phase 3 — Add Transaction (V3) & Home Locked` *(Terkunci: **Deep Obsidian `#0E0E0F`** canvas · `#171719` surface · `#222225` elevated · `#2C2C30` border, `Fira Code` / `IBM Plex Mono`, WCAG muted `#968C82`, nominal putih netral `#F0ECE4` dengan tanda teks `+`/`-`/`→`, nominal `18` & `18k` = `18.000`, Single Bottom Prompt + 4-Square Live Mini-Map Bento 2×2 Menu, Receipt-style Recent)*
> **Otoritas Keputusan:** Keputusan pengguna terbaru + `2026-12-15-line-entry-design.md` menang atas draf lama bila terjadi bentrok.

---

## 1. Visual World, Brand Continuity & Resolusi Bentrok

- **Arah Visual Utama**: **Calm Dark Terminal (`#1A1A1A`)** — kelanjutan langsung identitas Pixel Pocket v1 dengan struktur 3-zona yang dipertahankan (**Zone A** Live Receipt Preview + **Zone B** Buffer `STDIN · TERMUX` dengan gutter nomor baris, blok tanggal kuning & chip warna data inline + **Extra-Keys 2 baris** di atas keyboard), tetap tenang dan tidak terlalu warna-warni.
- **Surface Mode**: `Operate`
- **Creative Constraint Seed**: `dark-first split terminal ledger` (palet terbatas & tenang; keterbacaan dibangun lewat garis tipis `#3A3A3A`, gutter nomor baris, judul tanggal kuning, chip token data-tinted, dan tanda teks `+` / `-` / `→` daripada warna pelangi).

### Resolusi Bentrok vs. Draf Lama & `projects/REGISTRY.md`
1. **Bentrok Palet (Diselesaikan — Pengecualian Resmi `Brand-Continuity`)**:
   - *Konflik*: Draf lama Concept A memakai palet Neovim Periwinkle (`#8B7CFF`) + Mint + Coral agar terpisah `> 25°` dari Acid Yellow `#EEFA50` milik `bandha` (`64°` vs `#FFD65A` `45°`) di `projects/REGISTRY.md`. Hal itu bertentangan dengan keputusan pengguna yang mempertahankan palet dasar Pixel Pocket v1 (`#1A1A1A`, `#F0ECE4`, `#B0A898`, `#FFD65A` khusus tanggal & `>`, `#EA5252` khusus error).
   - *Keputusan*: **Keputusan pengguna menang** karena ini lanjutan identitas app yang sudah rilis. Pengecualian resmi `Brand-Continuity` dicatat di dokumen ini dan di `projects/REGISTRY.md`. Diferensiasi terhadap `bandha` tetap tegas: polaritas & paradigma berlawanan total (`bandha` = Light Mist `#F3F4F6` + kartu pop-fintech rounded `24px` + `Outfit`/`Space Mono`, sedangkan `pixel-pocket` = True Dark `#1A1A1A` split terminal `0–4px` + `Fira Code`/`Geist Mono`).
2. **Bentrok Font (Diselesaikan — Hindari `JetBrains Mono`)**:
   - *Konflik*: `2026-12-15-line-entry-design.md` sempat mengusulkan `JetBrains Mono`, tetapi `JetBrainsMono NFM` **sudah diklaim oleh `shiftku`** di `projects/REGISTRY.md`.
   - *Keputusan*: **JANGAN pakai `JetBrains Mono`.** Tetap ikuti rencana font di `DESIGN.md`: **`Fira Code`** atau **`Geist Mono`** (keduanya sudah terpasang lokal di macOS via Homebrew sebelum Phase 3).
   - *Catatan*: Varian eksplorasi sebelumnya (`V2-C`) sempat menggunakan `IBM Plex Mono` mengikuti font v1; namun `IBM Plex Mono` sudah dipakai sekunder oleh `lusina` di `REGISTRY.md`. Ditandai di daftar pertanyaan terbuka apakah ingin tetap di `Fira Code` / `Geist Mono` (rekomendasi) atau mempertahankan `IBM Plex Mono`.
3. **Bentrok Concept B (Kertas Terang vs. Dark Terminal)**:
   - *Konflik*: Concept B lama memakai latar kertas terang (`#F4F1EA`) yang tidak sejalan dengan arah dark terminal `#1A1A1A`, meskipun struktur 3-zonanya (`Live Receipt Preview` + `STDIN · TERMUX BUFFER` + `Extra-Keys 2 baris`) justru dipakai sebagai dasar desain sekarang.
   - *Keputusan*: Concept B versi kertas terang **ditandai untuk konfirmasi pengguna** apakah dibuang/diarsipkan. **Aturan wajib lintas konsep**: seluruh perilaku capture (poin 2–7: struktur 3-zona, sintaks `+`/`-` & transfer tanpa `@`/`#`, multi-tanggal, chip ketuk-dropdown, Extra-Keys 2 baris, dan 3 keadaan simpan) **wajib identik di semua konsep**.

---

## 2. Color System — Calm Terminal Palette (WCAG AA Verified)

Prinsip inti: **jangan terlalu warna-warni — nominal tetap putih netral (`#F0ECE4`), kuning hanya untuk tanggal & tanda `>` transfer, merah hanya untuk status perlu diperbaiki.**

| Role | Token | Hex / Value | Contrast Verified | Usage |
| :--- | :--- | :--- | :--- | :--- |
| **Canvas / Editor Bg** | `bg.canvas` | **`#0E0E0F`** *(diperdalam dari legacy `#1A1A1A`)* | — | Latar utama layar & buffer `STDIN · TERMUX` *(Deep Obsidian — lebih tegas dari abu-abu arang `#1A1A1A`, tetap lembut & minim OLED smearing)* |
| **Elevated Surface** | `bg.surface` | **`#171719`** *(diperdalam dari `#242424`)* | — | Header, panel `Live Receipt Preview`, kartu Home (`Accounts`, `Budget`, `Recent`), bar Extra-Keys, dropdown chip, panel 2×2 Bento Menu, dialog konfirmasi |
| **Surface Variant** | `bg.surfaceVariant` | **`#222225`** *(diperdalam dari `#2E2E2E`)* | — | Header buffer (`STDIN · TERMUX BUFFER`), tile aktif menu 2×2, tombol nonaktif, snackbar |
| **Border / Rule** | `border.rule` | **`#2C2C30`** *(diperdalam dari `#3A3A3A`)* | — | Border panel, garis pemisah otomatis antar blok tanggal, tepi tombol |
| **Primary Ink** | `ink.primary` | `#F0ECE4` | `16.8:1` on `#0E0E0F` · `15.4:1` on `#171719` | Teks utama, **nama barang**, **nominal uang (putih netral)**, tanda `+`/`-`/`→` |
| **Secondary Ink** | `ink.secondary` | `#B0A898` | `8.4:1` on `#0E0E0F` · `7.7:1` on `#171719` | Metadata, label tombol utilitas, subjudul, chip fallback tanpa warna |
| **Muted Ink (WCAG Upgraded)** | `ink.muted` | **`#968C82`** *(diangkat dari legacy `#6E6460`)* | **`6.0:1` on `#0E0E0F` · `5.5:1` on `#171719`** | Nomor baris gutter (`01`–`07`), status `ok`, label `transfer`, `✓ N tersimpan`, sublabel struk |
| **Terminal Yellow Accent** | `accent.yellow` | `#FFD65A` | `12.45:1` on `#1A1A1A` · `11.10:1` on `#242424` | **HANYA** untuk judul blok tanggal (`11/06`, `12/06`), tanda `>` transfer (termasuk tombol/saran `>` & `+ tgl`), serta kursor aktif |
| **Error / Needs Fix** | `semantic.error` | `#EA5252` *(di `#242424`/`#2E2E2E`: `#F06464`)* | `4.83:1` on `#1A1A1A` · `4.96:1` (`#F06464`) on `#242424` | **HANYA** untuk status perlu diperbaiki (`perlu kategori` / `[pilih kat ▾]`, `tanpa harga`, `perlu tujuan`, `tanggal tidak valid`, ikon `▲`, hitungan `!FIX:N`) |

> **Catatan Nominal & Tanda Jenis (Pertanyaan Terbuka):** Sesuai poin 3 & 8, nominal di buffer dan hasil parse diusulkan **tetap putih netral (`#F0ECE4`)** dengan pembedaan jenis lewat tanda teks saja (`+5.000.000`, `-18.000`, transfer `→`), tanpa menambah warna hijau/merah pada angka nominal di Zone A. Menunggu konfirmasi pengguna apakah setuju murni tanda teks atau boleh memakai warna semantik halus pada `Live Receipt Preview`.

### Aturan Warna Chip Rekening & Kategori (Data-Driven, Softened for Dark Canvas)
Chip memakai **warna asli data** (`account_brand_colors.dart` & `default_categories.dart`): **teks dicerahkan sedikit agar `>= 4.5:1`**, latar tipis **alpha `15–22%`**. Tanpa warna = abu `#B0A898` pada latar `rgba(176, 168, 152, 0.15)`.

| Data Entity | Raw Data Hex | Chip Text (Lightened) | Chip Fill (`15–22%` alpha on `#1A1A1A`) | Contrast Verified |
| :--- | :--- | :--- | :--- | :--- |
| **BCA** *(Account)* | `#386694` | `#7FB0E8` | `rgba(127, 176, 232, 0.16)` | `5.73:1` (AA) |
| **GoPay** *(Account)* | `#46A6B9` | `#74C9D6` | `rgba(70, 166, 185, 0.18)` | `6.67:1` (AA) |
| **DANA** *(Account)* | `#4791C2` | `#7BB8F5` | `rgba(71, 145, 194, 0.16)` | `6.51:1` (AA) |
| **Bank Jago** *(Account)* | `#D8A246` | `#E8C068` | `rgba(216, 162, 70, 0.16)` | `7.43:1` (AAA) |
| **Cash** *(Account)* | `#46915F` | `#8FD08A` | `rgba(70, 145, 95, 0.16)` | `7.51:1` (AAA) |
| **Coffee** *(Category)* | `#8B6355` | `#C99E8E` | `rgba(139, 99, 85, 0.22)` | `5.84:1` (AA) |
| **Meal** *(Category)* | `#CC7358` | `#E8957B` | `rgba(204, 115, 88, 0.20)` | `5.66:1` (AA) |
| **Beverage** *(Category)* | `#5F8A8B` | `#86BFC0` | `rgba(95, 138, 139, 0.22)` | `6.33:1` (AA) |
| **Salary** *(Category)* | `#6B8C5F` | `#9BC287` | `rgba(107, 140, 95, 0.22)` | `6.49:1` (AA) |
| **No Color Fallback** | `null` | `#B0A898` | `rgba(176, 168, 152, 0.15)` | `5.67:1` (AA) |
| **Needs Category Chip** | *(error state)* | `#F06464` | `rgba(234, 82, 82, 0.16)` + `1px #EA525266` | `>= 4.8:1` (AA) |

> **Aturan Status Non-Warna:** Status tidak boleh hanya warna — wajib berpasangan dengan kata eksplisit (`ok`, `transfer`, `perlu kategori` / `pilih kat ▾`, `tanpa harga`, `perlu tujuan`, `tanggal tidak valid`) serta ikon berbeda (`✓` vs `▲`) di Zone A.

---

## 3. Typography (No `JetBrains Mono` — Verified Local Fonts)
- **Larangan Eksplisit**: **JANGAN pakai `JetBrains Mono`** (sudah diklaim `shiftku` di `projects/REGISTRY.md`).
- **Font Monospace Rencana**: **`Fira Code`** *(default rekomendasi; `Light`–`Bold` sudah terpasang via Homebrew)* atau **`Geist Mono`** *(juga terpasang lokal)*. 100% monospace pada area terminal agar angka tabular (`tnum`), gutter nomor baris, dan panah transfer sejajar presisi.
- **Skala Tipografi Layar `terminal-capture`**:
  - Header judul (`NEW ENTRIES`): `13px` SemiBold, tracking `+0.6`, `#F0ECE4`
  - Subjudul header (`11/06 – 12/06 · 5 BARIS`): `10px` Regular, `#B0A898`
  - Header panel (`LIVE RECEIPT PREVIEW`, `STDIN · TERMUX BUFFER`): `10px` Medium, tracking `+0.8–1.0`, `#B0A898` / `#F0ECE4`
  - Baris `Live Receipt Preview` (item + nominal bertanda): `11px` Medium, `#F0ECE4`, `tnum`; metadata `9–10px` `#B0A898`
  - Judul blok tanggal (`── 11/06 ──`, `── 12/06 ──`): `11–12px` SemiBold, `#FFD65A`, `tnum`
  - Baris editor `STDIN` (teks + nominal): `11–12px` Regular/Medium, `#F0ECE4`, `tnum`
  - Chip token inline (`[gopay ▾]`, `[Coffee ▾]`, `[bca ▾] → [jago ▾]`): `10–11px` Medium, padding `1–2px 5–6px`, radius `0–2px`
  - Status kanan (`ok`, `transfer`, `tanpa harga`, `perlu tujuan`): `10px` Medium
  - Extra-Keys 2 baris: `11px` Medium; target sentuh ergonomis (`>= 32–44px` tinggi visual dengan hit area penuh antar celah)

---

## 4. Arah Konsep (Semua Konsep Mematuhi Perilaku Capture Poin 2–7)

| Dimensi | **Konsep Utama — `DARK SPLIT TERMINAL` (`#1A1A1A`)** | **Konsep B Lama — `LIGHT PAPER TAPE` *(Ditandai untuk Konfirmasi)*** |
| :--- | :--- | :--- |
| **Struktur 3-Zona** | Identik: Header `SIMPAN (N)` → Zone A (`Live Receipt Preview`) → Zone B (`STDIN · TERMUX BUFFER` + `OK`/`FIX`, gutter, blok tanggal, chip inline) → Extra-Keys 2 baris (`Baris 1` kontekstual + `Baris 2` utilitas `+`, `-`, `+ tgl`, `>`, `adm`, `k`, `jt`, `TAB`) | Struktur 3-zona & perilaku capture identik; namun polaritas kertas terang `#F4F1EA` **tidak sejalan dengan arah dark terminal** — ditandai untuk ditanyakan apakah dibuang |
| **Material & Geometry** | Flat/crisp `#1A1A1A` + `#242424`, sudut tajam `0–2px`, border `1–1.5px #3A3A3A`, bevel minimal pada CTA `SIMPAN (N)` | Kertas terang `#F4F1EA`, border tinta gelap `#111` |
| **Font** | `Fira Code` / `Geist Mono` *(bukan `JetBrains Mono`)* | `Fira Code` / `Geist Mono` |

---

## 5. Project-Specific Anti-Patterns
- **Iconography (`pixelarticons.com`)**: Semua icon UI di seluruh halaman WAJIB memakai set **`pixelarticons`** (`24×24` pixel-art grid, selaras dengan `package:pixelarticons/pixel.dart` di codebase Flutter: `eye`, `eyeclosed`, `check`, `alert`, `close`, `delete`, `cornerdownleft`, `chevrondown`, `chevronup`, `chevronright`, `home`, `reciept`, `chartbar`, `sliders`, `lock`, `wallet`, `arrowsvertical`, `code`) — **kecuali** tombol **4-square Live Mini-Map Bento Menu** di bottom bar yang tetap berupa custom 2×2 pixel mini-map.
- **JANGAN hapus atau sederhanakan struktur 3-zona** (`Zone A` Live Receipt Preview, `Zone B` Buffer `STDIN · TERMUX`, dan `Extra-Keys 2 baris`).
- **JANGAN pakai `@` atau `#`** untuk rekening/kategori — gunakan chip inline & autocomplete potongan nama; gunakan penanda awal `+`/`-` (default pengeluaran) dan transfer diawali nama rekening.
- **JANGAN terlalu banyak warna** — nominal putih netral `#F0ECE4`; kuning `#FFD65A` khusus tanggal & tanda `>` transfer; merah `#EA5252`/`#F06464` khusus error; chip pakai warna asli data yang dilembutkan (alpha `15–22%`).
- **JANGAN pakai `#6E6460` mentah untuk teks yang dibaca** — gagal WCAG AA (`3.03:1`); pakai `#968C82` (`5.28:1`).
- **JANGAN pakai `JetBrains Mono`** — sudah dipakai `shiftku`.
- **JANGAN ubah edit transaksi tersimpan menjadi editor baris** — tetap form lama yang dirapikan (`edit-transaction`).
