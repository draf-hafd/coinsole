# SCREEN SPEC — Edit Transaction (`P2` — Locked: Open Hero × Receipt Ledger)

- **Project**: `coinsole`
- **Frame Set in FigCraft**: `Edit / 1. Expense (Open Hero + Ledger)`, `Edit / 2. Transfer + Admin Fee (Open Hero + Ledger)`, `Edit / 3. Editing Amount (Numpad Active)`, & `Edit / 4. Editing Note (Keyboard Active)` (`P2` — Locked)
- **Viewport**: `390×844` (Compact Bottom Sheet `~66%` tinggi di atas `History` yang diredupkan)
- **Surface Mode**: `Operate`
- **Palette**: **Deep Obsidian** (`#0E0E0F` sheet bg · `#171719` ledger card · `#222225` hairline divider · `#2C2C30` sheet edge · `#F0ECE4` primary · `#B0A898` secondary · `#968C82` muted · `#FFD65A` primary CTA & transfer accent · `#F06464` delete icon only)
- **Iconography**: `pixelarticons.com` (`Pixel.close`, `Pixel.trash`, `Pixel.chevrondown`, `Pixel.chevronright`, `Pixel.calendar`)
- **Primary User Goal**: Mengoreksi transaksi tersimpan dengan rasa yang **100% menyatu dengan Home (`Open Hero` + `Receipt Ledger`) dan `V3` (data-tinted chips)**, tanpa kotak input form berlapis dan tanpa kehilangan konteks daftar `History`.

---

## Arsitektur Layar Edit Transaction (Terkunci — Option 3)
1. **Compact Bottom Sheet Shell (`516px` tinggi di atas `History` dengan scrim `#000000A6`)**
   - Drag handle `36×3px` `#34343A`, sudut atas `14px`, latar `#0E0E0F`, border atas `1px #2C2C30`.
   - **Header (`48px`):** Kiri **`Pixel.close`** (`34×34`, `#171719`), tengah **`Edit entry`** / **`Edit transfer`** (`14px` `#F0ECE4`), kanan tombol hapus **`Pixel.trash`** (`34×34`, tint merah halus `#F0646414`, ikon `#F06464`, memunculkan konfirmasi hapus).
2. **Open Unboxed Hero (langsung di atas `#0E0E0F`, tanpa kotak input — 1 field `description` tunggal sesuai `TransactionModel`)**
   - **Expense / Income (`Edit / 1`):** Nominal besar **`− Rp 67.000`** (`28px` `#F0ECE4`, `tnum`) + `description` **`Ramen`** (`14px` `#B0A898`, atau placeholder `Add description...` jika kosong; di daftar `History`/`RECENT` jika kosong otomatis fallback ke nama kategori) — ketuk langsung edit inline (`Edit / 4`).
   - **Transfer (`Edit / 2`):** Nominal besar **`→ Rp 500.000`** (`28px` `#F0ECE4`, `tnum`) + `description` **`Top up bulanan`** (`14px` `#B0A898`, atau placeholder `Add description...` jika kosong).
3. **Single Receipt Ledger Card (`#171719`, radius `2px`, 4 baris metadata dipisah hairline `#222225` — tanpa baris `Note` ganda)**
   - **Expense / Income (`Edit / 1`):**
     - `Type` → `− Expense` + `Pixel.chevrondown` *(toggle Expense / Income)*
     - `Account` → chip warna data `[gopay]` + `Pixel.chevronright`
     - `Category` → chip warna data `[■ Meal]` + `Pixel.chevronright` *(terfilter sesuai tipe)*
     - `Date` → `6 Dec 2026` + `Pixel.calendar`
   - **Transfer (`Edit / 2`):**
     - `From` → chip warna data `[bca]` + `Pixel.chevronright`
     - `→ To` (`#FFD65A`) → chip warna data `[jago]` + `Pixel.chevronright`
     - `Admin fee` → `Rp 2.500` + `Pixel.chevronright`
     - `Date` → `11 Jun 2026` + `Pixel.calendar`
4. **Footer CTA Dock & Inline Amount Editing (`Edit / 3. Editing Amount`)**
   - Default: Tombol penuh **`Save Changes`** (`46px`, `#FFD65A`, bold `#0E0E0F`) + home indicator.
   - Saat nominal Hero diketuk (`Edit / 3`): muncul garis fokus kuning `#FFD65A`, **kursor blok kuning `▮`**, tombol clear **`×`**, kartu ledger meredup (`45%`), dan **Deep Obsidian Numpad Tray** (`#09090A`) naik dengan baris utilitas **`[000]` `[k]` `[jt]`** + tombol kuning **`Done`** serta keypad 3×4 + `Pixel.delete` backspace.
   - Saat keterangan/nama item diketuk (`Edit / 4`): nominal di atas sedikit meredup, teks keterangan menjadi fokus inline dengan garis kuning `#FFD65A`, **kursor blok `▮`**, tombol clear **`×`**, lalu **Deep Obsidian QWERTY Keyboard** (identik dengan `V3`) naik dengan baris saran singkat + tombol **`Done`** kuning.
