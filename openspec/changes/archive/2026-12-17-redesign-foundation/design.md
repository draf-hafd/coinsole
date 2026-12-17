# Design

## Context

Lihat proposal.md untuk alasan dan cakupan. Keadaan kode yang membentuk pendekatan (hasil pembacaan kode):

- `AppColors` sudah bernama semantik dan dipakai luas: `border` 49x, `textMuted` 55x, `primary` 61x, `surface` 18x, `surfaceVariant` 12x, `expense` 33x, `income` 12x. Mengganti **nilai** (bukan nama) menggeser seluruh app sekaligus. Konstanta warna per kategori (`groceries`, `coffee`, dan seterusnya) dan `adminFee` dipakai 0 kali; `other` dipakai `fromHex`; `divider` hanya dipakai tema.
- `app_theme.dart` memakai `ColorScheme.fromSeed(brightness: light)` dengan scaffold gelap; `cardTheme` berradius 16 dengan garis `divider` krem; `elevatedButtonTheme` memakai teks putih tetapi `ElevatedButton` tidak dipakai di mana pun.
- Font: hanya `app_theme.dart` memakai `google_fonts` (`ibmPlexMonoTextTheme` dan `ibmPlexMono`). Tidak ada aset font. Di mesin ini hanya `IBMPlexMono-Regular.ttf` yang terpasang lokal, jadi bobot lain harus diambil dari sumber resmi.
- `AppButton` menggambar bayangan keras (kedalaman 3 sampai 5 piksel) dan menggeser tombol ke bawah saat ditekan. Varian `secondary` berwarna oranye (`AppColors.secondary`), sedangkan di papan desain tombol sekunder berupa permukaan gelap dengan garis. `secondary` dipakai 11x, kebanyakan sebagai tombol CANCEL atau aksi backup.
- `AppCard(elevated: true)` (bayangan keras 5 piksel) dipakai di 5 tempat. `Switch` dipakai di 2 tempat, dan hanya `account_form_sheet_test.dart` yang menyentuhnya.
- Skala tipografi handoff hanya ada sebagai prosa di `HANDOFF.md`; file `coinsole_tokens.dart` hanya berisi `Color_` dan `Geometry`. Gaya teks yang ada dipakai banyak layar (`bodyNormal` 59x, `overlineSm` 16x, `overlineLg` 9x, dan seterusnya).
- Tidak ada golden test. `test/` berisi 532 test; test tombol tidak menyentuh bayangan.
- Handoff menyebut komponen `PixelToggle`, `PixelConfirmDialog`, dan `BayerDitherBar`. Pemetaan nama pada change ini: `AppToggle`, `AppConfirmDialog` (class privat di `app_confirm_dialog.dart`, API publiknya `showAppConfirm`), dan `AppDitherBar`.

## Goals / Non-Goals

**Goals:**
- Seluruh app tampil dalam palet Deep Obsidian dengan tema dark yang konsisten, tanpa menyentuh layar satu per satu.
- App tetap tampil dengan font yang benar tanpa internet.
- Komponen dasar (kartu, tombol, toggle, dialog, bar dither) siap dipakai tahap 2 sampai 5.
- `flutter analyze` bersih dan seluruh test lulus.

**Non-Goals:**
- Tidak mengubah ukuran, bobot, atau nama gaya teks yang sudah dipakai layar.
- Tidak memasang bar dither ke layar apa pun, dan tidak membuat penanda pace.
- Tidak membuat `BentoCommandBar`, tidak menyentuh `PixelBottomNav`.
- Tidak memetakan ulang varian tombol per layar (misalnya CANCEL ke `ghost`); itu dikerjakan pada tahap layarnya.

## Decisions

**1. Ganti nilai token, pertahankan nama.** Pemetaan: `background` `#1A1A1A` ke `#0E0E0F`, `surface` `#242424` ke `#171719`, `surfaceVariant` `#2E2E2E` ke `#222225`, `border` `#3A3A3A` ke `#2C2C30`, `textMuted` `#6E6460` ke `#968C82`, `income` `#5B7E3C` ke `#2EA043`, `expense` `#EA5252` ke `#F06464`, `textDark` ke `#0E0E0F` (tinta di atas emas, sesuai papan "Ink on Gold"). `primary` (`#FFD65A`), `textPrimary`, dan `textSecondary` tetap. Token baru: `keyboardTray` `#09090A`, `dotTrack` `#34343A`, `receiptDash` `#5C5652`, `goldBorder` `#4A4024`, `incomeLow` `#164A2C`, `expenseMid` `#C94145`, `dangerBg` `#2A1315`, `dangerBorder` `#C84E50`. Alternatif yang ditolak: mengganti nama token mengikuti handoff (`canvas`, `card`, dan seterusnya), karena menyentuh ratusan pemakaian tanpa manfaat. `AppColors.secondary` (oranye) tetap sebagai konstanta karena `forgot_pin_screen` masih memakainya; tema dan tombol tidak lagi memakainya. `divider` dihapus bersama konstanta kategori.

