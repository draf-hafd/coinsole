# Design: import-transaction-history

## Context

`readPaymentImage` menghasilkan satu `ImageReadResult` per gambar dengan satu tanggal, semuanya pengeluaran. `ImportSheet` menampilkan satu kartu per gambar, `composeImportLine` hanya menulis baris `-`, dan `findDuplicates` menandai seluruh gambar.

Contoh riwayat Jago (1080 x 2400, 11 transaksi) sudah dicoba dengan Vision: semua nama, tanggal, tanda, nominal, dan label jenis terbaca benar. Tata letaknya tetap: avatar berinisial di kiri (x < 0,14), nama dan tanggal mulai x sekitar 0,18, nominal dan label jenis rata kanan (x sampai 0,96). Nama sebaris dengan nominal, tanggal sebaris dengan label jenis. Keluaran ML Kit belum diperiksa.

## Goals / Non-Goals

**Goals:** satu screenshot riwayat menjadi banyak baris yang benar; yang meragukan diputuskan pengguna; tidak ada pencatatan ganda diam-diam.

**Non-Goals:** app selain Jago; menebak rekening lawan dari nama; mencocokkan riwayat dengan struk per item; tanggal relatif seperti `Hari ini` pada baris (tidak ada contohnya).

## Decisions

### 1. Model
`HistoryRead extends ImageReadResult` berisi `List<HistoryRow>` dan `hasCutRows`. `HistoryRow` = `{description, amount, date, flow, label}` dengan `HistoryFlow {outgoing, incoming, unknown}`. Jenis yang dicatat adalah `ImportKind {expense, income, transfer}`, terpisah dari `flow` karena pengguna boleh menggantinya. `ImportEntry` mendapat `kind` (bawaan `expense`), `flow`, dan `otherAccountId`. Pilihan pengguna per baris (`selected`, `kind`, `otherAccountId`) disimpan di `ImportImage`, bukan di hasil baca.

### 2. Membaca riwayat
Berkas baru `history_reader.dart`, murni. Jangkarnya nominal `Rp` bertepi kanan di atas 0,85. Untuk tiap jangkar: keterangan = potongan sebaris di kiri nominal yang mulai di antara 0,14 dan nominal itu (avatar terbuang karena posisinya); tanggal = `findDate` pada baris tepat di bawahnya; label = teks kanan di baris itu. Baris tanpa keterangan, nominal, atau tanggal dianggap terpotong: dilewati dan menyalakan `hasCutRows`. Tanggal baris tetangga tidak dipinjam karena bisa salah hari.

Tanda dibaca dari karakter sebelum `Rp` (`-`, `−`, `–`, `+`); tanpa tanda = `unknown`. `findRupiah` membuang tanda, jadi tanda dibaca terpisah.

Gambar dianggap riwayat Jago bila ada minimal satu baris lengkap berlabel dikenal di bawah judul yang memuat `Aktivitas`, atau minimal dua baris lengkap berlabel dikenal (`Belanja`, `Uang keluar`, `Uang masuk`, `Top up`, `Pemasukan`) tanpa judul. Label tetap diwajibkan walau judulnya cocok, karena `Aktivitas` juga dipakai app lain dan rekening Jago terisi otomatis. Baris berlabel lain di layar yang sama tetap dibaca. Pemeriksaan ini dijalankan **sebelum** aturan status tidak selesai dan bukti pembayaran, karena nama di dalam riwayat bisa memuat kata seperti `pending` atau `berhasil`.

### 3. Jenis dan centang awal

| Terbaca | Jenis awal | Centang |
|---|---|---|
| `-` | Expense | ya |
| `-` dengan label `Top up` | Transfer (Expense bila hanya ada satu rekening aktif) | ya |
| `+` | Income | ya |
| tanpa tanda | Income bila label `Pemasukan`, selain itu Expense | tidak |
| sudah tercatat, atau ada di gambar lain | sesuai aturan di atas | tidak |

Contoh nominal tanpa tanda berwarna abu-abu dan artinya belum pasti; pengguna yang memutuskan.

