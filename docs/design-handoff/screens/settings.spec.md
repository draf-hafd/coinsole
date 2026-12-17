# SCREEN SPEC — Settings (`Configuration, Backup & Security` — Phase 3)

- **Project**: `coinsole`
- **Frame Set in FigCraft**: `Settings / 1. Hub (Data + Backup + Security)` & `Settings / 2. Manage Accounts (Reorder + Archived)` (`P1`)
- **Viewport**: `390×844`
- **Surface Mode**: `Operate`
- **Palette**: **Deep Obsidian** (`#0E0E0F` canvas · `#171719` card surface · `#222225` hairlines · `#2C2C30` subtle border · `#F0ECE4` primary · `#B0A898` secondary · `#968C82` muted · `#FFD65A` active accent · `#2EA043` synced/healthy · `#F06464` danger/reset)
- **Iconography**: `pixelarticons.com` (`Pixel.calendar`, `Pixel.tag`, `Pixel.wallet`, `Pixel.clouddone`, `Pixel.lock`, `Pixel.clock`, `Pixel.arrowleft`, `Pixel.plus`, `Pixel.menu`, `Pixel.archive`, `Pixel.chevronright`, `Pixel.chevrondown`, `Pixel.cornerdownleft`) + 4-square Live Mini-Map Bento Menu (kotak **kanan-bawah** menyala kuning `#FFD65A`)
- **Primary User Goal**: Mengelola data master (`Salary Periods`, `Categories`, `Accounts`), memantau & menjalankan backup Google Sheets, serta mengontrol keamanan PIN (`Lock App`, `Auto-lock`, `Reset PIN`) dalam satu hub ringkas tanpa scroll 3 layar penuh tombol kuning besar.

---

## Arsitektur Layar Settings

### 1. `Settings / 1. Hub (Data + Backup + Security)`
1. **Open Top Header (`50px`, sejajar Home, History, & Chart)**
   - Kiri: **`Settings`** (`16px` `#F0ECE4`).
   - Kanan: versi ringkas `v1.2 · offline` (`10px` `#968C82`).
2. **Seksi `DATA` (`#171719`, radius `2px`, 3 baris dipisah hairline `#222225`)**
   - **`Salary Periods`** (`Pixel.calendar`) — sublabel `Dec 2026 active · 12 total` · `›`
   - **`Categories`** (`Pixel.tag`) — sublabel `9 expense · 3 income` · `›`
   - **`Accounts`** (`Pixel.wallet`) — sublabel `5 active · 1 archived` + deretan 5 kotak pixel warna akun `6×6px` · `›`
3. **Seksi `BACKUP` (`#171719`, radius `2px`)**
   - Header terhubung: `Pixel.clouddone` (`#2EA043`) · **`Google Sheets`** (`dimas@gmail.com`) · badge kanan **`Synced · 2m ago`** (`#2EA043`).
   - Baris **`Auto-backup`** dengan toggle pixel (`ON` `#FFD65A`).
   - 2 tombol aksi ringkas sejajar: **`Backup Now`** (`#222225`, teks `#FFD65A`, border `#3A3528`) & **`Restore`** (`#0E0E0F`, teks `#B0A898`, border `#2C2C30`).
   - *(Saat belum terhubung, seluruh kartu ini meramping menjadi 1 baris: `Pixel.cloud` · `Connect Google Sheets` · `›`.)*
4. **Seksi `SECURITY` (`#171719`, radius `2px`, 3 baris hairline `#222225`)**
   - **`Lock App`** (`Pixel.lock` `#FFD65A`) — `Lock immediately` · `›`
   - **`Auto-lock`** (`Pixel.clock` `#B0A898`) — pemilih kanan **`After 1 min ▾`** (`Immediately / 1 min / 5 min / Off`)
   - **`Reset PIN`** (`Pixel.lock` `#F06464`) — `Clear or replace current PIN` · `›`
5. **Single-Bar Bottom Chrome (`46px`)**
   - Prompt `$ ▮ add transaction... [↵]` + **4-Square Bento Menu** dengan **kotak kanan-bawah menyala kuning `#FFD65A`**.

### 2. `Settings / 2. Manage Accounts (Reorder + Archived)`
1. **Sub-View Top Bar (`50px`)**
   - Kiri: tombol `←` (`Pixel.arrowleft`, `32×32`) + **`Accounts`** (`16px` `#F0ECE4`).
   - Kanan: tombol kompak **`+ Add`** (`#FFD65A`, teks `#0E0E0F` SemiBold, `h: 30px`, radius `2px`) menggantikan tombol kuning raksasa di bawah daftar.
2. **Helper Bar:** `Drag ≡ to reorder · tap to edit · swipe left to archive` (`10px` `#968C82`).
3. **Kartu `ACTIVE · 5` (`#171719`, tanpa double-border di tiap baris)**
   - 5 baris dipisah hairline `#222225` (`BCA`, `Bank Jago`, `GoPay`, `DANA`, `Cash`): kotak pixel warna `8×8px` + nama akun + saldo saat ini (`#968C82`, `tnum`) + drag handle `Pixel.menu` (`#5C5652`).
4. **Kartu `ARCHIVED · 1` (`#171719`, tenang & tidak mengganggu daftar aktif)**
   - `■ OVO` (redup `55%`, sublabel `Archived · has transactions`) + aksi kanan **`Restore`** (`#FFD65A`).
