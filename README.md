# Pantaura Flutter

**Pantaura** adalah aplikasi mobile tanggap darurat dan pemulihan bencana berbasis warga yang dibangun dengan **Flutter**. Aplikasi ini membantu warga memantau insiden bencana di sekitar, melaporkan kejadian baru secara real-time, memverifikasi/mengajukan pemulihan insiden, memantau area rawan (*Watch Area*), serta menerima notifikasi peringatan dini.

> **Catatan Pengembangan**: Proyek ini dikembangkan dengan **asistensi AI (AI-Assisted Development)** untuk perancangan arsitektur, implementasi fitur, refaktor UI/UX, integrasi API, serta pengecekan kualitas kode.

---

## Alur Utama Aplikasi

1. **Splash, Login & Registrasi (`splash/`, `auth/`)**
   - Aplikasi memulai dari *Splash Screen* untuk memeriksa sesi/token autentikasi yang tersimpan aman di perangkat.
   - Pengguna dapat masuk melalui halaman **Login** atau membuat akun baru di halaman **Register** dengan validasi email dan kata sandi sebelum masuk ke Beranda.

2. **Home / Beranda Warga (`home/`)**
   - Menampilkan ringkasan status bencana dalam grid 2x2 yang sekaligus berfungsi sebagai tombol filter status (*Semua*, *Terverifikasi*, *Dalam Proses*, *Selesai*), filter kategori bencana (*Banjir*, *Gempa Bumi*, *Tanah Longsor*, *Kebakaran*), serta daftar insiden dengan *pagination* bernomor.
   - Menyediakan akses cepat panggilan darurat **112**, informasi zona aman terdekat, pengelolaan **Area Pantauan (*Watch Area*)**, serta sheet daftar **Notifikasi Alert**.
   - Terhubung dengan polling aktif setiap 45 detik saat aplikasi berada di foreground untuk mendeteksi alert baru di area pantauan dan memicu notifikasi lokal berprioritas tinggi.
   - **Detail Insiden (`incidents/detail/`)**: Dari kartu insiden di Beranda (atau Peta), pengguna dapat melihat detail lengkap bencana, galeri media, lokasi & zona aman terdekat, melakukan konfirmasi/batal konfirmasi insiden (`is_confirmed`), serta membuka:
     - **Tambah Laporan (`incidents/add_report/`)**: Mengirim laporan perkembangan/bukti tambahan pada insiden yang sudah ada.
     - **Ajukan Pemulihan (`incidents/recovered/`)**: Mengajukan bukti bahwa kondisi bencana telah ditangani/pulih.

3. **Map / Peta Bencana (`map/`)**
   - Menampilkan peta interaktif OpenStreetMap berisi pin insiden bencana, pin zona aman (*safe zone*), dan posisi GPS pengguna.
   - Dilengkapi kolom pencarian, chip filter status/kategori (termasuk insiden berstatus `resolved`), kontrol peta, serta *modal bottom sheet* untuk pratinjau insiden dan zona aman.

4. **Create New Incident / Buat Laporan (`reports/`)**
   - Formulir pelaporan bencana baru dengan pemilihan jenis bencana, kebutuhan mendesak, penentuan titik koordinat via GPS/peta, deskripsi kejadian, dan unggah foto/video bukti yang dikompresi otomatis sebelum dikirim.

5. **History / Riwayat Laporan (`history/`)**
   - Menampilkan riwayat **Laporan Bencana** dan **Pengajuan Pemulihan** milik pengguna dengan jumlah total laporan dari API (`meta.total`), filter status moderasi, *pull-to-refresh*, serta *pagination* bernomor.

6. **Profile / Profil & Keamanan (`profile/`)**
   - Menampilkan kartu identitas pengguna, menu pengelolaan **Area Pantauan (*Watch Area*)**, fitur **Simulasi Peringatan Dini Bencana** (Banjir, Gempa Bumi, Tanah Longsor, Kebakaran dengan notifikasi lokal bersuara & vibrasi yang mendukung DND bypass), menu bantuan, dan tombol logout.

---

## Tech Stack & Environment

