# SCREEN SPEC — Login PIN (`Unlock` — Phase 3)

- **Project**: `coinsole`
- **Frame Set in FigCraft**: `Unlock / 1. Default (Typing 2/4)`, `Unlock / 2. Wrong PIN Error`, `Unlock / 3. Locked Out (30s Cooldown)`, & `Unlock / 4. Reset PIN Warning` (`P1`)
- **Viewport**: `390×844`
- **Surface Mode**: `Operate`
- **Palette**: **Deep Obsidian** (`#0E0E0F` canvas · `#171719` key/slot surface · `#222225` subtle border · `#F0ECE4` primary · `#B0A898` secondary · `#968C82` muted · `#FFD65A` active cursor/CTA · `#F06464` error/lockout only)
- **Iconography**: Brand mark pixel **`~$_`** (`Brand/PixelMark`, langsung dari `pixel_pocket_icon_splash.png`, warna brand selalu utuh) + `pixelarticons.com` (`Pixel.delete`, `Pixel.chevronright`, `Pixel.arrowleft`, `Pixel.warningbox`)
- **Primary User Goal**: Membuka kunci aplikasi secara cepat (4-digit PIN, auto-verify di digit ke-4) dalam suasana Deep Obsidian yang tenang, ramah pengguna umum, dan menyatu mulus saat masuk ke `Home`.

---

## Arsitektur Layar Unlock PIN
1. **Top & Center Identity Block (Centered Calm-Pixel, tanpa kotak gembok & tanpa scanline CRT)**
   - **Brand Pixel Mark (`63×33px` terbuka di atas `#0E0E0F`, tanpa kotak):** **`~$_`** asli dari splash screen — `~` putih `#F0ECE4` + `$_` kuning `#FFD65A` (warna brand tetap utuh di semua state, termasuk saat salah PIN atau terkunci).
   - **Brand Name:** **`Coinsole`** (`16px` `#F0ECE4`, rebrand dari `Pixel-Pocket`; di header Home tampil **`~$ coinsole`**).
   - **Prompt:**
     - Default: `Enter 4-digit PIN` (`12px` `#968C82`)
     - Wrong PIN: `Wrong PIN · 5 attempts left` (`12px` `#F06464`)
     - Locked Out: `Too many attempts · Wait 28s` (`12px` `#F06464`)
2. **4 Pixel-Block PIN Slots (`48×54px` per kotak, `gap: 12px`, radius `2px`)**
   - **Terisi (digit 1–2):** blok pixel solid `12×12px` `#F0ECE4` di tengah sel `#171719` (`border 1px #2C2C30`).
   - **Slot aktif (digit 3):** kursor blok vertikal terminal `10×22px` `#FFD65A` di dalam sel `#171719` (`border 1px #FFD65A`).
   - **Slot kosong (digit 4):** garis pixel redup `12×2px` `#34343A` di dalam sel `#171719` (`border 1px #222225`).
   - **Error state:** 4 sel bertint merah tipis `#F0646414` + border `1px #F06464` + getar (shake) + haptic feedback.
   - **Locked Out state:** diganti **Bayer Pixel Dither Countdown Bar** (`228px × 8px`, `#F06464` meluruh 5 kolom titik ke raster `#34343A`) agar bahasa progress bar 100% selaras dengan `Home`.
3. **Aksi Bantuan (`Forgot PIN?` / `Reset PIN`)**
   - **Default (0 salah):** tersembunyi (bersih).
   - **Setelah >= 1× salah:** link halus **`Forgot PIN?`** (`11px` `#968C82`) tepat di bawah slot PIN.
   - **Saat Locked Out (6× salah, 30 detik):** CTA kuning **`Reset PIN`** + `Pixel.chevronright` (`12px` `#FFD65A`) agar user yang lupa tidak terjebak.
4. **3×4 Calm Pixel Keypad (bagian bawah, nyaman di jempol)**
   - Grid 3 kolom × 4 baris (`gap: 8px`), setiap tombol tinggi **`58px`** (`>= 44×44px` touch target), latar **`#171719`**, radius `2px`, tanpa border ramai; teks angka **`18px` `#F0ECE4`** (`tnum`).
   - Feedback tekan: flash `#FFD65A` dengan teks `#0E0E0F`.
   - Baris 4: `[kosong bersih — siap untuk Biometric di masa depan]` · **`0`** · **`Icon/Backspace` (`Pixel.delete`, `22×22`, `#B0A898` netral — bukan merah)**.
   - Saat Locked Out: seluruh keypad nonaktif (`opacity: 0.35`).
5. **Peringatan Reset PIN (`Unlock / 4. Reset PIN Warning` — selaras `forgot_pin_screen.dart`)**
   - **Header:** Tombol kembali `Pixel.arrowleft` + `Reset PIN`.
   - **Warning Head:** `Pixel.warningbox` merah terbuka (`40×40`) + **`Erase data & reset PIN?`** + `Permanent action · Cannot be undone`.
   - **Impact Card (`WHAT WILL BE ERASED`):** 3 poin ringkas ber-bullet kotak pixel merah: semua transaksi/akun/budget/periode lokal terhapus permanen, PIN 4-digit dihapus untuk buat baru, dan backup Google Sheets diputus (file Drive tetap aman).
   - **Confirmation Gate:** Input terminal `$ ▮ DELETE` (`TYPE DELETE TO CONFIRM`), tombol **`Erase & Reset PIN`** (terkunci redup sampai mengetik `DELETE`), dan tombol batal **`Cancel · Keep my data`**.
