# Spec Delta

## MODIFIED Requirements

### Requirement: Budget disalin ke periode baru
Saat periode gaji baru dibuat, semua budget kategori aktif dari periode dengan tanggal mulai terdekat sebelum tanggal mulai periode baru SHALL disalin ke periode baru, beserta pace-nya. Budget kategori arsip SHALL NOT disalin. Mengedit periode yang sudah ada SHALL NOT menyalin budget.

#### Scenario: Membuat periode berikutnya
- **GIVEN** periode November punya budget Meal Rp 900.000 dan Coffee Rp 300.000
- **WHEN** pengguna membuat periode Desember yang mulai setelah November
- **THEN** periode Desember punya budget Meal Rp 900.000 dan Coffee Rp 300.000

#### Scenario: Pace ikut tersalin
- **GIVEN** periode November punya budget Meal dengan pace Daily dan Groceries dengan pace Weekly
- **WHEN** pengguna membuat periode Desember yang mulai setelah November
- **THEN** budget Meal Desember berpace Daily dan Groceries berpace Weekly

#### Scenario: Budget periode baru bisa diubah sendiri
- **GIVEN** budget Desember disalin dari November
- **WHEN** pengguna mengubah budget Meal Desember jadi Rp 1.000.000
- **THEN** budget Meal November tetap Rp 900.000

#### Scenario: Periode pertama
- **GIVEN** belum ada periode yang mulai sebelum periode baru
- **WHEN** pengguna membuat periode itu
- **THEN** periode itu tidak punya budget

#### Scenario: Kategori arsip tidak disalin
- **GIVEN** periode November punya budget Coffee, lalu Coffee diarsipkan
- **WHEN** pengguna membuat periode Desember
- **THEN** periode Desember tidak punya budget Coffee

### Requirement: Mengatur budget dari Home
Tautan Edit atau tombol SET BUDGET di kartu BUDGET SHALL membuka sheet budget untuk periode yang sedang dipilih di pemilih periode, berisi semua kategori expense aktif, ditambah kategori arsip yang sudah ber-budget di periode itu, dengan kolom nominal. Kategori yang sudah ber-budget SHALL tampil lebih dulu.

#### Scenario: Mengatur budget periode depan
- **GIVEN** periode Desember sudah dibuat tapi belum mulai
- **WHEN** pengguna memilih Desember di pemilih periode lalu menekan Edit
- **THEN** sheet budget menampilkan budget Desember dan menyimpan perubahan ke Desember

#### Scenario: Kategori arsip tanpa budget
- **GIVEN** Coffee diarsipkan dan tidak punya budget di periode terpilih
- **WHEN** sheet budget dibuka
- **THEN** Coffee tidak tampil

#### Scenario: Kategori arsip ber-budget
- **GIVEN** Coffee ber-budget di periode terpilih lalu diarsipkan
- **WHEN** sheet budget dibuka lalu disimpan tanpa mengubah Coffee
- **THEN** budget Coffee periode itu tetap ada

## ADDED Requirements

### Requirement: Mengarsipkan kategori mempertahankan budget
Mengarsipkan kategori SHALL NOT menghapus budget kategori itu di periode mana pun, dan kartu BUDGET periode yang memilikinya SHALL tetap menampilkannya.

#### Scenario: Diarsipkan di tengah periode
- **GIVEN** Coffee punya budget di periode berjalan
- **WHEN** pengguna mengarsipkan Coffee
- **THEN** kartu BUDGET tetap menampilkan Coffee dengan budget dan pemakaiannya
