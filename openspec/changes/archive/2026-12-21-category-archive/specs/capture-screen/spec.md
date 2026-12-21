# Spec Delta

## ADDED Requirements

### Requirement: Kategori arsip tidak dipakai entri baru
Layar `new entries` SHALL NOT mengenali, mewarnai, menyarankan, atau mendaftar kategori yang diarsipkan.

#### Scenario: Mengetik nama kategori arsip
- **GIVEN** Coffee diarsipkan
- **WHEN** pengguna mengetik `kopi 18k gopay Coffee`
- **THEN** `Coffee` tidak diwarnai, menjadi bagian deskripsi, dan baris berstatus `pick cat`
