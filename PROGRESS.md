# SehatKita progress

Last checked: 2026-12-02

User update (2026-12-02): Laragon Apache/MySQL sudah aktif. API root merespons HTTP 200; smoke test register/login dan simpan-baca jurnal lulus, akun uji langsung dihapus. APK release animasi terbaru juga sudah dipasang via USB.

## Selesai

- [x] Folder proyek `app`, `backend`, `database` diperiksa dan dipertahankan.
- [x] Database `sehatkita` lokal diperiksa: tidak ada user/catatan; tidak ada database/tabel yang dihapus.
- [x] PHP REST API PDO, prepared statements, password hashing, token 30 hari, profil, artikel, dashboard, CRUD, logout, delete-account.
- [x] Migrasi yang aman menambah `profil_anggota`; catatan memakai `profile_id`; akses profil diverifikasi terhadap user pemilik.
- [x] Rentang pembanding disimpan di `rentang_normal` beserta `min_value`, `max_value`, dan satuan.
- [x] Data WHO BMI-for-age 0–19 tahun untuk dua jenis kelamin dimuat ke tabel LMS (4.050 baris); BMI dewasa dan kategori usia digunakan.
- [x] Artikel diberi kelompok usia dan difilter berdasarkan profil yang aktif.
- [x] Flutter: profil keluarga, pemilih profil di dashboard, mode terang/gelap, ukuran teks, lima menu berlabel, disclaimer, persetujuan privasi, delete-account.
- [x] Flutter: tombol 48dp ke atas; pengingat obat lokal dan tombol besar “Sudah diminum” yang menyimpan log konsumsi.
- [x] Area Belajar Sehat untuk anak: empat pelajaran kebiasaan sehat, maskot yang bergerak jelas dengan bintang/tetes air/hati animasi, kartu materi buka-tutup, kuis interaktif, progres dan bintang; pintasan tersedia di Dashboard.
- [x] Android manifest: izin internet/cleartext/notifikasi serta receiver penjadwalan notifikasi.
- [x] Smoke test curl/API: register/login, tolak akun anak di bawah 13, tambah profil anak, isolasi catatan, BMI-for-age, filter artikel, log obat, dan hapus akun berhasil. Akun smoke test dihapus; tidak ada test user tersisa.
- [x] `flutter pub get` berhasil; `flutter analyze` bersih (`No issues found`).
- [x] Pada 2026-12-02, `flutter clean`, `flutter pub get`, `flutter analyze`, build debug dan build release sukses. Revisi animasi release 55.7 MB terpasang ke Infinix X669C via USB; aplikasi aktif dan logcat tidak menunjukkan Flutter fatal/error.
- [x] `jalankan_usb.bat` tersedia untuk `adb devices`, `adb reverse tcp:8000 tcp:80`, dan `flutter run` lewat USB.
- [x] README menjalankan Laragon, cek IP, URL, USB debugging, flutter run, APK, dan jaringan/firewall.

## Pemeriksaan yang masih bisa dilakukan

- [x] Laragon Apache dan MySQL aktif; API root HTTP 200; register/login dan CRUD jurnal lewat curl lulus; akun tes dihapus melalui endpoint hapus akun.
- [ ] Login lewat UI memakai akun utama belum dicoba agar sesi/token akun pribadi di HP tidak tertimpa. Tunnel USB `8000 -> 80` terpasang; API laptop dan tes CRUD sudah terbukti.
- [x] Koneksi USB tidak memerlukan Wi-Fi; `adb reverse` perlu diulang setelah kabel dicabut/disambungkan ulang.
- [x] Akar masalah build lama sudah diperbaiki dan build debug/release terbukti sukses memakai JDK 17, Gradle 8.14.3, AGP 8.11.1 serta konfigurasi memori yang dibatasi.

## Perintah lanjut

```powershell
cd E:\Project\SehatKita\app
flutter pub get
flutter analyze
flutter build apk --release
```
