# Spec Delta

## ADDED Requirements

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