**2. Tipografi bersifat tambahan.** Gaya teks baru ditambahkan ke `AppTextStyles` dengan nama sesuai peran: `hero` (24 Medium), `net` (23 Medium), `brand` (18 Medium), `screenTitle` (16 Regular), `dialogTitle` (14 SemiBold), `bodyPrimary` (12 Regular), `bodyStrong` (12 Medium), `bodySecondary` (11 Regular), `meta` (10 Regular), `micro` (9 Regular), semuanya dengan angka tabular. Gaya yang sudah ada tidak diubah. Alasan: `HANDOFF.md` memberi ukuran per layar, bukan pengganti global; menyesuaikan ukuran semua gaya sekarang akan menggeser tata letak setiap layar menjadi setengah-redesign tanpa panduan per layar. Tiap tahap layar memindahkan layarnya ke gaya baru, dan gaya lama yang tidak terpakai dihapus di tahap terakhir. Token spasi dan ukuran ditambah seperlunya (`s20`, radius pixel 1, card 2, control 4, modal 8).

**3. Font lewat `pubspec.yaml`, bukan `google_fonts`.** IBM Plex Mono (Regular 400, Medium 500, SemiBold 600, Bold 700) ditaruh di `assets/fonts/` dengan berkas lisensi OFL, dideklarasikan di bagian `fonts:` sebagai keluarga `IBMPlexMono`, dan `ThemeData(fontFamily: 'IBMPlexMono')` dipakai. Dependensi `google_fonts` dihapus. Bold ikut dibundel karena gaya yang ada masih memakai `w700` sampai layarnya dimigrasikan. Alternatif: tetap memakai `google_fonts` dengan aset di `assets/google_fonts/` dan `allowRuntimeFetching = false`; ditolak karena bergantung pada konvensi nama file dan pemuatan manifes yang halus, serta menyisakan dependensi yang tidak perlu. Sumber berkas: rilis resmi IBM Plex di GitHub (lisensi OFL), karena hanya bobot Regular yang ada lokal.

**4. Tema dark yang benar.** `AppTheme.light` diganti nama menjadi `AppTheme.dark` (satu pemanggil, `main.dart`). `ColorScheme` dibangun dari token (primary emas, onPrimary `textDark`, surface kartu, onSurface teks primer, error `expense`). `cardTheme` memakai radius 2 dan garis `border`; `dividerTheme` memakai `border`; tema dialog radius 8; tema input, date picker, dan app bar disesuaikan token. `elevatedButtonTheme` dihapus karena tidak dipakai.

**5. Kartu dan tombol datar.** `AppCard`: tanpa bayangan, garis 1px, radius 2; parameter `elevated` dihapus bersama 5 pemakainya (parameter yang tidak berefek lebih buruk daripada penyesuaian 5 baris). `AppButton` dan `AppIconButton`: tanpa bayangan dan tanpa pergeseran, garis 1px, radius 2, tinggi dan target sentuh tetap (34, 44, 52) agar tata letak tidak bergeser. Umpan balik tekan lewat perubahan warna latar (campuran hitam atau putih tipis), tetap dengan haptic.

Pemetaan varian (ketujuhnya dipertahankan):

| Varian | Latar | Garis | Teks |
|---|---|---|---|
| `primary` | `primary` | `primary` | `textDark` |
| `secondary` | `surface` | `border` | `textPrimary` |
| `surface` | `surfaceVariant` | `border` | `textPrimary` |
| `ghost` | transparan | `border` | `textPrimary` |
| `danger` | `dangerBg` | `dangerBorder` | `expense` |
| `expense` | `dangerBg` | `expense` | `expense` |
| `income` | `incomeLow` | `income` | `textPrimary` |
| nonaktif | `surfaceVariant` | `border` | `textMuted` |

Pemetaan `expense`, `income`, dan `secondary` adalah penilaian desain karena papan hanya menggambar empat gaya; divalidasi lewat tes manual. Perubahan `secondary` dari oranye menjadi permukaan gelap sengaja dan terlihat di 11 tempat.

