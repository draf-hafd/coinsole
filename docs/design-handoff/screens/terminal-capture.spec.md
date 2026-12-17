# SCREEN SPEC — Terminal Capture (`new entries`)

- **Project**: `coinsole`
- **Frame Group in FigCraft**: `Terminal Capture / <State>` (`P0` Anchor — dikerjakan pertama)
- **Viewport**: `390×844`
- **Surface Mode**: `Operate`
- **Primary User Goal**: Menulis satu atau banyak transaksi lintas tanggal dalam satu sesi secepat mengetik di Termux, melihat hasil parse langsung baik sebagai chip inline di tiap baris maupun ringkasan terstruktur di `Live Receipt Preview`, lalu menyimpan semua baris siap tanpa kehilangan baris yang masih perlu diperbaiki.
- **Single Dominant Focal Element**: **Struktur Split Terminal 3-Zona** — `Zone A` (`Live Receipt Preview`) + `Zone B` (`~$ INPUT` 1 field per baris murni bergaya terminal **tanpa nomor baris**, blok tanggal kuning tanpa garis depan, chip warna data inline, & status eksplisit) + `Extra-Keys 2 baris` di atas keyboard.

---

## Layout & Arsitektur 3-Zona (Dipertahankan — Jangan Dihapus/Disederhanakan)

### 1. Top Header Bar (`50px`, latar `#242424`, border `1px #3A3A3A`)
- **Kiri**: Tombol tutup `×` (`32×32px` visual, `44×44px` hit target — memicu dialog konfirmasi bila ada baris belum tersimpan) + judul `NEW ENTRIES` (`#F0ECE4`) + subtitel rentang sesi dinamis (`11/06 – 12/06 · 5 BARIS`, `#B0A898`). **Hapus judul tunggal `"CAPTURE · 15 DEC 2026"`.**
- **Kanan**: Bersih (tanpa tombol simpan duplikat — tombol `SIMPAN (N)` dipindah ke kanan Baris 1 Extra-Keys agar pas di jangkauan ibu jari).

