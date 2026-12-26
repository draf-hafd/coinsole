# capture-screen Specification

## Purpose
Layar penuh `new entries` bergaya terminal untuk mencatat banyak transaksi sekaligus: satu baris teks = satu transaksi, beberapa tanggal dalam satu sesi, preview struk langsung, kata rekening dan kategori diwarnai di dalam teks, tombol pilihan dan utilitas di atas keyboard yang menulis ke teks, simpan sebagian, dan konfirmasi saat menutup. Teks baris adalah satu-satunya sumber kebenaran; aturan baca baris ada di `line-entry-parser` dan `line-entry-resolution`.

## Requirements

### Requirement: Layar new entries
Layar `new entries` SHALL berupa layar penuh di luar shell (tanpa bar perintah dan tanpa grid bento) berisi, dari atas ke bawah: header, panel preview struk, editor input, dan extra-keys di atas keyboard sistem bertema gelap. Fokus SHALL langsung berada di baris pertama saat layar terbuka. Teks memakai font monospace aplikasi.

#### Scenario: Dibuka dari prompt
- **GIVEN** mode entri `Terminal`
- **WHEN** pengguna mengetuk prompt `add transaction...`
- **THEN** layar `new entries` terbuka dengan satu baris kosong berfokus dan keyboard muncul
- **AND** bar perintah tidak tampil

#### Scenario: Tanggal awal
- **GIVEN** pengguna membuka layar dari tab History yang memilih rentang bulan lampau
- **WHEN** layar terbuka
- **THEN** baris tanpa judul tanggal memakai tanggal awal yang sama seperti perilaku tombol tambah sebelumnya

### Requirement: Header sesi
Header SHALL berisi tombol tutup `×` (area ketuk minimal 44 poin), judul `NEW ENTRIES`, dan subjudul berisi rentang tanggal baris yang dihitung dan jumlah barisnya: `TODAY · 0 LINES` bila kosong, `11/12 · 2 LINES` untuk satu tanggal, `11/12 – 12/12 · 5 LINES` untuk beberapa tanggal. Setelah simpan sebagian, subjudul SHALL menampilkan sisa baris (`· 2 LEFT`).

#### Scenario: Sesi kosong
- **WHEN** layar baru dibuka
- **THEN** subjudul `TODAY · 0 LINES`

#### Scenario: Dua tanggal
- **GIVEN** lima baris dihitung berpecah di tanggal 11 dan 12 Desember
- **WHEN** header ditampilkan
- **THEN** subjudul `11/12 – 12/12 · 5 LINES`

#### Scenario: Sisa setelah simpan
- **GIVEN** simpan sebagian menyisakan dua baris
- **WHEN** header ditampilkan
- **THEN** subjudul berakhir `· 2 LEFT`

### Requirement: Preview struk
Panel `LIVE RECEIPT PREVIEW` SHALL menampilkan net sesi di kanan judul dan satu baris per entri atau transfer yang punya nominal, berurutan sesuai editor. Panel SHALL berisi `No ready entries yet · type below` saat kosong, setinggi paling banyak sekitar 192 poin dengan gulir otomatis ke entri terbaru, dan strip `↑ N earlier entries · scroll to view` bila ada lebih dari tiga baris tersembunyi di atas.

#### Scenario: Net sesi
- **GIVEN** `kopi 18k gopay` (Coffee), `+ gaji 5jt bca` (Salary), `bca > jago 500k`, dan `nasi uduk 25k cash` tanpa kategori
- **WHEN** preview ditampilkan
- **THEN** net menampilkan `+4.957.000 net`

#### Scenario: Banyak baris
- **GIVEN** tujuh baris yang punya nominal
- **WHEN** preview ditampilkan
- **THEN** panel bergulir ke baris terbaru dan strip `↑ 4 earlier entries · scroll to view` tampil

#### Scenario: Baris tanpa harga
- **WHEN** baris `ramen dana` tidak punya nominal
- **THEN** baris itu tidak muncul di preview tetapi tetap berstatus `no amount` di editor

#### Scenario: Kosong
- **WHEN** belum ada entri yang punya nominal
- **THEN** panel menampilkan `0 net` dan `No ready entries yet · type below`

### Requirement: Isi baris preview
Setiap baris preview SHALL berjudul `Deskripsi · dd/MM` (transfer `Asal → Tujuan · dd/MM`), bersubjudul `Kategori · Rekening` (transfer `Account transfer`), dan bernominal bertanda tanpa `Rp` (`-18.000`, `+5.000.000`, `→ 500.000`). Baris siap SHALL diberi ikon centang; baris yang kurang kategori SHALL diberi ikon peringatan, latar merah tipis, dan subjudul `! NEEDS CATEGORY · Cash`.

