## Context

`didChangeAppLifecycleState` di `lib/main.dart` hanya mem-flush backup saat `paused` dan memuat ulang hari saat `resumed`. `AuthController.lock()` hanya bekerja dari `AuthSignedIn`, dan router mengalihkan `AuthLocked` ke `/unlock`. `pinControllerProvider` bernilai `bool?` (`null` selagi dibaca). Preferensi lokal sudah punya jalur lewat `CacheStore` (`shared_preferences`). Baris `Auto-lock` di `settings_screen.dart` saat ini redup dan tidak bisa diketuk. Fitur `settings` presentation-only, jadi pengaturan ini dimiliki fitur `auth`.

## Goals / Non-Goals

**Goals:**
- Aplikasi terkunci saat kembali dari background menurut pilihan pengguna, tanpa kilasan isi pada `Immediately`.
- Aturan keputusan berupa fungsi murni yang mudah dites tanpa menunggu waktu nyata.
- Alur login Google untuk backup tidak memicu kunci.

**Non-Goals:**
- Menyembunyikan isi di tampilan pengalih aplikasi (app switcher), biometrik, atau batas percobaan PIN.
- Mengunci berdasarkan ketidakaktifan saat aplikasi di latar depan.
- Memigrasi atau mengubah PIN dan data yang ada.

## Decisions

1. **Aturan murni di domain auth.** `shouldLock({required AutoLockOption option, required DateTime? pausedAt, required DateTime now})` mengembalikan `true` bila `option` bukan `off` dan (`immediately`, atau selisih `now - pausedAt` ≥ batas). Enum `AutoLockOption { immediately, oneMinute, fiveMinutes, off }` membawa durasi dan label. Alternatif menaruh logika di `main.dart` ditolak karena sulit dites.
2. **Pemicu: hanya `paused` dan `resumed`.** `inactive` muncul untuk dialog sistem, panel notifikasi, dan jendela login Google, sehingga memakainya mengunci secara keliru. Di `paused`: bila opsi `immediately` dan PIN ada, panggil `lock()` saat itu juga (agar layar PIN sudah tampil ketika dibuka kembali); selain itu catat `pausedAt`. Di `resumed`: bila `shouldLock(...)` benar, panggil `lock()`, lalu hapus `pausedAt`.
3. **Waktu pause hanya di memori.** Bila OS mematikan proses di background, buka dingin sudah mengunci lewat bootstrap. Jam dibaca lewat `nowProvider` (default `DateTime.now`) yang dapat ditimpa di test. Jam dinding dipilih karena penghitung monoton iOS tidak berjalan selama tidur perangkat; risiko pengguna mengubah jam sistem diterima.
4. **Penyimpanan.** Satu kunci di `CacheStore`/`shared_preferences` berisi nama opsi; nilai tak dikenal atau hilang dibaca sebagai `oneMinute`. Pengontrol `AutoLockController` (Notifier `AutoLockOption`) membaca dan menulis lewat layanan tipis; `clearAll()` yang sudah ada otomatis mengembalikan ke nilai awal.
5. **Hanya bila PIN ada dan sedang terbuka.** Pengontrol memeriksa `pinControllerProvider == true` dan `lock()` yang sekarang sudah menolak selain `AuthSignedIn`, jadi keadaan terkunci atau belum diatur tidak berubah.
6. **Penanda lewati-kunci untuk login Google.** `AutoLockController.suspendWhile(Future<T> Function())` menaikkan penghitung selama alur berjalan; selama penghitung > 0, `paused` tidak mencatat waktu dan tidak mengunci, dan `resumed` tidak mengunci. Pemanggil `connect()` di `backup_controller` membungkus login dengannya. Penghitung (bukan boolean) agar alur bertumpuk aman, dan dilepas di `finally`.
7. **UI.** Baris menampilkan nilai emas + chevron dan membuka sheet `docked` berjudul `Auto-lock` (komponen yang sudah ada) berisi empat baris pilihan tanpa tombol utama, pilihan berlaku ditandai titik emas. Memilih langsung menyimpan dan menutup sheet. Baris disembunyikan bila `pinControllerProvider != true`.

## Risks / Trade-offs

- **Jendela login atau picker lain** (mis. dialog izin) bisa memicu `paused` di luar alur backup. Mitigasi: hanya `paused` yang dipakai, dan satu-satunya alur eksternal yang kita buka (Google sign-in) dibungkus `suspendWhile`; bila ada alur lain ditemukan saat uji manual, dibungkus dengan cara yang sama.
- **Kilasan isi** pada `1 min` dan `5 min` saat kembali tepat setelah batas, karena kunci baru dihitung di `resumed`. Diterima; `Immediately` tidak terdampak.
- **Nilai awal `1 min` mengubah perilaku pengguna lama** yang sebelumnya tidak pernah terkunci di background. Disengaja (keamanan), dan dapat diubah ke `Off`.
- **Jam sistem diubah** dapat menghindari kunci. Diterima untuk aplikasi lokal tanpa model ancaman itu.

## Open Questions

Tidak ada.
