# PRODUCT — Coinsole (`~$ coinsole` · Rebrand dari Pixel Pocket)

> **Phase:** `Phase 1 — Spec Alignment (Menunggu Persetujuan)` · **Sumber Utama Keputusan:** `pixel-pocket-app/docs/superpowers/specs/2026-12-15-line-entry-design.md` + mockup `capture-layout.html`, `palette-calm.html`, `save-flow.html`

## Overview
- **One-liner**: Offline-first personal finance mobile app (Flutter + Drift SQLite) that tracks daily transactions across bank accounts, e-wallets, and cash, calculates safe **daily allowance** per salary period after savings, and replaces the multi-step add-transaction form with a **Termux-styled, Orwal-inspired multi-line text editor** (one line = one transaction, multiple dates per session, live receipt preview + buffer + inline tappable chips + 2-row Extra-Keys).
- **Target User(s)**: Salaried workers, developers, and freelancers in Indonesia who want to record multiple daily transactions quickly in one go across multiple accounts (`BCA`, `GoPay`, `DANA`, `Bank Jago`, `Cash`) without internet or backend sign-up.
- **Surface(s) & Viewport(s)**: Mobile iOS/Android (`390×844`)
- **Surface Mode**: `Operate`
- **Language & Locale**: Mixed Indonesia/English consistent with current app & line-entry decision spec — Indonesian Rupiah (`18` & `18k` → `18.000`, `5jt` → `5.000.000`, `18.500` apa adanya), Indonesian accounts & merchants (`BCA`, `GoPay`, `DANA`, `Bank Jago`, `Cash`, `Kopi`, `Nasi Uduk`, `Ramen`, `Gaji`), and concise status labels (`ok`, `transfer`, `perlu kategori`, `tanpa harga`, `perlu tujuan`, `tanggal tidak valid`, `SIMPAN (N)`).
- **Source / Status**: **Targeted Redesign** of shipped Flutter v1.4.0 app (`/Users/admin/Desktop/Connecthink/projects/portofolio/pixel-pocket/pixel-pocket-app`). Preserves 100% of Drift data model (with schema v7 category-memory table per item name + type) and v1 financial engines; proves the new terminal design language on **`terminal-capture`** first before scaling to other screens.

## Scope & Anti-Goals
- **In Scope Now (P0–P2)**:
  - **`terminal-capture` (`P0 — Lock first`)**: Layar `new entries` — mempertahankan struktur 3-zona desain saat ini (**Zone A** Live Receipt Preview, **Zone B** Buffer `STDIN · TERMUX` 1 field per baris dengan gutter nomor baris + judul tanggal kuning + chip inline + status di kanan, dan **Extra-Keys 2 baris** di atas keyboard), parser baris dengan penanda awal `+`/`-` & transfer otomatis diawali rekening, ingatan kategori per nama barang & jenis, multi-tanggal per sesi, serta seluruh alur simpan & edge states.
  - **`dashboard` (`P1 — Trigger only for now`)**: Tetap mempertahankan struktur v1 untuk sementara, cukup menampilkan tombol/pemicu masuk ke `terminal-capture` (gaya penuh layar lain menyusul setelah `terminal-capture` teruji).
  - **`edit-transaction` (`P2`)**: Mengedit transaksi yang sudah tersimpan tetap memakai **form lama (`transaction_form_sheet.dart`) yang dirapikan gayanya** agar serasi — **bukan** lewat editor baris.
  - **Later (`Next Change`)**: Gaya penuh terminal untuk `Dashboard`, `Transactions`, `Chart`, `Settings`, `Unlock PIN`, `Account Detail` menyusul sebagai change terpisah setelah gaya dasar di `terminal-capture` disetujui.
- **Explicitly Out of Scope**: Input suara (voice), pindai struk (receipt scan), tagihan rutin (recurring bills), berbagi buku (shared books).
- **Anti-Goals**:
  - Jangan sampai mencatat satu transaksi sederhana jadi lebih lambat dari form lama.
  - Jangan terlalu banyak warna (tenang, terbatas, nominal netral putih, bukan pelangi).
  - Jangan menghapus atau menyederhanakan struktur 3-zona (`Zone A` + `Zone B` + `Extra-Keys 2 baris`).

## Primary Jobs-to-be-Done
1. **Catat satu atau banyak transaksi dalam satu sesi (multi-tanggal)**: Ketik `kopi 18 gopay` (atau `- kopi 18 gopay`), `+ gaji 5jt bca`, `bca > jago 500`, atau blok tanggal `11/06` & `12/06` tanpa `@` dan tanpa `#`; pantau ringkasan net di `Live Receipt Preview`; koreksi rekening/kategori langsung lewat chip dropdown inline; simpan semua baris yang siap tanpa kehilangan baris yang masih perlu diperbaiki.
2. **Ingat kategori otomatis per nama barang & jenis**: Barang baru ditandai `perlu kategori`; dropdown hanya menampilkan kategori sesuai jenis (`+` kategori pemasukan, `-` kategori pengeluaran). Sekali dipilih, entri berikutnya otomatis mengenali kategori tersebut.
3. **Transfer bebas friksi tanpa prefix**: Awali baris dengan nama rekening (`bca`) → sistem mendeteksi transfer & memunculkan saran `>` di baris 1 Extra-Keys → pilih rekening tujuan → tampil sebagai `[bca ▾] → [gopay ▾]`. Baris diawali nama rekening tanpa `>` ditandai `perlu tujuan`; awali dengan `-` jika ingin memaksa pengeluaran biasa.
4. **Edit transaksi tersimpan secara presisi**: Buka form edit yang dirapikan (`edit-transaction`) untuk mengubah transaksi yang sudah tercatat di ledger.
5. **Pantau jatah harian, akun, budget, & histori** *(fitur v1 tetap utuh)*: Daily Allowance, Multi-Accounts, Transfers w/ Admin Fee, Category Budgets w/ Pace, Charts, PIN Lock, Google Sheets Backup (termasuk tab baru ingatan kategori).