#### Scenario: Baris lengkap
- **GIVEN** `kopi 18k gopay` berkategori Coffee pada 11 Desember
- **WHEN** preview ditampilkan
- **THEN** baris memuat `Kopi · 11/12`, `Coffee · GoPay`, `-18.000`, dan ikon centang

#### Scenario: Transfer
- **GIVEN** `bca > jago 500k` pada 11 Desember
- **WHEN** preview ditampilkan
- **THEN** baris memuat `BCA → Bank Jago · 11/12`, `Account transfer`, dan `→ 500.000`

#### Scenario: Kurang kategori
- **GIVEN** `nasi uduk 25k cash` tanpa kategori
- **WHEN** preview ditampilkan
- **THEN** baris bertanda peringatan dengan subjudul `! NEEDS CATEGORY · Cash`

### Requirement: Biaya admin di preview
Transfer yang punya biaya admin SHALL menampilkan biaya itu di preview sebagai baris transaksi sendiri tepat di bawah baris transfernya, sesuai yang akan tersimpan: judul `Admin fee · dd/MM`, subjudul `Admin Fee · Rekening asal`, nominal pengeluaran `-2.500`, dan ikon centang bila transfernya siap. Nominal itu tetap dihitung dalam net sesi. Transfer tanpa biaya admin SHALL tidak punya baris tambahan, dan baris itu SHALL tidak menambah hitungan baris di header maupun `OK`/`!FIX`.

#### Scenario: Transfer dengan biaya admin
- **GIVEN** `bca > jago 500k adm 2,5k` pada 11 Desember
- **WHEN** preview ditampilkan
- **THEN** baris transfer `BCA → Bank Jago · 11/12` diikuti baris `Admin fee · 11/12`, `Admin Fee · BCA`, dan `-2.500` tepat di bawahnya
- **AND** net sesi sudah termasuk pengurangan 2.500

#### Scenario: Transfer belum siap
- **GIVEN** transfer berbiaya admin yang belum lengkap (misalnya tanpa tujuan)
- **WHEN** preview ditampilkan
- **THEN** tidak ada baris biaya admin untuk transfer itu

#### Scenario: Transfer tanpa biaya admin
- **GIVEN** `bca > jago 500k`
- **WHEN** preview ditampilkan
- **THEN** tidak ada baris `Admin fee` di bawah transfer

#### Scenario: Jumlah baris
- **GIVEN** satu transfer dengan biaya admin
- **WHEN** header menghitung baris
- **THEN** jumlah baris tetap satu

#### Scenario: Transfer dengan biaya admin
- **GIVEN** `bca > jago 500k adm 2,5k` pada 11 Desember
- **WHEN** preview ditampilkan
- **THEN** baris transfer `BCA → Bank Jago · 11/12` diikuti baris `+ adm 2.500` tepat di bawahnya
- **AND** net sesi sudah termasuk pengurangan 2.500

#### Scenario: Transfer tanpa biaya admin
- **GIVEN** `bca > jago 500k`
- **WHEN** preview ditampilkan
- **THEN** tidak ada baris `adm` di bawah transfer

#### Scenario: Jumlah baris
- **GIVEN** satu transfer dengan biaya admin
- **WHEN** header menghitung baris
- **THEN** jumlah baris tetap satu

### Requirement: Editor baris
Editor SHALL menampilkan satu field teks per baris tanpa nomor baris, dengan header `~$ INPUT` dan hitungan `OK:n` dan `!FIX:m`. Menekan Enter SHALL membuat baris baru di bawah baris aktif dan memfokuskannya.

#### Scenario: Enter
- **GIVEN** fokus di baris `kopi 18k gopay`
- **WHEN** pengguna menekan Enter
- **THEN** baris kosong baru muncul di bawahnya dan berfokus

#### Scenario: Hitungan
- **GIVEN** tiga baris siap dan dua baris bermasalah
- **WHEN** editor ditampilkan
- **THEN** header editor menampilkan `OK:3` dan `!FIX:2`

### Requirement: Teks panjang membungkus
Teks sebuah baris yang lebih lebar dari editor SHALL membungkus ke baris visual berikutnya di dalam baris yang sama (seperti terminal atau editor kode), tanpa gulir horizontal. Satu baris tetap satu entri: Enter membuat entri baru, bukan baris visual baru. Editor SHALL menggulir agar kursor tetap terlihat di atas extra-keys. Baris tanggal tidak membungkus.

#### Scenario: Teks panjang
- **GIVEN** lebar layar 320 poin
- **WHEN** pengguna mengetik `makan siang bersama tim kantor di warung padang 85k`
- **THEN** teks berlanjut di baris visual berikutnya di dalam entri yang sama tanpa terpotong dan tanpa overflow

#### Scenario: Enter pada teks panjang
- **GIVEN** entri dengan teks yang membungkus dua baris visual
- **WHEN** pengguna menekan Enter
- **THEN** satu entri baru dibuat di bawah entri itu dan berfokus, dan entri pertama tetap satu entri

