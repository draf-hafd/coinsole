# command-bar Specification

## Purpose

Mengatur bar perintah di bawah layar utama (Home, History, Chart, Settings): jalan pintas menambah transaksi, perpindahan antar tab lewat grid 2x2 yang menampilkan ringkasan angka tiap tab, dan aksi mengunci aplikasi.

## Requirements

### Requirement: Bar perintah tampil di keempat tab utama
Bar perintah SHALL tampil di bawah layar pada Home, History, Chart, dan Settings, berisi prompt tambah transaksi di kiri dan tombol bento di kanan. Bar SHALL menghormati area aman bawah perangkat dan SHALL NOT menutupi konten tab.

#### Scenario: Bar terlihat di setiap tab
- **WHEN** pengguna membuka salah satu dari empat tab utama
- **THEN** bar perintah terlihat di bawah layar dengan prompt `add transaction...` dan tombol bento

#### Scenario: Perangkat dengan area aman bawah
- **GIVEN** perangkat punya inset bawah (indikator gestur)
- **WHEN** bar perintah dirender
- **THEN** isi bar berada di atas inset itu dan latar bar menutup area inset

### Requirement: Prompt membuka form tambah transaksi
Mengetuk prompt atau tombol return-nya SHALL membuka layar `new entries` pada mode entri `Terminal`, atau sheet `New entry` pada mode `Form`, dengan tanggal awal yang sama seperti perilaku tombol tambah sebelumnya (mengikuti tab aktif). Prompt SHALL punya label aksesibilitas "Add transaction".

#### Scenario: Ketuk prompt
- **GIVEN** mode entri `Terminal`
- **WHEN** pengguna mengetuk prompt
- **THEN** layar `new entries` terbuka

#### Scenario: Pembaca layar
- **WHEN** layanan aksesibilitas membaca prompt
- **THEN** prompt terbaca sebagai tombol berlabel "Add transaction"

#### Scenario: Mode Form
- **GIVEN** mode entri `Form`
- **WHEN** pengguna mengetuk prompt
- **THEN** sheet `New entry` terbuka di atas tab aktif

### Requirement: Tombol bento menandai tab aktif
Tombol bento SHALL berupa kisi 2x2 dengan urutan kiri-atas Home, kanan-atas History, kiri-bawah Chart, kanan-bawah Settings. Kotak milik tab aktif SHALL berwarna aksen dan kotak lain berwarna netral. Area sentuh tombol SHALL minimal 44 x 44 piksel logis.

#### Scenario: Tab aktif History
- **GIVEN** tab History sedang aktif
- **WHEN** bar perintah dirender
- **THEN** hanya kotak kanan-atas pada tombol bento yang berwarna aksen

#### Scenario: Perpindahan tab
- **GIVEN** tab Home aktif
- **WHEN** pengguna berpindah ke tab Chart
- **THEN** kotak aktif pada tombol bento pindah ke kiri-bawah

### Requirement: Tombol bento membuka dan menutup grid perintah
Mengetuk tombol bento SHALL membuka grid perintah 2x2 tepat di atas bar dan mengubah tombol menjadi penanda tutup. Grid SHALL tertutup saat tombol diketuk lagi, saat area di luar grid diketuk, saat sebuah sel dipilih, dan saat pengguna menekan tombol kembali sistem. Ketuk di luar grid yang menutupnya SHALL NOT diteruskan ke konten di bawahnya.

#### Scenario: Membuka grid
- **GIVEN** grid tertutup
- **WHEN** pengguna mengetuk tombol bento
- **THEN** grid dengan empat sel terlihat di atas bar dan tombol menampilkan penanda tutup

#### Scenario: Menutup lewat tombol
- **GIVEN** grid terbuka
- **WHEN** pengguna mengetuk tombol bento
- **THEN** grid tertutup dan tombol kembali menampilkan kisi 2x2

#### Scenario: Menutup lewat area luar
- **GIVEN** grid terbuka
- **WHEN** pengguna mengetuk area di luar grid dan bar
- **THEN** grid tertutup dan konten di bawah titik ketuk tidak menerima ketukan itu

#### Scenario: Tombol kembali sistem
- **GIVEN** grid terbuka
- **WHEN** pengguna menekan tombol kembali sistem
- **THEN** grid tertutup dan layar tidak berpindah rute

### Requirement: Memilih sel grid berpindah tab
Mengetuk sel pada grid perintah SHALL berpindah ke tab yang bersangkutan dan menutup grid. Mengetuk sel tab yang sudah aktif SHALL menutup grid dan mengembalikan tab itu ke halaman awalnya, sama seperti mengetuk tab aktif sebelumnya. Sel tab aktif SHALL ditandai berbeda dari sel lain.

#### Scenario: Pindah ke tab lain
- **GIVEN** grid terbuka pada tab Home
- **WHEN** pengguna mengetuk sel Chart
- **THEN** tab Chart tampil dan grid tertutup

#### Scenario: Ketuk sel tab aktif
- **GIVEN** grid terbuka pada tab History yang sedang menampilkan halaman dalam
- **WHEN** pengguna mengetuk sel History
- **THEN** History kembali ke halaman awalnya dan grid tertutup