### 4. Kartu riwayat

```
 +--------------------------------------+
 | [img] Bank Jago history            x |
 |       11 found · 8 selected          |
 |                        Select all    |
 | [x] warung sayur maju         -8.000 |
 |     24 Dec · Expense               > |
 | [x] budi santoso            -200.000 |
 |     20 Dec · Transfer · Choose acc > |
 | [ ] nasi rames               -25.000 |
 |     21 Dec · Already recorded      > |
 | Account                       Jago > |
 +--------------------------------------+
```

Kotak centang punya area ketuk 44 sendiri; bagian lain dari baris membuka sheet docked `Edit row` berisi jenis (`AppSegmentedFilter`) dan, untuk transfer, rekening lawan (`CapturePickerList` tanpa rekening gambar). `Select all` berganti `Clear all` bila semua tercentang. Baris tidak tercentang diredupkan. Baris tanpa tanda menampilkan nominal tanpa `+`/`-` dan petunjuk `Check type` selama belum dicentang atau diganti jenisnya, supaya alasan tidak tercentangnya jelas. Nominal bertanda, `income` hijau. Tombol utama tetap `Add N lines` dan menghitung baris tercentang.

### 5. Transfer
Rekening gambar adalah satu sisi; `flow` menentukan arahnya: keluar = rekening gambar ke lawan, masuk = lawan ke rekening gambar, tanpa tanda dianggap masuk bila label `Pemasukan`, selain itu keluar. Transfer tercentang yang belum punya kedua rekening menahan tombol utama dan ditandai `Choose account`, karena baris transfer tanpa asal tidak dapat ditulis. Mengganti rekening gambar menjadi sama dengan rekening lawan mengosongkan rekening lawan.

### 6. Menjadi teks
Pengeluaran `- nama 8.000 Jago Kategori` (tetap), pemasukan `+ nama 14.000 Jago Kategori` dengan saran kategori berjenis income, transfer `Jago > GoPay 200.000` tanpa keterangan karena kata tambahan bisa terbaca sebagai rekening. Semua diuji terbaca kembali lewat `LineEntryParser`. Riwayat tersusun terbaru dulu, jadi baris tiap gambar dibalik sebelum `importEntries` agar urutan dalam satu hari benar.

### 7. Sudah tercatat
Pencocokan per baris: tanggal, nominal, dan arah. Keluar dicocokkan dengan `expense` dan transfer keluar; masuk dengan `income` dan transfer masuk; tanpa tanda dengan keduanya. Pencocokan memakai **hitungan**, bukan himpunan: dua pembelian 8.000 di hari yang sama dengan satu sudah tercatat hanya menandai satu baris. DAO mendapat query hitungan per tanggal, jenis, dan nominal; sesi `new entries` ikut dihitung. Rekening tidak ikut dicocokkan karena transaksi lama bisa tanpa rekening.

Antar gambar dalam satu pemilihan: baris yang sama (tanggal, nominal, arah, keterangan) dengan baris gambar sebelumnya ditandai `In another image`, juga memakai hitungan. Bukti pembayaran tunggal yang tanggal dan nominalnya sama dengan baris riwayat menandai baris riwayatnya, bukan buktinya, agar tidak keduanya hilang. Tanda dapat diabaikan dengan mencentang barisnya.

## Risks / Trade-offs

- [Struk yang dicatat per item tidak cocok dengan satu nominal total di riwayat, sehingga bisa tercatat dua kali] → diterima, disampaikan ke pengguna; baris tetap diperiksa sebelum ditambahkan.
- [ML Kit membaca tanda minus atau kolom dengan cara berbeda dari Vision] → task pertama mengambil keluaran keduanya; bila tanda sering hilang, baris menjadi tanpa tanda dan tidak tercentang, bukan salah jenis.
- [Tata letak Jago berubah atau huruf diperbesar] → ambang relatif; bila gagal hasilnya `Couldn't read this image`.
- [Riwayat memuat nama orang lain] → gambar tidak pernah masuk repo; nama dan nominal di fixture diganti sebelum disimpan.