#### Scenario: Kursor terlihat
- **GIVEN** editor berisi banyak entri dan keyboard terbuka
- **WHEN** pengguna mengetik hingga teks membungkus ke baris visual baru
- **THEN** editor menggulir sehingga kursor tidak tertutup extra-keys

#### Scenario: Status dan pilihan
- **GIVEN** entri berstatus `ok` dengan teks yang membungkus
- **WHEN** baris ditampilkan
- **THEN** status `ok` berada di kanan sejajar baris visual pertama
- **AND** rekening dan kategori berwarna tampil setelah teks, tidak menimpa teks

### Requirement: Tata letak baris yang membungkus
Pada baris yang teksnya membungkus, seluruh teks termasuk kata rekening dan kategori berwarna SHALL mengalir sebagai satu teks yang sama, dan status SHALL tetap di kanan sejajar baris visual pertama.

#### Scenario: Teks membungkus dengan kata berwarna
- **GIVEN** entri `gaji bulan januari februari maret april 20000 bca groceries` yang membungkus dua baris visual
- **WHEN** baris ditampilkan
- **THEN** `bca` dan `groceries` tampil berwarna di dalam aliran teks yang sama, tanpa baris tambahan di bawahnya
- **AND** status berada di kanan sejajar baris visual pertama

### Requirement: Backspace pada baris kosong
Backspace pada baris yang teksnya kosong SHALL menghapus baris itu dan memindahkan fokus ke akhir baris sebelumnya, kecuali bila hanya tersisa satu baris. Perilaku yang sama SHALL tersedia lewat tombol `⌫` di extra-keys agar tidak bergantung pada keyboard sistem.

#### Scenario: Backspace di baris kosong
- **GIVEN** dua baris dan fokus di baris kedua yang kosong
- **WHEN** pengguna menekan Backspace atau `⌫`
- **THEN** baris kedua terhapus dan fokus berada di akhir baris pertama

#### Scenario: Satu baris tersisa
- **GIVEN** hanya satu baris kosong
- **WHEN** pengguna menekan Backspace
- **THEN** baris tetap ada dan tidak terjadi apa-apa

### Requirement: Tampilan judul tanggal
Baris yang dibaca sebagai judul tanggal SHALL tampil kuning disertai garis pemisah dan keterangan tanggal di kanan (`11 Dec '26`), atau merah dengan `invalid date` bila tidak valid.

#### Scenario: Judul tanggal valid
- **WHEN** pengguna mengetik `12/12` di sebuah baris
- **THEN** baris tampil kuning dengan garis dan keterangan `12 Dec '26` di kanan

#### Scenario: Judul tanggal tidak valid
- **WHEN** pengguna mengetik `31/06`
- **THEN** baris tampil merah dengan keterangan `invalid date`

### Requirement: Status baris
Setiap baris entri atau transfer SHALL menampilkan status di kanan berupa kata, tidak hanya warna: `ok` atau `transfer` (redup) untuk baris siap, dan kata merah `pick cat`, `no amount`, `needs target`, `invalid date`, `same account`, atau `needs account` sesuai masalah pertama. Baris bermasalah SHALL diberi garis merah tipis di atas dan bawah.

#### Scenario: Baris siap
- **WHEN** baris `kopi 18k gopay` berkategori Coffee
- **THEN** status `ok`

#### Scenario: Perlu kategori
- **WHEN** baris `nasi uduk 25k cash` belum berkategori terpilih, walau ada saran dari riwayat
- **THEN** status `pick cat` berwarna merah

#### Scenario: Transfer tanpa tujuan
- **WHEN** baris hanya berisi teks `bca`
- **THEN** status `needs target`

#### Scenario: Mengetuk pick cat
- **GIVEN** baris `nasi uduk 25k cash` berstatus `pick cat`
- **WHEN** pengguna mengetuk status `pick cat`
- **THEN** baris itu berfokus dan daftar kategori lengkap terbuka

#### Scenario: Perlu rekening
- **WHEN** baris entri belum punya rekening yang dipilih atau diketik
- **THEN** status `needs account` berwarna merah

### Requirement: Sorotan warna pada teks
Isi baris SHALL selalu berupa teks biasa yang dapat disunting. Kata yang dikenali sebagai rekening atau kategori SHALL diwarnai di tempatnya dengan warna rekening atau kategori itu (dicerahkan agar kontras minimal 4,5:1 terhadap latar editor, abu netral bila tanpa warna), tanpa latar, kotak, atau pindah tempat; nominal dan kata lain tetap berwarna netral. Tidak ada rekening atau kategori yang tersimpan di luar teks.

#### Scenario: Kata rekening diwarnai di tempat
- **GIVEN** rekening BCA berwarna biru
- **WHEN** pengguna mengetik `gaji bca`
- **THEN** teks tetap `gaji bca` dan kata `bca` berwarna biru begitu seluruh kata dikenali, tanpa muncul di tempat lain