### Requirement: Sel grid menampilkan ringkasan angka
Setiap sel SHALL menampilkan nama tab dan satu ringkasan: Home menampilkan sisa per hari (jumlah ringkas berformat rupiah diikuti `/day`), History menampilkan jumlah transaksi periode (`<n> entries`), Chart menampilkan persentase pengeluaran terhadap basis periode (`<n>% used`, dibulatkan ke bilangan bulat), dan Settings menampilkan teks tetap `accounts · pin`. Angka SHALL mengikuti periode yang dipilih di Home dan SHALL diperbarui saat data berubah.

#### Scenario: Periode berjalan dengan data
- **GIVEN** periode berjalan dengan basis Rp 10.000.000, pengeluaran Rp 6.700.000, 14 transaksi, dan sisa per hari Rp 362.111
- **WHEN** grid dibuka
- **THEN** sel menampilkan `Rp 362,1 rb/day`, `14 entries`, dan `67% used`

#### Scenario: Transaksi baru
- **GIVEN** grid tertutup dan jumlah transaksi periode 14
- **WHEN** pengguna menambah satu transaksi lalu membuka grid
- **THEN** sel History menampilkan `15 entries`

#### Scenario: Pengeluaran melebihi basis
- **GIVEN** pengeluaran periode 112% dari basis
- **WHEN** grid dibuka
- **THEN** sel Chart menampilkan `112% used` tanpa dipotong ke 100%

### Requirement: Ringkasan tanpa angka bermakna menampilkan tanda strip
Bila ringkasan tidak bisa dihitung bermakna, sel terkait SHALL menampilkan `--` sebagai ganti angka: sisa per hari kosong (mode tanpa periode, periode belum mulai, semua periode, atau sisa minus), persentase pace saat basis nol atau mode tanpa periode, belum mulai, atau semua periode. Selama data masih dimuat atau gagal dimuat, sel SHALL menampilkan `--` dan SHALL NOT menyebabkan bar atau grid gagal tampil.

#### Scenario: Tanpa periode
- **GIVEN** belum ada periode gaji
- **WHEN** grid dibuka
- **THEN** sel Home dan Chart menampilkan `--`

#### Scenario: Basis nol
- **GIVEN** periode berjalan tanpa gaji dan tanpa pemasukan
- **WHEN** grid dibuka
- **THEN** sel Chart menampilkan `--`, bukan `0%` atau `Infinity%`

#### Scenario: Data gagal dimuat
- **GIVEN** pembacaan data ringkasan gagal
- **WHEN** grid dibuka
- **THEN** grid tetap tampil dan sel yang datanya gagal menampilkan `--`

### Requirement: Aksi kunci aplikasi
Footer grid SHALL menampilkan aksi `Lock app` bila PIN sudah diatur. Mengetuknya SHALL mengunci aplikasi sehingga layar PIN muncul, dan menutup grid. Bila PIN belum diatur, aksi SHALL NOT ditampilkan.

#### Scenario: PIN sudah diatur
- **GIVEN** PIN sudah diatur dan grid terbuka
- **WHEN** pengguna mengetuk `Lock app`
- **THEN** aplikasi terkunci dan layar PIN tampil

#### Scenario: PIN belum diatur
- **GIVEN** PIN belum diatur
- **WHEN** grid dibuka
- **THEN** footer tidak menampilkan `Lock app`

### Requirement: Bar dan grid dapat diakses
Setiap sel grid SHALL terbaca sebagai tombol dengan label berisi nama tab dan ringkasannya, serta SHALL mengabarkan status terpilih bila tab aktif. Tombol bento SHALL berlabel yang membedakan keadaan buka dan tutup. Bila pengguna menonaktifkan animasi, kursor prompt SHALL tidak berkedip.

#### Scenario: Pembaca layar pada sel
- **GIVEN** grid terbuka dan tab Home aktif
- **WHEN** layanan aksesibilitas membaca sel Home
- **THEN** sel terbaca sebagai tombol terpilih dengan nama dan ringkasan Home

#### Scenario: Animasi dinonaktifkan
- **GIVEN** pengaturan sistem menonaktifkan animasi
- **WHEN** bar dirender
- **THEN** kursor prompt tampil statis

### Requirement: Tampilan card grid perintah
Card grid perintah SHALL berbentuk panel bersudut siku (radius kartu) dengan bingkai berwarna emas, dan SHALL selebar bar perintah, sejajar tepi kiri dan kanan bar. Setiap sel SHALL bersudut siku dengan border tipis. Sel tab aktif SHALL ditandai dengan titik bulat beraksen emas sebelum nama tab, nama tetap berwarna teks utama, dan border sel berwarna emas tipis; sel lain SHALL tanpa titik. Footer grid SHALL menampilkan `Lock app (PIN)` bila aksi kunci tersedia.

#### Scenario: Bingkai panel
- **WHEN** grid perintah terbuka
- **THEN** panel bersudut siku dengan bingkai emas dan selebar bar perintah

#### Scenario: Penanda sel aktif
- **GIVEN** tab History aktif
- **WHEN** grid terbuka
- **THEN** hanya sel History yang menampilkan titik emas sebelum namanya dan memiliki border emas tipis

#### Scenario: Label aksi kunci
- **GIVEN** PIN sudah diatur
- **WHEN** grid terbuka
- **THEN** footer menampilkan `Lock app (PIN)`