**6. Toggle.** `AppToggle(value, onChanged)`: trek 36x20 radius 2, ibu jari persegi 12x12 radius 1; nyala memakai trek `#332B14`, garis `primary`, ibu jari `primary` di kanan; mati memakai trek `surface`, garis `border`, ibu jari `receiptDash` di kiri. Area sentuh dilebarkan ke 44x44 (`AppSizing.touchMd`) dan `Semantics(toggled: value)`. Kedua `Switch` diganti, dan `account_form_sheet_test.dart` diperbarui memakai toggle baru dengan maksud assertion yang sama. Alternatif: membungkus `Switch` dengan tema; ditolak karena bentuk persegi dan ibu jari 12x12 tidak bisa dicapai lewat tema `Switch`.

**7. Dialog konfirmasi.** Kartu `surface` dengan radius 8, garis `border` 1px, padding 20, dan scrim hitam 72%. `showAppConfirm` mendapat parameter opsional `Widget? preview` yang dibungkus kotak bergaya (latar `background`, garis `surfaceVariant` 1px) dan ditaruh antara pesan dan tombol; pemanggil hanya memberi isi. Tanpa `preview` isi dialog tidak berubah. Dialog tidak lagi memakai `AppCard` karena radiusnya berbeda.

**8. Bar dither: fungsi geometri murni plus painter tipis.** Fungsi `ditherCells(width, fillFraction)` mengembalikan daftar sel (posisi, ukuran, kategori: padat, transisi dengan opasitas, atau titik jalur). `CustomPainter` hanya menggambar daftar itu, sehingga geometri dites tanpa kanvas. Lebar padat dibulatkan ke kelipatan 4 dan dijepit ke `[0, width]`; sel yang melewati lebar dipotong. Tinggi bar 8. Alternatif: menguji lewat golden; ditolak karena proyek tidak punya infrastruktur golden dan tes geometri lebih tepat.

**9. Analyzer.** `analysis_options.yaml` mendapat `analyzer: exclude: [docs/**]` supaya file desain di `docs/` tidak ikut diperiksa.

**10. Beberapa commit hijau, bukan satu.** Karena change ini lebih besar daripada rename, dipecah menjadi empat commit yang masing-masing lolos analyze dan test: (1) analyzer, font, token, dan tema; (2) kartu dan tombol datar; (3) toggle; (4) dialog, bar dither, dan dokumentasi.

## Risks / Trade-offs

- [Seluruh tampilan berubah sekaligus sehingga ada layar yang terlihat janggal] → tes manual per layar sebelum archive; token ditukar nilainya, bukan dibangun ulang, sehingga mundur cukup dengan revert commit. Pemetaan varian tombol ditandai sebagai penilaian desain.
- [Warna yang ditulis langsung di luar tema (21 `Color(0x…)` dan 10 `Colors.white/black` di luar `core/theme/`) tidak ikut berganti] → task audit melaporkan temuan ke mandor; yang berupa warna data (warna merek rekening) dibiarkan, sisanya diputuskan bersama.
- [Teks di atas emas tidak terbaca karena `textDark` berubah] → nilainya `#0E0E0F` (kontras tinggi di atas emas); dicek lewat tes kontras dan tes manual.
- [Font tidak termuat sehingga jatuh ke font sistem diam-diam] → tes yang memastikan berkas font ada, dideklarasikan di `pubspec.yaml`, dan `google_fonts` tidak lagi ada di `pubspec.yaml`; tes manual dengan mode pesawat pada instalasi bersih.
- [Berkas font Medium dan SemiBold perlu diunduh saat apply] → task font memverifikasi keempat berkas ada dan lisensi OFL ikut tersimpan.
- [Test lama yang mencari `Switch` atau bergantung pada tampilan tombol gagal] → hanya `account_form_sheet_test.dart` yang menyentuh `Switch`; test tombol tidak menyentuh bayangan. Penyesuaian dibatasi pada nama widget, bukan maksud assertion.
- [Mengubah nilai `textMuted` dan warna lain memengaruhi chart (`fl_chart`) yang memakai `income` dan `expense`] → perubahan itu disengaja (warna baru dari handoff); dicek di tes manual layar Chart.

## Migration Plan

Empat commit berurutan di branch `redesign`, tanpa migrasi data atau konfigurasi. Rollback: revert commit terkait (urutan terbalik). Tidak ada efek pada data pengguna, skema database, atau format backup.

## Open Questions

- Pemetaan warna varian `income` dan `expense` (lihat tabel keputusan 5) dikonfirmasi saat tes manual; tidak mengubah rencana atau pecahan task.