#### Scenario: Kata kategori diwarnai di tempat
- **GIVEN** kategori Groceries berwarna hijau
- **WHEN** pengguna mengetik `belanja 120k groceries`
- **THEN** kata `groceries` berwarna hijau di dalam teks

#### Scenario: Warna tanpa data
- **GIVEN** rekening tanpa warna
- **WHEN** katanya dikenali
- **THEN** kata itu berwarna abu netral

#### Scenario: Menyunting teks
- **GIVEN** baris `kopi 18k gopay`
- **WHEN** pengguna menghapus satu huruf dari `gopay`
- **THEN** kata itu kembali netral karena tidak lagi dikenali

### Requirement: Kata yang diketik tetap teks
Kata yang diketik SHALL tidak pernah dihapus, dipindah, atau diubah oleh sistem: mengetik `bca` lalu spasi meninggalkan `bca` di tempatnya. Rekening dan kategori ditentukan semata-mata dari teks baris oleh pembaca baris; baris yang diawali nama rekening tanpa penanda dibaca transfer, dan `-` di awal baris memaksa pengeluaran biasa.

#### Scenario: Spasi setelah kata rekening
- **WHEN** pengguna mengetik `gaji bca` lalu spasi
- **THEN** teks menjadi `gaji bca ` dan kata `bca` tetap di tempatnya dengan warnanya

#### Scenario: Transfer
- **GIVEN** rekening aktif BCA dan Bank Jago
- **WHEN** pengguna mengetik `bca > jago 500k`
- **THEN** teks tetap persis seperti diketik dengan `bca` dan `jago` berwarna dan baris berstatus `transfer`

#### Scenario: Kata pertama dengan penanda
- **WHEN** pengguna mengetik `- cash 50k `
- **THEN** `cash` tetap teks deskripsi dan tidak diwarnai sebagai rekening

### Requirement: Memilih lewat tombol pilihan
Di baris pertama extra-keys, di sebelah kiri `SAVE`, SHALL tampil dua tombol terbagi untuk baris yang berfokus: pada entri `rekening` dan `kategori`, pada transfer `asal` dan `tujuan`. Seperti tombol `k`, `jt`, dan `adm`, tombol ini menulis teks ke baris. Label menampilkan kata yang sudah dikenali di baris (solid berwarna) atau saran (redup bergaris putus) atau petunjuk. Tombol nonaktif pada baris kosong dan baris tanggal.

#### Scenario: Tombol pada entri tanpa kata dikenali
- **GIVEN** fokus di baris `kopi 18k`, dengan rekening bawaan GoPay dan kategori Coffee dari riwayat
- **WHEN** extra-keys ditampilkan
- **THEN** tombol rekening menampilkan saran `gopay` dan tombol kategori menampilkan saran `Coffee` dalam gaya redup bergaris putus
- **AND** teks baris tetap `kopi 18k` dan berstatus `needs account`

#### Scenario: Tombol menampilkan kata yang diketik
- **GIVEN** fokus di baris `kopi 18k gopay`
- **WHEN** extra-keys ditampilkan
- **THEN** tombol rekening menampilkan `gopay` solid berwarna

#### Scenario: Tombol pada transfer
- **GIVEN** fokus di baris `bca > jago 500k`
- **WHEN** extra-keys ditampilkan
- **THEN** tombol `asal` menampilkan `bca` dan tombol `tujuan` menampilkan `jago`, tanpa tombol kategori

#### Scenario: Baris kosong
- **GIVEN** fokus di baris kosong
- **WHEN** extra-keys ditampilkan
- **THEN** kedua tombol redup dan tidak dapat ditekan

### Requirement: Mengetuk dan menahan tombol pilihan
Mengetuk label saat belum ada kata yang dikenali dan ada saran SHALL menulis nama saran itu ke baris di posisi kursor (dengan spasi pemisah), dan kata itu langsung diwarnai. Mengetuk penanda `▾` di ujung tombol atau menekan tahan label SHALL membuka daftar lengkap. Mengetuk label saat sudah ada kata yang dikenali, atau saat tidak ada saran, SHALL membuka daftar lengkap.

#### Scenario: Mengetuk saran
- **GIVEN** fokus di `kopi 18k` dan tombol kategori menampilkan saran `Coffee`
- **WHEN** pengguna mengetuk labelnya
- **THEN** teks menjadi `kopi 18k Coffee` dan kata `Coffee` berwarna kategori

#### Scenario: Saran di tengah teks
- **GIVEN** kursor di antara `kopi` dan `18k`
- **WHEN** pengguna mengetuk saran rekening `gopay`
- **THEN** `gopay` ditulis di posisi kursor dengan spasi yang rapi

#### Scenario: Tanpa saran
- **GIVEN** nama barang belum pernah tersimpan
- **WHEN** tombol kategori ditampilkan
- **THEN** tombol menampilkan petunjuk `category` dan mengetuknya membuka daftar lengkap

