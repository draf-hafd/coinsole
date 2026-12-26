# Spec Delta

## ADDED Requirements

### Requirement: Umpan balik tekan tanpa percikan
Menekan elemen interaktif SHALL NOT memunculkan percikan, lingkaran, atau kotak sorotan di belakangnya, termasuk di dialog dan kalender. Elemen yang sebelumnya memakai efek itu SHALL meredupkan isinya selama ditekan dan mengembalikannya saat dilepas, juga pada ketukan cepat. Elemen nonaktif SHALL NOT bereaksi. Tombol yang sudah punya warna tekan sendiri SHALL tidak berubah, dan sel kalender hanya kehilangan percikannya. Ukuran area ketuk dan label aksesibilitas SHALL tidak berubah.

#### Scenario: Ikon mata
- **WHEN** pengguna menekan ikon mata di Home
- **THEN** ikonnya meredup tanpa kotak atau percikan putih, dan pulih setelah dilepas

#### Scenario: Panah History
- **WHEN** pengguna menekan `‹` atau `›` di baris navigasi History
- **THEN** panahnya meredup tanpa kotak atau percikan putih

#### Scenario: Elemen nonaktif
- **GIVEN** panah yang tidak dapat dipakai karena tidak ada periode berikutnya
- **WHEN** pengguna menekannya
- **THEN** tampilannya tidak berubah