* **Platform**: Flutter (Mobile Android & iOS)
* **SDK Constraint**: Dart `^3.14.0` / Flutter SDK
* **Android Build Toolchain**:
  * **Android SDK**: `compileSdk = 37`, `minSdk = 26`, `coreLibraryDesugaringEnabled = true` (`com.android.tools:desugar_jdk_libs:2.1.4`)
  * **Gradle**: `9.5.0` | **AGP**: `9.3.1` | **Kotlin**: `2.4.20` | **CMake**: `3.22.1`
  * **Incremental Build**: `kotlin.incremental=false` pada `gradle.properties`
* **API Production**: `https://pantaura.mizaru.my.id/api/v1` (lihat [API.md](API.md))
* **Aset**: `assets/images/`, `assets/sounds/` (`warning-alert-5seconds.mp3`), dan font lokal **Plus Jakarta Sans** & **Inter**

---

## Dependencies Utama (`pubspec.yaml`)

* **State Management & Architecture**:
  * `flutter_riverpod: ^3.5.0` — State management reaktif (`Notifier` / `AsyncNotifier`)
  * `riverpod_lint: ^3.2.0` — Aturan lint khusus Riverpod
* **Networking & Storage**:
  * `dio: ^5.11.1` — HTTP client dengan interceptor autentikasi & pemetaan `ApiException`
  * `flutter_secure_storage: ^11.2.0` — Penyimpanan aman token Sanctum dan riwayat ID alert (`seen_alert_ids`)
* **Navigation & UI**:
  * `go_router: ^18.1.4` — Declarative routing dengan auth guards
  * `material_ui: ^1.11.1` — Komponen UI Material
  * `flutter_svg: ^2.5.0` — Rendering ikon & ilustrasi SVG
* **Notifications, Permissions & Utilities**:
  * `flutter_local_notifications: ^23.0.4` — Notifikasi lokal prioritas tinggi (peringatan dini & alert geofence)
  * `permission_handler: ^13.0.2` — Manajemen izin perangkat (lokasi, kamera, galeri, fallback notifikasi)
  * `url_launcher: ^6.3.3` — Tautan eksternal dan panggilan darurat (112)
* **Device, Maps & Hardware**:
  * `flutter_map: ^8.3.2` & `latlong2: ^0.10.1` — Peta OpenStreetMap dan kalkulasi koordinat
  * `geolocator: ^14.1.2` & `geocoding: ^5.0.1` — Lokasi GPS dan reverse geocoding alamat
  * `image_picker: ^1.2.4` & `flutter_image_compress_lite: ^3.0.1` — Pengambilan dan kompresi media laporan
* **Dev Dependencies**:
  * `flutter_lints: ^6.0.0`

---

## Struktur Folder (`lib/`)

Proyek menerapkan *layered architecture* berbasis fitur (*Feature-First*):

```text
lib/
├── core/
│   ├── models/           # Model data & serialisasi JSON (User, Incident, Report, Alert, WatchArea, dll.)
│   ├── network/          # ApiClient (Dio), ApiConfig, ApiException
│   ├── routing/          # Konfigurasi GoRouter & definisi rute (AppRouter, AppRoutes)
│   ├── services/         # Layanan API & perangkat (Auth, Incident, Report, WatchArea, Notification, Permission, Geocoding)
│   ├── theme/            # Token desain (AppColors, AppTypography, AppSpacing, AppTheme)
│   ├── utils/            # Helper & validator (AuthValidators, Formatters)
│   ├── widgets/          # Komponen global reusable (AppButton, IncidentStatusChip, dll.)
│   └── providers.dart    # Dependency Injection Riverpod untuk service & client
├── features/
│   ├── auth/             # Login, Registrasi, AuthNotifier, AuthState
│   ├── history/          # Riwayat laporan warga, filter tab, dan pagination bernomor
│   ├── home/             # Beranda warga, ringkasan status, filter kategori, watch area, alert polling
│   ├── incidents/        # Detail insiden, konfirmasi warga (is_confirmed), tambah laporan, pengajuan pemulihan
│   ├── map/              # Peta interaktif sebaran bencana & preview sheet
│   ├── profile/          # Profil pengguna, menu area pantauan, simulasi peringatan dini
│   ├── reports/          # Form buat laporan bencana baru
│   └── splash/           # Splash screen dengan pengecekan sesi & startup check
└── main.dart             # Entry point aplikasi & ProviderScope
```

Panduan pengembangan dan aturan kerja asisten selengkapnya tersedia di [AGENT.md](AGENT.md).