#### Scenario: Daftar lengkap lewat ▾
- **WHEN** pengguna mengetuk `▾` pada tombol rekening
- **THEN** daftar rekening terbuka di atas bar

#### Scenario: Daftar lengkap lewat tekan tahan
- **WHEN** pengguna menekan tahan label tombol kategori
- **THEN** daftar kategori terbuka di atas bar

#### Scenario: Kata sudah ada
- **GIVEN** baris `kopi 18k gopay`
- **WHEN** pengguna mengetuk label tombol rekening
- **THEN** daftar rekening terbuka untuk mengganti kata itu

### Requirement: Daftar pilihan rekening dan kategori
Daftar lengkap SHALL terbuka di atas bar tanpa menutup keyboard. Daftar kategori hanya memuat kategori yang cocok dengan jenis baris (expense dan both untuk pengeluaran; income dan both untuk pemasukan), tanpa Admin Fee, dengan saran di paling atas ditandai `suggested`. Memilih item SHALL menulis namanya ke teks baris (menggantikan kata sejenis yang sudah dikenali, atau menyisipkannya di posisi kursor) lalu menutup daftar; mengetuk di luar menutup tanpa perubahan.

#### Scenario: Daftar kategori pengeluaran
- **GIVEN** baris pengeluaran berstatus `pick cat` dan berfokus
- **WHEN** pengguna membuka daftar kategori lewat `▾` atau tekan tahan
- **THEN** daftar terbuka di atas bar berisi hanya kategori expense dan both, tanpa Salary

#### Scenario: Kategori disarankan
- **GIVEN** `nasi uduk` pernah disimpan sebagai Meal
- **WHEN** daftar kategori dibuka untuk baris `nasi uduk 25k`
- **THEN** Meal berada paling atas dengan tanda `suggested`

#### Scenario: Memilih kategori
- **WHEN** pengguna memilih Meal
- **THEN** daftar menutup, kata `Meal` tertulis di teks baris dengan warna kategori, dan status baris menjadi `ok`

#### Scenario: Memilih rekening
- **WHEN** pengguna membuka daftar rekening lewat `▾` dan memilih BCA
- **THEN** teks baris memuat kata `BCA` berwarna dan baris memakai BCA

#### Scenario: Ganti baris
- **GIVEN** daftar kategori terbuka
- **WHEN** pengguna mengetuk baris lain
- **THEN** daftar menutup dan tombol pilihan mengikuti baris yang baru berfokus

#### Scenario: Mengganti kata yang sudah ada
- **GIVEN** baris `kopi 18k gopay`
- **WHEN** pengguna membuka daftar rekening dan memilih BCA
- **THEN** teks menjadi `kopi 18k BCA` tanpa kata `gopay`

### Requirement: Extra-keys
Di atas keyboard SHALL tampil dua baris tombol. Baris pertama berisi tombol pilihan di kiri dan `SAVE (N)` di kanan (N = jumlah baris siap): emas saat N lebih dari nol, redup dan tidak aktif saat nol, dengan lebar tetap sehingga tombol pilihan menyusut dengan elipsis di layar sempit. Baris kedua berisi `+`, `-`, `+date`, `>`, `adm`, `k`, `jt`, `TAB`, dan `⌫`.

#### Scenario: Tombol simpan nonaktif
- **GIVEN** tidak ada baris siap
- **WHEN** extra-keys ditampilkan
- **THEN** `SAVE (0)` redup dan tidak dapat ditekan

#### Scenario: Tombol simpan aktif
- **GIVEN** tiga baris siap
- **WHEN** extra-keys ditampilkan
- **THEN** `SAVE (3)` berwarna emas

### Requirement: Tombol utilitas extra-keys
`+` dan `-` SHALL menyisipkan atau mengganti penanda jenis di awal baris aktif. `+date` SHALL menyisipkan baris kosong di bawah baris aktif dan memfokuskannya untuk mengetik tanggal. `>`, `k`, dan `jt` SHALL menyisipkan teksnya di posisi kursor. `adm` SHALL menyisipkan teksnya di posisi kursor hanya pada baris transfer dan SHALL tidak aktif (redup, tidak dapat ditekan) pada baris lain. `TAB` SHALL memindahkan fokus ke baris berikutnya dan membuat baris baru bila sudah di baris terakhir.

#### Scenario: Mengganti penanda jenis
- **GIVEN** baris `+ gaji 5jt`
- **WHEN** pengguna menekan `-`
- **THEN** baris menjadi `- gaji 5jt`

#### Scenario: Menambah baris tanggal
- **WHEN** pengguna menekan `+date`
- **THEN** baris kosong baru muncul di bawah baris aktif dan berfokus