## Core User Flows
- **Flow A (Primary — Multi-Line Terminal Entry)**: `Dashboard` / `Transactions` → Ketuk tombol tambah → `new entries` (`terminal-capture`) → Ketik 1 atau beberapa baris lintas tanggal (`11/06`, `12/06`) → Saran kontekstual muncul di dekat kursor & Extra-Keys Baris 1 (`go` → `[gopay ▾]`, atau rekening awal `bca` → saran `>` → rekening tujuan) → Ketuk `SIMPAN (N)` di header:
  - Jika masih ada baris bermasalah (`perlu kategori` / `tanpa harga` / `perlu tujuan` / tanggal invalid): editor tetap terbuka, tampil `✓ N tersimpan` redup, hanya baris belum siap yang tersisa di bawah blok tanggalnya.
  - Jika semua baris siap: editor tertutup, kembali ke `Transactions` dengan notifikasi `"N transaksi disimpan"`.
- **Flow B (Dismiss Guard)**: Menutup editor saat masih ada baris belum tersimpan → dialog konfirmasi tutup (pola sama dengan form budget).
- **Flow C (Paste Multi-Baris)**: Menempelkan teks banyak baris otomatis dipecah menjadi baris-baris field terpisah dan langsung di-parse.
- **Flow D (Edit Saved Transaction — P2)**: Ketuk baris di `Transactions` → buka `edit-transaction` (form lama yang dirapikan gayanya, bukan editor baris).

## Screen Inventory
| # | Surface | Screen Slug | Purpose | Priority |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `mobile` | `terminal-capture` | **Anchor Screen (`new entries`)** — Struktur 3-zona: `Zone A` (Live Receipt Preview), `Zone B` (Buffer `STDIN · TERMUX` 1 field/baris + gutter + blok tanggal + chip inline), & `Extra-Keys 2 baris`; 3 frame alur simpan + state kosong/saran/dropdown/konfirmasi | **P0 (Lock first)** |
| 2 | `mobile` | `dashboard` | Pemicu masuk ke `terminal-capture` (struktur penuh layar v1 dipertahankan sementara; restyle penuh menyusul) | P1 (Trigger) |
| 3 | `mobile` | `edit-transaction` | Form edit transaksi tersimpan (form lama `transaction_form_sheet.dart` dirapikan gayanya, bukan editor baris) | P2 |
| 4 | `mobile` | `transactions` | Daftar transaksi + titik masuk tombol tambah + target redirect setelah simpan penuh (`"N transaksi disimpan"`) | P2 (Follow-up) |
| 5 | `mobile` | `chart` / `settings` / `unlock-pin` / `account-detail` | Mengikuti bahasa visual setelah `terminal-capture` terkunci | Later |

## Realistic Sample Data (Two-Date Reference Session)
Semua eksplorasi dan spec memakai data Indonesia realistis (`BCA`, `GoPay`, `DANA`, `Bank Jago`, `Cash`, `Kopi`, `Nasi Uduk`, `Ramen`, `Gaji`) dengan aturan nominal `18` & `18k` = `18.000`, `5jt` = `5.000.000`, `18.500` apa adanya:
- Blok **`11/06`**:
  - `kopi 18 gopay` *(atau `- kopi 18 gopay`)* → chip `[gopay ▾]` `[Coffee ▾]` · hasil parse `-18.000` · status `ok` *(pengeluaran Rp18.000 dari GoPay)*
  - `+ gaji 5jt bca` → chip `[bca ▾]` `[Salary ▾]` · hasil parse `+5.000.000` · status `ok` *(pemasukan Rp5.000.000 ke BCA)*
  - `bca > jago 500` → chip `[bca ▾] → [jago ▾]` `500` · hasil parse `→ 500.000` · status `transfer` *(varian admin: `bca > gopay 100 adm 2,5` = Rp100.000 + biaya admin Rp2.500)*
  - `nasi uduk 25 cash` *(barang baru)* → chip `[cash ▾]` `[pilih kat ▾]` · hasil parse `-25.000` · status `perlu kategori`
- *(garis pemisah otomatis antar blok tanggal)*
- Blok **`12/06`**:
  - `ramen dana` → chip `[dana ▾]` · status `tanpa harga`

## Constraints, Tone & References
- **UX Copy Tone**: Tenang, ringkas, langsung ke inti, gaya terminal yang bersih — tidak cerewet dan tidak ramai warna.
- **Technical / Platform Constraints**: Flutter 3.x + Riverpod + Drift SQLite (schema v7 untuk tabel ingatan kategori per nama barang & jenis) + `go_router`. Parser murni Dart di `application/`. Arsitektur **1 TextField per baris** (Enter & paste multi-baris ditangani sendiri).
- **Primary Decision & Reference Files**:
  - Spec keputusan pengguna: `/Users/admin/Desktop/Connecthink/projects/portofolio/pixel-pocket/pixel-pocket-app/docs/superpowers/specs/2026-12-15-line-entry-design.md`
  - Mockup HTML acuan: `.../pixel-pocket-app/.superpowers/brainstorm/76830-1797339310/content/` (`capture-layout.html`, `palette-calm.html`, `save-flow.html`)
  - Referensi interaksi input baris: `projects/pixel-pocket/references/orwal/`
  - Screenshot app saat ini: `projects/pixel-pocket/references/` (`dashboard.png`, `transactions.png`, `chart.png`, `settings.png`, `unlock.png`)
