# Design: home-history-polish

## Context

`calculateAllowance` menyisihkan `max(target, savedNet, 0)` di semua mode. Saldo rekening dihitung `_balanceSql` dari saldo awal ditambah seluruh transaksi; tanggal saldo awal tidak disimpan.

`rangeFilterProvider` kini memakai periode berjalan sebagai bawaan, diterapkan setelah periode termuat. Pencarian History menyaring hanya di dalam rentang aktif. Tema tidak mengatur `splashFactory`, jadi `InkWell` memakai percikan dan sorotan Material.

## Goals / Non-Goals

**Goals:** hasil periode lewat terbaca jelas beserta asal angkanya, dengan saldo rekening pada waktu yang sama; History dibuka pada hari ini tanpa merusak pencarian; satu umpan balik tekan di seluruh aplikasi.

**Non-Goals:** saldo historis di detail rekening; perubahan angka grid bento; umpan balik baru pada elemen yang sekarang tidak punya (`GestureDetector`); getaran.

## Decisions

### 1. Target tetap dihitung untuk periode lewat
Keputusan pengguna: target yang tidak terpenuhi ditampilkan sebagai `Over by`. Rumus `calculateAllowance` dan `DailyAllowance.savings` tidak berubah dari sebelum change ini. Alternatif memakai tabungan nyata dan baris `Savings short by` terpisah sempat dipilih, lalu dibatalkan pengguna.

### 2. Susunan hero periode lewat

```
Period result                      Ended
Over by Rp 240.045                  (o)
Spent Rp 2.105.052 of Rp 1.865.007
Avg Rp 72.588 / day · 29 days

In +2,87jt  Out -2,11jt    Saved 745k/1jt
```

Pembanding `of` adalah basis dikurangi tabungan periode (jatah belanja), bukan basis penuh, sehingga selisih kedua angka sama dengan angka utama dan `Over by` tidak terlihat bertentangan. Bila tabungan melebihi basis, pembandingnya `Rp 0`. Nominal utama putih, atau `expense` saat lebih. `Ended` memakai gaya `Day N / M`. Baris `Spent` dan `Avg` `textSecondary`, menyusut (`FittedBox`) di layar sempit. Saat saldo disamarkan semua nominal termasuk rata-rata ikut disamarkan, karena rata-rata kali jumlah hari membuka totalnya, dan warna peringatan tidak tampil. Periode lewat tanpa uang tetap memakai tampilan `Spending this period`.

### 3. Saldo rekening di akhir periode
Query saldo menerima batas tanggal opsional (`transaction_date <= akhir periode`) pada kedua subquery; tanpa batas perilakunya sama. Kartu Home memakainya hanya pada mode `past`, termasuk chip, baris, dan total. Datanya harus dimuat ulang pada semua kejadian yang memuat ulang `accountBalancesProvider`. Penanda `at 25 Dec` bergaya `micro` di samping judul, dan turun ke bawah judul bila tidak muat. Rekening arsip tetap tidak tampil, sama seperti sekarang.

### 4. Rentang bawaan Day
`rangeFilterProvider` mulai dari `RangeFilter.now(RangeUnit.day)` tanpa menunggu daftar periode, sehingga `_defaultRange`, pendengar `salaryPeriodProvider`, dan skeleton History yang menunggu periode dihapus. Bila hari berganti (`todayProvider` diperbarui saat aplikasi dibuka lagi, saat berpindah tab, dan sebelum tombol tambah menentukan tanggal awal) dan rentang masih hari ini yang lama, rentang pindah ke hari baru; pilihan lain tidak disentuh. `todayProvider` dipindah ke `core/` agar tidak ada impor melingkar antara `dashboard_state` dan `transaction_state`. Tanggal awal tombol tambah dari History tetap mengikuti rentang, jadi bawaannya hari ini.

Dari Home pada periode lewat, `History ›` memasang `RangeFilter.period(periode itu)` sebelum berpindah, karena bawaan `Day` akan menampilkan hari ini saat pengguna sedang mengevaluasi periode lama.

### 5. Pencarian dari Day
Tanpa perubahan, pencarian hanya memeriksa hari ini. Membuka pencarian saat rentang `Day` memindahkannya ke periode berjalan (Month bila tidak ada) dan mengingat hari itu; menutup pencarian mengembalikannya, kecuali pengguna mengganti rentang selama mencari. Rentang lain tidak diubah. Alternatif `All` ditolak karena memuat seluruh riwayat setiap kali mencari.

### 6. Umpan balik tekan
Tema: `splashFactory: NoSplash.splashFactory`, `splashColor` dan `highlightColor` transparan, `overlayColor` transparan saat ditekan untuk `TextButton`, `IconButton`, dan sel kalender. `TextButton` dan `IconButton` meredupkan warna teks atau ikonnya ke 0,6 selama ditekan: `TextButton` lewat `foregroundColor` tema, `IconButton` lewat `AppTheme.pressStyle` di tombolnya, karena `foregroundColor` tema membuat `IconButton` mengabaikan warna ikon warisan; sel kalender tidak punya jalan untuk itu, tetapi langsung berubah emas saat dipilih. Warna fokus keyboard tidak diubah.

`AppPressable` (`core/widgets/app_pressable.dart`) membungkus `InkWell` dan meredupkan isinya ke 0,6 saat ditekan; pengembalian 120 ms, dan ketukan cepat tetap terlihat minimal 80 ms. Tanpa `onTap` tidak ada efek. Semua `InkWell` di `lib/` diganti dengannya, sehingga semantik, fokus, dan area ketuk tidak berubah. `AppButton`, `AppIconButton`, dan `PinPad` sudah punya umpan balik sendiri dan tidak disentuh. Alternatif sorotan warna lain ditolak: kotak di belakang ikon itulah yang mengganggu.

## Risks / Trade-offs

- [History kosong di pagi hari] → pesan `No-spend day` sudah ada dan heatmap tetap menunjukkan hari lain.
- [`Opacity` di baris daftar panjang] → lapisan hanya dibuat saat ditekan; pada 1,0 tidak ada biaya gambar tambahan.
- [Mengganti sekitar 45 tempat memicu perubahan tak sengaja] → penggantian mekanis dengan parameter yang sama, dan satu tes sumber yang menolak `InkWell` di luar `AppPressable`.
- [Periode sebelum rekening dipakai menampilkan saldo awal seolah sudah ada] → diterima; tanggal saldo awal tidak disimpan.
- [`Adjust balance` hanya berlaku mulai tanggalnya, dan rekening yang kini diarsipkan tidak ikut total] → diterima dan sudah disampaikan ke pengguna.