#### Scenario: adm di baris transfer
- **GIVEN** baris transfer `bca > jago 500k` dengan fokus di akhir teks
- **WHEN** pengguna menekan `adm`
- **THEN** teks menjadi `bca > jago 500k adm` dengan kursor di akhir

#### Scenario: adm di baris biasa
- **GIVEN** fokus di baris pengeluaran `kopi 18k gopay` atau baris kosong
- **WHEN** extra-keys ditampilkan
- **THEN** tombol `adm` redup dan tidak dapat ditekan

#### Scenario: Menyisipkan di kursor
- **GIVEN** kursor di akhir teks `bca`
- **WHEN** pengguna menekan `>`
- **THEN** teks menjadi `bca >` dengan kursor di akhir

#### Scenario: TAB di baris terakhir
- **GIVEN** fokus di baris terakhir
- **WHEN** pengguna menekan `TAB`
- **THEN** baris kosong baru muncul dan berfokus

### Requirement: Tombol hapus extra-keys
Tombol `⌫` SHALL menghapus satu karakter sebelum kursor bila teks baris tidak kosong, dan selain itu berperilaku seperti Backspace pada baris yang teksnya kosong.

#### Scenario: ⌫ pada teks
- **GIVEN** teks `kopi 18k` dengan kursor di akhir
- **WHEN** pengguna menekan `⌫`
- **THEN** teks menjadi `kopi 18`

### Requirement: Menyimpan sesi
Menekan `SAVE (N)` SHALL menyimpan semua baris siap dalam satu operasi atomik. Bila masih ada baris bermasalah, editor SHALL tetap terbuka hanya berisi baris itu (masing-masing tetap di bawah judul tanggalnya) dengan banner redup `✓ N saved · M left to fix` dan tombol `SAVE (0)`. Bila semua baris tersimpan, layar SHALL menutup dan menampilkan snackbar `N transactions saved`. Bila penyimpanan gagal, tidak ada baris yang berubah dan pesan kesalahan SHALL ditampilkan.

#### Scenario: Simpan sebagian
- **GIVEN** tiga baris siap dan dua baris bermasalah
- **WHEN** pengguna menekan `SAVE (3)`
- **THEN** tiga transaksi tersimpan dan editor menyisakan dua baris dengan banner `✓ 3 saved · 2 left to fix`
- **AND** tombol menjadi `SAVE (0)`

#### Scenario: Semua tersimpan
- **GIVEN** semua baris siap
- **WHEN** pengguna menekan `SAVE`
- **THEN** layar menutup dan snackbar `3 transactions saved` tampil

#### Scenario: Gagal menyimpan
- **GIVEN** penyimpanan gagal
- **WHEN** pengguna menekan `SAVE`
- **THEN** semua baris tetap seperti semula dan pesan kesalahan tampil

### Requirement: Menutup layar
Menutup layar (tombol `×`, gestur kembali, atau tombol kembali sistem) saat masih ada baris yang belum tersimpan SHALL menampilkan dialog `Close without saving?` berisi jumlah baris belum tersimpan (`5 unsaved lines will be lost (3 ready, 2 need fixing).`) dengan tombol `Keep editing` dan `Discard` merah. Tanpa baris yang terhitung, layar SHALL menutup tanpa dialog.

#### Scenario: Ada baris belum tersimpan
- **GIVEN** lima baris terhitung
- **WHEN** pengguna menekan `×`
- **THEN** dialog tampil dengan ringkasan `3 ready, 2 need fixing`

#### Scenario: Keep editing
- **WHEN** pengguna memilih `Keep editing`
- **THEN** dialog menutup dan isi editor tidak berubah

#### Scenario: Discard
- **WHEN** pengguna memilih `Discard`
- **THEN** layar menutup tanpa menyimpan apa pun

#### Scenario: Editor kosong
- **GIVEN** tidak ada baris yang terhitung
- **WHEN** pengguna menekan `×`
- **THEN** layar menutup tanpa dialog

### Requirement: Teks contoh
Baris pertama pada sesi kosong SHALL menampilkan teks contoh redup `kopi 18k gopay` yang hilang begitu pengguna mengetik. Baris kosong lain SHALL tidak menampilkan teks contoh.

#### Scenario: Sesi kosong
- **WHEN** layar baru dibuka
- **THEN** baris pertama menampilkan `kopi 18k gopay` sebagai teks contoh

#### Scenario: Baris kosong biasa
- **GIVEN** sesi sudah punya baris lain
- **WHEN** baris kosong baru ditampilkan
- **THEN** tidak ada teks contoh

### Requirement: Keadaan kosong
Pada sesi kosong, di bawah editor SHALL tampil petunjuk singkat berisi contoh sintaks (`+ gaji 5jt bca`, `bca > jago 500k`, `11`, `11/02`) dan informasi bahwa teks banyak baris dapat ditempel.

