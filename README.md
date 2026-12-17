# SehatKita

Aplikasi Android untuk mencatat kesehatan satu keluarga. Frontend memakai Flutter/Dart, backend REST memakai PHP + PDO, dan data tersimpan di MySQL/MariaDB.

## Pemeriksaan terakhir

- Proyek berada di `E:\Project\SehatKita` dengan folder `app`, `backend`, dan `database`.
- Database lokal `sehatkita` telah dimigrasikan tanpa menghapus akun/catatan. Saat diperiksa tidak ada akun/catatan pengguna; tersedia 11 artikel, 20 baris referensi rentang, dan 4.050 baris LMS WHO.
- Pada 2 Desember 2026, `flutter analyze` bersih dan APK release berhasil dibangun serta dipasang ke Infinix X669C melalui USB. Android SDK, lisensi Android, dan JDK 17 tersedia.
- Laragon terpasang di `E:\Magang\laragon`. Jika API tidak merespons, buka Laragon lalu klik **Start All** untuk menyalakan Apache dan MySQL. Folder backend sudah tertaut di `E:\Magang\laragon\www\SehatKita\backend`.

## Database dan migrasi

Jalankan Laragon, klik **Start All**, dan pastikan MySQL aktif. Buka PowerShell di folder proyek:

```powershell
cd E:\Project\SehatKita
php database\import.php
```

Skrip menggunakan nilai pada `backend/config.php`, membuat tabel yang belum ada, memigrasikan catatan lama ke profil utama, mengisi referensi, dan mengimpor data LMS WHO. Skrip aman dijalankan ulang; skrip tidak menjalankan `DROP DATABASE` atau menghapus profil/catatan.

Jika perlu import manual di server kosong, jalankan schema lalu seed dengan klien MySQL, kemudian jalankan skrip PHP untuk memuat LMS:

```powershell
mysql -u root < database\schema.sql
mysql -u root < database\seed.sql
php database\import.php
```

Jika `mysql` tidak ada di PATH, gunakan `C:\laragon\bin\mysql\mysql-<versi>\bin\mysql.exe`. Kredensial database disimpan lokal di `backend/config.php`; file ini tidak diunggah ke GitHub. Saat menyiapkan salinan baru, salin `backend/config.example.php` menjadi `backend/config.php`, lalu sesuaikan host, nama database, user, atau kata sandi Laragon.

### Data pertumbuhan dan rentang pembanding

Data LMS BMI-for-age diambil dari tabel resmi WHO Child Growth Standards (0–5 tahun) dan WHO Growth Reference (5–19 tahun), untuk laki-laki dan perempuan. Ambang z-score mengikuti klasifikasi WHO. Untuk anak, indeks ini hanya ringkasan edukasi; pemantauan pertumbuhan berkala oleh tenaga kesehatan tetap penting. Tekanan darah anak/remaja tidak diberi klasifikasi otomatis karena penilaian klinis membutuhkan usia, jenis kelamin, dan tinggi badan. Referensi rentang tersimpan di tabel `rentang_normal`; hasil ukur tunggal bukan diagnosis.