### 2. Zone A — `LIVE RECEIPT PREVIEW` (Panel Atas, `#242424`, border `1.5px #3A3A3A`)
- **Header Panel**: Label `LIVE RECEIPT PREVIEW` di kiri + ringkasan net sesi di kanan (mis. `+4.957.000 net`), dipisahkan garis putus-putus struk.
- **Baris Hasil Parse**:
  - Menampilkan setiap transaksi yang ter-parse beserta tanggal blok (`Kopi · 11/06`, `Gaji · 11/06`, `BCA → Bank Jago · 11/06`, `Nasi uduk · 11/06`), sublabel kategori · rekening (`Coffee · GoPay`, `Salary · BCA`, `Transfer antar rekening`, atau `! PERLU KATEGORI · Cash`).
  - **Nominal bertanda**: `-18.000`, `+5.000.000`, transfer `→ 500.000` (putih netral `#F0ECE4` dengan pembedaan lewat tanda teks `+`/`-`/`→`; lihat Pertanyaan Terbuka #1).
  - **Ikon status eksplisit di kanan**: `✓` untuk baris siap, `▲` (`#F06464`) + tint latar merah tipis untuk baris bermasalah.

### 3. Zone B — `~$ INPUT` (Panel Editor Utama, `fill`, `#1A1A1A`, border `1.5px #3A3A3A`)
- **Header Buffer (`24px`, `#2E2E2E`)**: Label `~$ INPUT` di kiri + hitungan **`OK:3`** & **`!FIX:2`** tetap di kanan.
- **Editor Multi-Baris (Satu Field per Baris)**:
  - **Pure terminal buffer (tanpa nomor baris `01/02/03`):** Tanggal & teks transaksi langsung rata kiri dengan ruang ekstra `+20px` di layar mobile (seperti prompt terminal murni).
  - **Multi-Tanggal & Blok Otomatis**:
    - Baris yang hanya berisi tanggal (`11`, `11/02`, `11/01/27`, `11/06/2026`) menjadi judul blok kuning `#FFD65A` **tanpa garis awalan di depan tanggal**, diikuti garis pemisah otomatis dan **keterangan tanggal ter-parse di pojok kanan** (`11 ────────── 11 Des '26`, `11/02 ──────── 11 Feb '26`, `11/01/27 ────── 11 Jan '27`, `#968C82`) agar sejajar lurus dengan teks baris di bawahnya.
    - Baris di atas judul tanggal mana pun otomatis memakai **hari ini**; baris di bawah mewarisi tanggal blok tersebut sampai judul blok berikutnya.
    - Tanggal tidak valid (mis. `31/06`) ditandai merah `#F06464` + status `tanggal tidak valid`.
  - **Chip Inline & Status di Kanan**:
    - Teks nama barang, penanda `+`/`-`, dan nominal tetap **putih netral `#F0ECE4`**.
    - Chip rekening & kategori tampil inline dan bisa diketuk (`[gopay ▾]`, `[Coffee ▾]`), memakai warna asli data (teks dicerahkan `>= 4.5:1`, latar alpha `15–22%`; tanpa warna = `#B0A898`).
    - Transfer menampilkan dua chip dihubungkan panah: `[bca ▾] → [jago ▾] 500` (tanda `>` saat diketik/disisipkan berwarna kuning `#FFD65A`).
    - Status eksplisit di kanan (tidak pernah hanya warna): `ok` (`#968C82`), `transfer` (`#968C82`), `[pilih kat ▾]` / `perlu kategori` (`#F06464`), `tanpa harga` (`#F06464`), `perlu tujuan` (`#F06464`), `tanggal tidak valid` (`#F06464`).
- **Inline Autocomplete & Dropdown Chip (Kontekstual)**:
  - Saat mengetik potongan nama rekening (`go`), muncul daftar saran di dekat kursor (`GoPay`); setelah dipilih, potongan teks hilang dan menjadi chip `[gopay ▾]`.
  - Ketuk chip rekening/kategori mana pun — termasuk `[pilih kat ▾]` pada baris `perlu kategori` — membuka **dropdown yang sama** (`#242424`, border `#3A3A3A`). Dropdown kategori **terfilter sesuai jenis baris** (`+` = kategori pemasukan saja, `-`/tanpa tanda = kategori pengeluaran saja).

### 4. Extra-Keys 2 Baris di Atas Keyboard (`#242424`, border atas `1px #3A3A3A`)
- **Baris 1 (Saran Kontekstual + Aksi Simpan di Jangkauan Ibu Jari)**:
  - **Kiri**: Menampilkan saran kategori kontekstual sesuai baris aktif & jenisnya (mis. `[Meal]`, `[Groceries]`, `[..]`).
  - **Saran transfer kontekstual**: tepat setelah rekening pertama diketik di awal baris (mis. `bca`), sisi kiri baris 1 otomatis memunculkan saran **`> transfer`** (`#FFD65A`, ketuk untuk menyisipkan), lalu rekening tujuan (`GoPay`, `Jago`, `DANA`).
  - **Kanan**: Tombol aksi utama **`SIMPAN (N)`** (`#FFD65A` + teks `#3A332C` saat `N > 0`; redup/nonaktif `#2E2E2E` + `#968C82` saat `N = 0`). *(Menggantikan tombol rekening default `[⇅ GoPay]`; rekening terakhir tetap otomatis dipakai saat baris ditulis tanpa menyebut rekening.)*
- **Baris 2 (Tombol Utilitas)**:
  - **`+`** (menyisipkan/mengubah penanda pemasukan di awal baris aktif), **`-`** (menyisipkan/mengubah penanda pengeluaran di awal baris aktif), **`+tgl`** (`#FFD65A`, menyisipkan baris tanggal kosong), **`>`** (`#FFD65A`, menyisipkan tanda transfer), **`adm`**, **`k`**, **`jt`**, **`TAB`**.

### 5. Keyboard Mobile
- Keyboard dark tajam (`#141414` / `#242424`, `0px` corner) menyatu dengan tema terminal.

---

## Sintaks Baris & Aturan Parser (Final — Tanpa `@`, Tanpa `#`)

| Contoh Ketikan | Tampilan di Buffer (`Zone B`) | Hasil Parse (`Zone A`) | Status |
| :--- | :--- | :--- | :--- |
| `kopi 18 gopay` | `kopi 18 [gopay ▾] [Coffee ▾]` | `Kopi · -18.000` (pengeluaran, GoPay) | `ok` |
| `- kopi 18 gopay` | `- kopi 18 [gopay ▾] [Coffee ▾]` | `Kopi · -18.000` (pengeluaran, GoPay) | `ok` |
| `kopi 18` | `kopi 18 [gopay ▾] [Coffee ▾]` *(rekening terakhir)* | `Kopi · -18.000` | `ok` |
| `+ gaji 5jt bca` | `+ gaji 5jt [bca ▾] [Salary ▾]` | `Gaji · +5.000.000` (pemasukan, BCA) | `ok` |
| `bca > gopay 100` | `[bca ▾] → [gopay ▾] 100` | `BCA → GoPay · → 100.000` | `transfer` |
| `bca > gopay 100 adm 2,5` | `[bca ▾] → [gopay ▾] 100 adm 2,5` | `BCA → GoPay · → 100.000 (+adm 2.500)` | `transfer` |
| `bca 100` *(awal = nama rekening tanpa `>`)* | `[bca ▾] 100` | *(belum lengkap)* | `perlu tujuan` |
| `- cash 50 gopay` *(barang = nama rekening, dipaksa pengeluaran)* | `- cash 50 [gopay ▾] [pilih kat ▾]` | `Cash · -50.000` | `perlu kategori` |
| `nasi uduk 25 cash` *(barang baru)* | `nasi uduk 25 [cash ▾] [pilih kat ▾]` | `Nasi uduk · -25.000` (`▲`) | `perlu kategori` |
| `ramen dana` | `ramen [dana ▾]` | *(belum masuk receipt)* | `tanpa harga` |
| `11` / `11/02` / `11/01/27` | `11 ────────────────── 11 Des '26` (`#FFD65A`) | *(judul blok tanggal tanpa garis depan + pemisah otomatis)* | *(header blok)* |
| `31/06` | `31/06` (`#F06464`) | *(tidak valid)* | `tanggal tidak valid` |

### Ringkasan Aturan Parser
- **Jenis**: `+` di awal baris = pemasukan, `-` di awal baris = pengeluaran, tanpa penanda = pengeluaran. Transfer **tanpa penanda awal**: baris diawali nama rekening otomatis terdeteksi transfer (`perlu tujuan` bila belum ada `>` + rekening tujuan; awali `-` untuk memaksa pengeluaran biasa).
- **Nominal**: `18` dan `18k` = `18.000`, `5jt` = `5.000.000`, `18.500` apa adanya (angka `< 1.000` dikali `1.000`).
- **Kategori**: Diingat per **nama barang dan jenis**. Dropdown hanya menampilkan kategori yang sesuai jenis (`+` kategori pemasukan, `-` kategori pengeluaran).

---

## Data Contoh Resmi (Sesi 2 Tanggal: `11/06` & `12/06`)

```text
HEADER: [ × ]  NEW ENTRIES (11/06 – 12/06 · 5 BARIS)

ZONE A — LIVE RECEIPT PREVIEW                              +4.957.000 net
  - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
  Kopi · 11/06         Coffee · GoPay                -18.000    ✓
  Gaji · 11/06         Salary · BCA               +5.000.000    ✓
  BCA → Bank Jago      Transfer · 11/06            → 500.000    ✓
  Nasi uduk · 11/06    ! PERLU KATEGORI · Cash       -25.000    ▲

ZONE B — ~$ INPUT                         OK:3  !FIX:2
  01  11 ────────────────────────────────────────── 11 Des '26
  02  kopi 18 [gopay ▾] [Coffee ▾]                               ok
  03  + gaji 5jt [bca ▾] [Salary ▾]                              ok
  04  [bca ▾] → [jago ▾] 500                               transfer
  05  nasi uduk 25 [cash ▾] ▌                          [pilih kat ▾]
  06  12/12 ─────────────────────────────────────── 12 Des '26
  07  ramen [dana ▾]                                    tanpa harga

EXTRA-KEYS (2 BARIS):
  Row 1: [ Meal ]  [ Groceries ]  [ .. ]             [ SIMPAN (3) ]
  Row 2: [ + ] [ - ] [ +tgl ] [ > ] [ adm ] [ k ] [ jt ] [ TAB ]
```

---

## Daftar Frame & Keadaan yang Wajib Didesain (7 Frame + 1 Perilaku)

1. **Frame 1 — Sebelum simpan (`1. Before Save`)**:
   - Menampilkan sesi 2 tanggal (`11/06` & `12/06`) lengkap pada struktur 3-zona: `3` baris siap (`kopi 18`, `+ gaji 5jt`, `bca > jago 500`) dan `2` baris bermasalah (`nasi uduk 25` `perlu kategori`, `ramen` `tanpa harga`), header `SIMPAN (3)`, buffer header `OK:3 !FIX:2`, dan Extra-Keys 2 baris (`+`, `-`, `+ tgl`, `>`, `adm`, `k`, `jt`, `TAB`).
2. **Frame 2a — Setelah simpan, masih ada sisa (`2a. Partial Save — Remainder`)**:
   - Editor **tetap terbuka**.
   - Tampil ringkasan redup `✓ 3 tersimpan` (`#968C82`).
   - Hanya baris belum siap yang tersisa, masing-masing tetap di bawah judul tanggalnya:
     - `11/06` → `nasi uduk 25 [cash ▾] [pilih kat ▾]`
     - `12/06` → `ramen [dana ▾] tanpa harga`
   - Header berubah menjadi `SIMPAN (0)` (redup/disabled) dan buffer `OK:0 !FIX:2`.
3. **Perilaku setelah semua siap (`All Saved — Behavior Only, Layar Transactions Menyusul`)**:
   - Fokus desain visual saat ini hanya pada layar **tambah transaksi (`new entries`)**; saat semua baris siap dan disimpan, editor tertutup otomatis dan kembali ke layar `Transactions` v1 yang ada dengan notifikasi snackbar `"N transaksi disimpan"`. *(Redesign layar `Transactions` ditunda ke tahap berikutnya.)*
4. **Frame 3 — Keadaan kosong (`3. Empty State`)**:
   - Struktur 3-zona tetap utuh dalam keadaan kosong: Zone A kosong/siap menerima entri, Zone B menampilkan baris `01` dengan kursor aktif `#FFD65A` + satu baris contoh redup (`kopi 18 gopay`), header `SIMPAN (0)`, dan Extra-Keys 2 baris aktif.
5. **Frame 4 — Mengetik + saran inline (`4. Typing + Autocomplete`)**:
   - Menampilkan dua momen saran utama: mengetik potongan nama rekening (`kopi 18 go▌` → popover saran `GoPay` → berubah jadi chip `[gopay ▾]`) serta anotasi/varian mengetik nama rekening di awal baris (`bca▌` → saran `>` muncul di Extra-Keys Baris 1 → lanjut saran rekening tujuan).
6. **Frame 5 — Dropdown chip terbuka (`5. Chip Picker Dropdown`)**:
   - Mengetuk `[pilih kat ▾]` pada baris pengeluaran `nasi uduk 25` membuka dropdown kategori pengeluaran saja (`Meal`, `Coffee`, `Beverage`, `Groceries` — tanpa `Salary`), atau mengetuk `[gopay ▾]` membuka daftar rekening.
7. **Frame 6 — Konfirmasi tutup sebelum simpan (`6. Close Confirm Dialog`)**:
   - Ketuk `×` saat masih ada baris belum tersimpan → dialog konfirmasi (pola sama dengan form budget: ringkasan jumlah baris belum tersimpan, tombol `Buang` `#F06464` & `Lanjut edit`).
8. **Perilaku Paste Multi-Baris (terdokumentasi)**:
   - Menempelkan teks banyak baris otomatis dipecah menjadi baris-baris field terpisah dan langsung di-parse per baris.

---

## Acceptance Checks
- [ ] **Struktur 3-Zona Utuh**: Header `SIMPAN (N)` + Zone A (`Live Receipt Preview`) + Zone B (`~$ INPUT` 1 field/baris + `OK`/`FIX` + gutter + blok tanggal + chip inline) + Extra-Keys 2 baris (`Baris 1` kontekstual + `Baris 2` `+`, `-`, `+ tgl`, `>`, `adm`, `k`, `jt`, `TAB`).
- [ ] **Sintaks Terbaru**: Penanda awal `+` / `-` (default pengeluaran), transfer diawali nama rekening + `>` (`[bca ▾] → [gopay ▾]`, `perlu tujuan` bila tanpa `>`), tanpa `@`/`#`, kategori terfilter jenis, nominal `18` & `18k` = `18.000`.
- [ ] **Palet Tenang & WCAG AA**: `#1A1A1A`, `#F0ECE4` (nominal putih netral), `#B0A898`, `#968C82` (`>= 4.5:1` menggantikan `#6E6460`), `#FFD65A` khusus tanggal & `>`, `#EA5252`/`#F06464` khusus error, chip data-tinted alpha `15–22%`, status selalu dengan kata.
- [ ] **Font Bebas Bentrok**: `Fira Code` atau `Geist Mono` (BUKAN `JetBrains Mono`).
- [ ] **Lengkap 7 Frame + Paste Multi-Baris**: `Before Save`, `Partial Save`, `All Saved`, `Empty State`, `Typing + Autocomplete`, `Chip Dropdown`, `Close Confirm Dialog`.