#### Scenario: Baru dibuka
- **WHEN** layar dibuka dengan editor kosong
- **THEN** teks contoh `kopi 18k gopay` dan petunjuk sintaks tampil
- **AND** petunjuk hilang setelah ada baris yang terhitung

### Requirement: Tempel banyak baris
Menempelkan teks yang berisi karakter baris baru SHALL memecahnya menjadi satu entri per baris: baris tempelan pertama bergabung dengan teks sebelum kursor di baris aktif, baris terakhir bergabung dengan teks setelah kursor, dan baris di antaranya menjadi entri baru di bawah baris aktif. Baris kosong pada tempelan SHALL dibuang, dan fokus SHALL berada di akhir baris terakhir yang disisipkan. Teks satu baris tanpa karakter baris baru SHALL tetap disisipkan seperti biasa.

#### Scenario: Tempel tiga baris di baris kosong
- **GIVEN** satu baris kosong berfokus
- **WHEN** pengguna menempelkan `kopi 18k gopay`, `+ gaji 5jt bca`, dan `bca > jago 500k` yang dipisah baris baru
- **THEN** editor berisi tiga entri terpisah dengan warna dan status masing-masing
- **AND** fokus berada di akhir entri ketiga

#### Scenario: Baris tanggal dalam tempelan
- **WHEN** pengguna menempelkan `11/06`, `kopi 18k gopay`, `12/06`, dan `ramen 67k dana` yang dipisah baris baru
- **THEN** `11/06` dan `12/06` menjadi judul tanggal dan `kopi` bertanggal 11 Juni sedangkan `ramen` bertanggal 12 Juni

#### Scenario: Baris kosong dibuang
- **WHEN** tempelan berisi dua baris teks dipisah dua baris baru berturut-turut
- **THEN** hanya dua entri yang dibuat tanpa baris kosong di antaranya

#### Scenario: Tempel di tengah teks
- **GIVEN** baris `kopi |gopay` dengan kursor di antara `kopi ` dan `gopay`
- **WHEN** pengguna menempelkan `18k` lalu baris baru lalu `ramen 67k`
- **THEN** baris aktif menjadi `kopi 18k` dan entri berikutnya menjadi `ramen 67k gopay`

#### Scenario: Tempel satu baris
- **WHEN** pengguna menempelkan `kopi 18k` tanpa karakter baris baru
- **THEN** teks disisipkan di posisi kursor dan tidak ada entri baru

#### Scenario: Langsung diurai
- **WHEN** pengguna menempelkan beberapa baris
- **THEN** seluruh baris hasil langsung diurai (warna, status, preview, hitungan `OK`/`!FIX`)

#### Scenario: Windows dan Mac
- **WHEN** tempelan memakai pemisah baris `\r\n` atau `\r`
- **THEN** hasilnya sama seperti pemisah `\n`

### Requirement: Petunjuk kontekstual
Satu baris petunjuk redup SHALL tampil tepat di bawah baris yang berfokus sesuai kondisinya: `Tap > to transfer · prefix - for normal expense` bila baris hanya berisi nama rekening, `Tap category to pick · or type its name` bila berstatus `pick cat`, dan `Tap account to pick · or type its name` bila berstatus `needs account`. Baris tanpa masalah, baris kosong, dan baris tanggal SHALL tidak punya petunjuk, dan petunjuk SHALL hilang begitu masalahnya teratasi.

#### Scenario: Rekening saja
- **GIVEN** fokus di baris yang hanya berisi `bca`
- **WHEN** editor ditampilkan
- **THEN** petunjuk `Tap > to transfer · prefix - for normal expense` tampil di bawah baris itu

#### Scenario: Perlu kategori
- **GIVEN** fokus di baris `nasi uduk 25k cash` yang belum berkategori
- **WHEN** editor ditampilkan
- **THEN** petunjuk `Tap category to pick · or type its name` tampil

#### Scenario: Perlu rekening
- **GIVEN** fokus di baris `kopi 18k` tanpa rekening
- **WHEN** editor ditampilkan
- **THEN** petunjuk `Tap account to pick · or type its name` tampil

#### Scenario: Masalah teratasi
- **GIVEN** petunjuk `Tap category to pick · or type its name` sedang tampil
- **WHEN** pengguna memilih kategori
- **THEN** petunjuk hilang

#### Scenario: Pindah fokus
- **WHEN** fokus berpindah ke baris lain
- **THEN** petunjuk mengikuti kondisi baris yang baru berfokus

#### Scenario: Layar sempit
- **GIVEN** lebar layar 320 poin
- **WHEN** petunjuk tampil
- **THEN** teks membungkus atau dipotong tanpa overflow

### Requirement: Kategori arsip tidak dipakai entri baru
Layar `new entries` SHALL NOT mengenali, mewarnai, menyarankan, atau mendaftar kategori yang diarsipkan.