Referensi: [WHO BMI-for-age 0–5 tahun](https://www.who.int/toolkits/child-growth-standards/standards/body-mass-index-for-age-bmi-for-age), [WHO BMI-for-age 5–19 tahun](https://www.who.int/tools/growth-reference-data-for-5to19-years/indicators/bmi-for-age/), [AHA tekanan darah anak](https://www.heart.org/en/health-topics/high-blood-pressure/know-your-risk-factors-for-high-blood-pressure/high-blood-pressure-in-children), [AHA kondisi tekanan darah darurat](https://www.heart.org/en/health-topics/high-blood-pressure/understanding-blood-pressure-readings/when-to-call-911-for-high-blood-pressure), [NIDDK pemeriksaan gula darah](https://www.niddk.nih.gov/health-information/diabetes/overview/tests-diagnosis).

## Menjalankan backend dengan Laragon

Folder backend sudah tersedia untuk Laragon melalui junction berikut:

```text
E:\Magang\laragon\www\SehatKita -> E:\Project\SehatKita
```

Buka Laragon dan klik **Start All**. API dasar tersedia di `http://127.0.0.1/SehatKita/backend/`. Uji dari PowerShell laptop:

```powershell
curl.exe http://127.0.0.1/SehatKita/backend/
```

Jangan memakai data pribadi saat mencoba registrasi. Jika ingin mencoba akun, gunakan email uji khusus.

Semua endpoint setelah login memerlukan `Authorization: Bearer <token>`. Token acak disimpan dalam bentuk hash dan berlaku 30 hari. `X-Profil-Id` memilih anggota keluarga; backend memastikan profil tersebut dimiliki akun login. Hapus akun memakai `DELETE /akun` dengan kata sandi di body JSON; semua profil, catatan, token, dan log minum obat akan terhapus melalui foreign key cascade.

API utama: `register`, `login`, `profil`, `anggota`, `dashboard`, `artikel`, `rentang`, CRUD `berat`, `tekanan-darah`, `gula-darah`, `pengingat-obat`, `jurnal`, dan `POST pengingat-obat/{id}/sudah-diminum`.

## Menjalankan aplikasi di Android lewat kabel USB

1. Pasang Flutter stable, Android Studio, JDK 17, Android SDK Platform/Build Tools, dan Android SDK Command-line Tools. Jalankan `flutter doctor -v` dan `flutter doctor --android-licenses` sampai Android toolchain siap.
2. Jalankan Laragon **Start All**. Pastikan endpoint laptop merespons:

   ```powershell
   curl.exe http://127.0.0.1/SehatKita/backend/
   ```

3. Sambungkan HP memakai kabel data, aktifkan **Developer options > USB debugging**, pilih mode USB **Transfer File**, lalu izinkan dialog “USB debugging”. Verifikasi di PowerShell:

   ```powershell
   & "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" devices
   ```

4. Di root proyek jalankan skrip ini untuk menyambungkan tunnel USB dan memulai aplikasi debug:

   ```powershell
   E:\Project\SehatKita\jalankan_usb.bat
   ```

   Skrip menjalankan `adb reverse tcp:8000 tcp:80`, lalu `flutter run` melalui Dart SDK. Base URL USB ada di `app/lib/config.dart`: `http://127.0.0.1:8000/SehatKita/backend`. Jika Apache memakai port laptop lain, sesuaikan sisi kanan perintah `adb reverse`, misalnya `tcp:8000 tcp:8080`.

5. Jika perintah `flutter` tersedia di PATH, ambil dependensi dan buat APK release:

   ```powershell
   cd E:\Project\SehatKita\app
   flutter pub get
   flutter analyze
   flutter build apk --release
   ```

   Jika `flutter` tidak dikenali di PowerShell, gunakan Flutter SDK yang sudah terpasang:

   ```powershell
   $flutterRoot = 'E:\Make a Game\flutter_windows_3.47.7-stable\flutter'
   $env:JAVA_HOME = 'C:\Program Files\Eclipse Adoptium\jdk-17.0.21.10002-hotspot'
   $env:ComSpec = "$env:WINDIR\SysWOW64\cmd.exe"
   $env:Path = "$env:WINDIR\SysWOW64;$env:JAVA_HOME\bin;$env:LOCALAPPDATA\Android\Sdk\platform-tools;$env:Path"
   $dart = "$flutterRoot\bin\cache\dart-sdk\bin\dart.exe"
   $flutterTools = "$flutterRoot\bin\cache\flutter_tools.snapshot"
   & $dart $flutterTools pub get
   & $dart $flutterTools analyze
   & $dart $flutterTools build apk --release
   ```

   APK ada di `app\build\app\outputs\flutter-apk\app-release.apk`. Untuk memasangnya lewat USB tanpa menghapus data aplikasi:

   ```powershell
   & "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" install -r .\build\app\outputs\flutter-apk\app-release.apk
   ```

`adb reverse` perlu dijalankan lagi setiap HP dicabut atau disambungkan ulang. Koneksi laptop-ke-HP dan akses backend melalui tunnel ini tidak memerlukan Wi-Fi. Pastikan Apache/MySQL tetap menyala; firewall Windows mungkin perlu mengizinkan Apache pada port yang digunakan. HTTP hanya untuk jaringan lokal/pengembangan; gunakan HTTPS untuk produksi, batasi CORS, dan lindungi server serta backup data kesehatan.

Jika beralih ke koneksi Wi-Fi, jalankan `ipconfig` untuk melihat alamat IPv4 laptop, lalu ubah base URL di `app/lib/config.dart` ke `http://<IPv4-laptop>/SehatKita/backend`. HP dan laptop harus berada pada Wi-Fi yang sama.

## Privasi dan penggunaan

Registrasi meminta persetujuan privasi. Anak di bawah 13 tahun tidak membuat akun; orang tua/wali menambahkan dan mengelola profilnya melalui akun keluarga. Aplikasi menampilkan disclaimer: informasi hanya untuk edukasi dan bukan pengganti diagnosis dokter. Jika hasil sangat berbahaya atau muncul gejala berat, segera hubungi tenaga medis atau layanan darurat setempat. Ambang darurat adalah peringatan untuk mencari bantuan, bukan diagnosis otomatis.

## Struktur folder

- `backend/`: REST API PHP, PDO prepared statements, autentikasi token.
- `database/`: schema, seed, migrasi aman, serta data LMS BMI-for-age WHO.
- `app/lib/`: models, services, Provider, dan screens Flutter.
