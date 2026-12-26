# auto-lock Specification

## Purpose
Mengunci aplikasi secara otomatis saat kembali dari background setelah batas waktu pilihan pengguna, selama PIN diatur, dan tidak mengunci selama alur login Google untuk backup.

## Requirements

### Requirement: Pilihan batas waktu auto-lock
Pengguna SHALL dapat memilih salah satu dari `Immediately`, `After 1 min`, `After 5 min`, atau `Off` sebagai batas waktu auto-lock. Nilai awal SHALL `After 1 min`. Pilihan SHALL tersimpan di perangkat dan tetap berlaku setelah aplikasi dimulai ulang.

#### Scenario: Nilai awal
- **GIVEN** pengguna belum pernah mengubah pilihan
- **WHEN** pilihan auto-lock dibaca
- **THEN** nilainya `After 1 min`

#### Scenario: Pilihan bertahan
- **GIVEN** pengguna memilih `After 5 min`
- **WHEN** aplikasi dimulai ulang
- **THEN** pilihan auto-lock tetap `After 5 min`

### Requirement: Mengunci saat kembali dari background
Dengan PIN yang sudah diatur dan aplikasi sedang terbuka (tidak terkunci), aplikasi SHALL terkunci sehingga layar PIN tampil bila waktu di background mencapai atau melebihi batas pilihan. Pada `Immediately`, aplikasi SHALL terkunci begitu masuk background. Pada `Off`, aplikasi SHALL NOT terkunci otomatis. Kunci saat dibuka dingin dan tombol `Lock App` SHALL tetap seperti sebelumnya.

#### Scenario: Kembali sebelum batas
- **GIVEN** pilihan `After 1 min` dan aplikasi terbuka
- **WHEN** aplikasi di background 30 detik lalu dibuka lagi
- **THEN** aplikasi tidak terkunci

#### Scenario: Kembali setelah batas
- **GIVEN** pilihan `After 1 min` dan aplikasi terbuka
- **WHEN** aplikasi di background 2 menit lalu dibuka lagi
- **THEN** layar PIN tampil

#### Scenario: Immediately
- **GIVEN** pilihan `Immediately` dan aplikasi terbuka
- **WHEN** aplikasi masuk background lalu dibuka lagi
- **THEN** layar PIN sudah tampil tanpa isi aplikasi terlihat lebih dulu

#### Scenario: Off
- **GIVEN** pilihan `Off`
- **WHEN** aplikasi di background lama lalu dibuka lagi
- **THEN** aplikasi tidak terkunci

#### Scenario: Tanpa PIN
- **GIVEN** PIN belum diatur
- **WHEN** aplikasi di background lama lalu dibuka lagi
- **THEN** aplikasi tidak terkunci

#### Scenario: Sudah terkunci
- **GIVEN** aplikasi sedang terkunci
- **WHEN** aplikasi masuk background lalu dibuka lagi
- **THEN** layar PIN tetap tampil dan tidak terjadi kesalahan

### Requirement: Tidak terkunci selama login Google
Selama alur login Google untuk menghubungkan backup berlangsung, perpindahan aplikasi ke background akibat jendela login SHALL NOT mengunci aplikasi, dan setelah alur selesai kunci otomatis SHALL kembali berlaku untuk perpindahan berikutnya.

#### Scenario: Menghubungkan Google Sheets dengan Immediately
- **GIVEN** pilihan `Immediately` dan PIN diatur
- **WHEN** pengguna menghubungkan Google Sheets dan jendela login membuat aplikasi sempat masuk background
- **THEN** setelah login selesai pengguna kembali ke Settings tanpa diminta PIN

#### Scenario: Berlaku lagi setelah login
- **GIVEN** alur login Google sudah selesai
- **WHEN** aplikasi masuk background lalu dibuka lagi pada pilihan `Immediately`
- **THEN** layar PIN tampil

### Requirement: Tidak terkunci selama memilih gambar
Selama pemilih gambar untuk scan terbuka, perpindahan aplikasi ke background akibat pemilih itu SHALL NOT mengunci aplikasi. Setelah pemilih ditutup, baik dengan pilihan maupun dibatalkan, kunci otomatis SHALL kembali berlaku untuk perpindahan berikutnya.

#### Scenario: Memilih gambar dengan Immediately
- **GIVEN** pilihan `Immediately` dan PIN diatur
- **WHEN** pengguna membuka pemilih gambar lalu memilih satu gambar
- **THEN** pengguna kembali ke `new entries` tanpa diminta PIN dan isi sesinya utuh

#### Scenario: Berlaku lagi setelah memilih
- **GIVEN** pemilih gambar sudah ditutup
- **WHEN** aplikasi masuk background lalu dibuka lagi pada pilihan `Immediately`
- **THEN** layar PIN tampil