#### Scenario: Mengetik nama kategori arsip
- **GIVEN** Coffee diarsipkan
- **WHEN** pengguna mengetik `kopi 18k gopay Coffee`
- **THEN** `Coffee` tidak diwarnai, menjadi bagian deskripsi, dan baris berstatus `pick cat`

### Requirement: Baris scan di kartu input
Bagian bawah kartu `~$ INPUT` SHALL memuat satu baris tetap berisi keterangan `Offline OCR · max 10 imgs` di kiri dan tombol `Scan receipt` berikon di kanan (area ketuk minimal 44 poin). Baris ini SHALL NOT ikut bergulir bersama baris entri dan SHALL tetap tampil saat keyboard terbuka. Header layar SHALL NOT memuat tombol scan.

#### Scenario: Tombol scan
- **WHEN** pengguna mengetuk `Scan receipt`
- **THEN** pemilih gambar terbuka

#### Scenario: Banyak baris
- **GIVEN** sesi berisi lebih banyak baris daripada yang muat di layar
- **WHEN** pengguna menggulir baris entri dengan keyboard terbuka
- **THEN** baris scan tetap di tempatnya

#### Scenario: Layar sempit
- **GIVEN** lebar layar 320 poin
- **WHEN** baris scan ditampilkan
- **THEN** tombol tampil utuh dan keterangannya dipotong dengan elipsis bila tidak muat

### Requirement: Preview mengalah pada area ketik
Saat ruang tidak cukup, misalnya ketika keyboard terbuka, panel `LIVE RECEIPT PREVIEW` SHALL mengecil bertahap (tiga baris, dua, satu, hanya judul dan net, lalu hilang) sampai area ketik muat dua baris entri, atau minimal satu baris di layar terkecil. Baris yang tampil SHALL yang terbaru. Panel SHALL kembali seperti semula begitu ruangnya cukup. Tata letak SHALL NOT overflow.

#### Scenario: HP biasa setelah tiga entri
- **GIVEN** layar 390 x 844 dengan keyboard 336 poin dan tiga entri bernominal
- **WHEN** layar ditampilkan
- **THEN** area ketik setinggi minimal dua baris dan preview menampilkan entri terbaru yang masih muat

#### Scenario: Layar terkecil
- **GIVEN** layar 320 x 568 dengan keyboard 253 poin
- **WHEN** layar ditampilkan
- **THEN** preview hilang, area ketik muat minimal satu baris, dan baris scan tetap tampil tanpa overflow

#### Scenario: Keyboard ditutup
- **GIVEN** preview sedang mengecil karena keyboard
- **WHEN** keyboard ditutup
- **THEN** preview kembali menampilkan sampai tiga baris

### Requirement: Tombol bawah di atas navigasi sistem
Saat keyboard tertutup, seluruh baris tombol bawah `new entries` SHALL berada di atas bar navigasi sistem dan dapat diketuk. Saat keyboard terbuka, SHALL NOT ada jarak tambahan antara tombol dan keyboard.

#### Scenario: Navigasi tiga tombol
- **GIVEN** perangkat memakai navigasi tiga tombol
- **WHEN** keyboard ditutup
- **THEN** baris `+ - +date > adm k jt TAB ⌫` tampil utuh di atas bar navigasi

### Requirement: Baris hasil scan masuk ke sesi
Baris hasil scan SHALL ditambahkan di akhir sesi, terurut dari tanggal terlama, dengan judul tanggal `dd/MM/yyyy` di depan tiap tanggal yang berbeda dari tanggal yang sedang berlaku. Baris yang sudah ada SHALL NOT berubah teks maupun tanggalnya, dan baris kosong di akhir sesi SHALL dipakai lebih dulu. Fokus SHALL berpindah ke baris hasil pertama yang perlu diperbaiki, atau baris terakhir bila semuanya siap.

#### Scenario: Sesi kosong
- **GIVEN** `new entries` baru dibuka pada 24 Desember 2026
- **WHEN** hasil bertanggal 19 dan 23 Desember 2026 ditambahkan
- **THEN** sesi berisi `19/12/2026` beserta barisnya lalu `23/12/2026` beserta barisnya, tanpa baris kosong di awal

#### Scenario: Sesi berisi
- **GIVEN** sesi sudah berisi `kopi 18k gopay` bertanggal hari ini
- **WHEN** hasil bertanggal kemarin ditambahkan
- **THEN** `kopi 18k gopay` tetap di tempatnya dan bertanggal hari ini, dan hasilnya berada di bawah judul tanggal kemarin

#### Scenario: Tanggal yang sama
- **GIVEN** tanggal yang berlaku di akhir sesi adalah hari ini
- **WHEN** hasil bertanggal hari ini ditambahkan
- **THEN** tidak ada judul tanggal baru

#### Scenario: Menutup setelah scan
- **GIVEN** baris hasil scan belum disimpan
- **WHEN** pengguna menekan `×`
- **THEN** dialog `Close without saving?` tampil
