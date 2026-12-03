# AGENT GUIDELINES & PROJECT CONTEXT: PANTAURA

Panduan kerja, standar arsitektur, tech stack, dan instruksi khusus pengembangan aplikasi **Pantaura** (sebelumnya SiagaKita).

---

## 1. Aturan Komunikasi & Kerja AI Assistant (User Rules)

* **Jawaban Langsung & Ringkas**:
  - Jika pengguna hanya memberikan pertanyaan, jawab langsung, to the point, dan hanya menjawab apa yang ditanyakan tanpa penjelasan panjang yang bertele-tele.
* **Penggunaan Skill Otomatis**:
  - Wajib secara otomatis menerapkan instruksi dan best practices dari `.agent/skills/dart-flutter-patterns/SKILL.md` setiap kali mengerjakan kode Dart & Flutter di proyek ini tanpa perlu instruksi implisit/eksplisit.
* **State Management**:
  - Seterusnya selalu gunakan **Riverpod** (`flutter_riverpod` & `riverpod_lint`) untuk state management di seluruh fitur aplikasi.
* **Sinkronisasi Desain (Stitch)**:
  - Selalu sinkronkan dan jadikan desain dari project Stitch **"Pantaura Flutter"** (`projects/13707441510623217137`) serta [DESIGN.md] sebagai acuan visual utama (WCAG AAA, Elder-Friendly, touch target min 48-56px).
* **Routing Menggunakan go_router**:
  - Untuk routing project flutter selalu gunakan dependensi (`go_router`).
* **Struktur Widget & Modal Sheet**:
  - Ekstrak komponen UI sebagai class widget terpisah (`StatelessWidget` / `StatefulWidget`), hindari helper method yang mengembalikan `Widget`, dan gunakan `const` sebisa mungkin.
  - Gunakan `showModalBottomSheet` dengan base layout `ConstrainedBox(maxHeight: ...)` + `Flexible(child: SingleChildScrollView(...))` + `SafeArea(top: false)` agar responsif dan bebas overflow.
* **Anti Memory-Leak, Async Safety & Verifikasi**:
  - Wajib membersihkan `Timer`, `AppLifecycleListener`, dan controller pada `ref.onDispose` / `dispose()`.
  - Selalu cek `mounted` / `ref.mounted` setelah `await` sebelum memperbarui state atau mengakses `BuildContext`.
  - Jangan meminta izin perangkat di dalam `build()`; minta izin sebelum aksi pengguna.
  - Verifikasi perubahan kode menggunakan `analyze_files` (`flutter_dart-mcp-server`) hingga bebas error.

---

## 2. Tech Stack & Environment

* **Platform**: Flutter (Mobile Android & iOS)
* **SDK Constraint**: Dart `^3.14.0` / Flutter SDK
* **Gradle & Build Toolchain Android**:
  - **Android SDK**: `compileSdk = 37`, `minSdk = 26`, `coreLibraryDesugaringEnabled = true` (`com.android.tools:desugar_jdk_libs:2.1.4`).
  - **Gradle Version**: `9.5.0` (dikonfigurasi pada `gradle-wrapper.properties`)
  - **Android Gradle Plugin (AGP)**: `9.3.1` (dikonfigurasi pada `settings.gradle.kts`)
  - **Kotlin Version**: `2.4.20`
  - **CMake SDK**: `3.22.1` (diperlukan oleh paket FFI/JNI)
  - **Incremental Build**: `kotlin.incremental=false` di `gradle.properties` (untuk menghindari file-lock cache bug `.tab` di Windows).
* **Aset Aplikasi (`pubspec.yaml`)**:
  - `assets/images/` & `assets/sounds/` (termasuk `warning-alert-5seconds.mp3` dan raw resource Android `res/raw/warning_alert_5seconds.mp3`).

---

## 3. Dependencies Utama (`pubspec.yaml`)

### **State Management & Architecture**
* `flutter_riverpod: ^3.5.0` — State management modern (Notifier / AsyncNotifier).
* `riverpod_lint: ^3.2.0` — Linter khusus Riverpod untuk menjaga best practice.

### **Networking, Storage & API**
* `dio: ^5.11.1` — HTTP Client dengan interceptor untuk token auth, header JSON, dan custom exception mapping.
* `flutter_secure_storage: ^11.2.0` — Penyimpanan aman untuk token autentikasi Sanctum dan daftar ID alert yang sudah dinotifikasi (`seen_alert_ids`).
* **Base URL Production**: `https://pantaura.mizaru.my.id/api/v1`
* **Dokumentasi API Lengkap**: Tertera pada [API.md].

### **Navigation & UI**
* `go_router: ^18.1.4` — Declarative routing dengan auth guards.
* **Font lokal** (tanpa `google_fonts`) — Plus Jakarta Sans (Headlines) & Inter (Body/Labels) dari folder `fonts/`, dideklarasikan di `pubspec.yaml`, dipakai lewat `AppTypography`.
* `material_ui: ^1.11.1` — Komponen UI Material.
* `flutter_svg: ^2.5.0` — Rendering aset ikon & ilustrasi SVG.

### **Notifications, Permissions & Utilities**
* `flutter_local_notifications: ^23.0.4` — Notifikasi lokal prioritas tinggi (simulasi peringatan dini & alert area pantauan, DND bypass, suara `warning_alert_5seconds`, vibrasi).
* `permission_handler: ^13.0.2` — Pemeriksaan dan permintaan izin perangkat (lokasi, kamera, galeri, fallback notifikasi).
* `url_launcher: ^6.3.3` — Peluncuran tautan eksternal dan panggilan darurat (112).

### **Device, Maps & Hardware**
* `flutter_map: ^8.3.2` — Visualisasi peta OpenStreetMap & peta interaktif.
* `latlong2: ^0.10.1` — Konversi koordinat & geometry untuk peta.
* `geolocator: ^14.1.2` — Deteksi koordinat GPS pengguna untuk laporan darurat & geofencing.
* `geocoding: ^5.0.1` — Reverse geocoding koordinat menjadi alamat.
* `image_picker: ^1.2.4` — Pengambilan foto & video bukti laporan insiden / resolusi bencana.
* `flutter_image_compress_lite: ^3.0.1` — Kompresi gambar sebelum upload laporan/resolusi.

### **Dev Dependencies**
* `flutter_lints: ^6.0.0` — Aturan lint standar Flutter.

---

## 4. Struktur Folder & Arsitektur (`lib/`)

Menerapkan layered architecture berbasis fitur (*Feature-First*):

```
lib/
├── core/
│   ├── models/           # Objek data model & serialisasi JSON (User, Incident, Report, Alert, WatchArea, dll.)
│   ├── network/          # ApiClient (Dio), ApiConfig, ApiException
│   ├── routing/          # Konfigurasi GoRouter & definisi rute (AppRouter, AppRoutes)
│   ├── services/         # Layer komunikasi & layanan perangkat (Auth, Incident, Report, WatchArea, Notification, Permission, Geocoding)
│   ├── theme/            # Token desain (AppColors, AppTypography, AppSpacing, AppTheme)
│   ├── utils/            # Helper & validator (AuthValidators, Formatters)
│   ├── widgets/          # Komponen global reusable (AppButton, IncidentStatusChip, dll.)
│   └── providers.dart    # Dependency Injection Riverpod untuk service & client
├── features/
│   ├── auth/             # Login, Registrasi, AuthNotifier, AuthState
│   ├── history/          # Riwayat laporan warga, filter tab, dan pagination bernomor
│   ├── home/             # Beranda warga, ringkasan status, filter kategori, watch area, alert polling
│   ├── incidents/        # Detail insiden, konfirmasi warga (is_confirmed), pengajuan pemulihan
│   ├── map/              # Peta interaktif sebaran bencana & preview sheet
│   ├── profile/          # Profil pengguna, menu area pantauan, simulasi peringatan dini
│   ├── reports/          # Form buat laporan bencana baru
│   └── splash/           # Splash screen dengan pengecekan sesi & startup check
└── main.dart             # Entry point aplikasi & ProviderScope
```

---

## 5. Flutter & Dart Best Practices

1. **State Management Riverpod**:
   - Gunakan `Notifier` / `AsyncNotifier` untuk mengelola state mutable.
   - Gunakan sealed class untuk state (misal `Loading`, `Success`, `Error`).
   - Hindari logic bisnis di dalam widget (`ConsumerStatefulWidget` / `ConsumerWidget` hanya menangani UI & interaksi).
2. **Null Safety & Dart 3 Patterns**:
   - Hindari bang operator (`!`), gunakan fallback `??` atau pattern matching.
   - Gunakan destructuring dan switch expressions untuk memproses variasi data enum/status.
3. **Validasi Input**:
   - Selalu lakukan validasi email (format RFC regex) dan kata sandi (minimal 12 karakter dengan setidaknya 1 huruf kapital dan 1 huruf kecil serta 1 karakter khusus) sebelum request dikirim ke backend.
4. **Networking**:
   - Tangani error menggunakan `ApiException` terpusat agar pesan error backend selalu ramah pengguna.
   - Lampirkan token Sanctum secara otomatis via Dio interceptor.
5. **Aksesibilitas (WCAG AAA)**:
   - Target sentuh minimal 48dp (tombol utama 54-56dp).
   - Kontras warna teks dan latar belakang harus memenuhi rasio kontras tinggi sesuai panduan desain.
6. **Notifikasi Lokal & Polling Alert**:
   - `NotificationService` dikelola sebagai singleton melalui `notificationServiceProvider` dengan pembersihan di `ref.onDispose`.
   - Polling alert aktif (`WatchAreaNotifier`) berjalan setiap 45 detik hanya saat aplikasi berada di foreground (`AppLifecycleListener`), berhenti saat `paused`/`detached`, dan melakukan guard `_isFetching` agar `Timer` dan `onResume` tidak melakukan fetch bersamaan.
   - ID alert yang sudah dinotifikasi disimpan persisten di `flutter_secure_storage` (didukung cache `Set<String>` di memori) agar tidak terjadi notifikasi ganda saat aplikasi dibuka ulang.
   - Tangani `ApiException` pada polling dengan logging tanpa mematikan timer.
7. **API Filtering & Pagination**:
   - Filter status `resolved` memanggil query `status=resolved` secara spesifik pada endpoint `/incidents` dan `/incidents/map`.
   - Ringkasan jumlah status/kategori menggunakan metadata `status_counts` dan `meta.total` dari API, dengan navigasi pagination bernomor (`goToPage`).
8. **Media Pengambilan Foto/Video**:
   - Gunakan `image_picker` untuk mengambil foto/video dan untuk memilih media dari galeri.
   - Gunakan `flutter_image_compress_lite` untuk kompresi gambar sebelum upload.
   - Saat pengambilan media menggunakan dengan camera, pastikan untuk menggunakan resolusi yang optimal untuk upload.
   - File gambar sementara disimpan dicache sampai laporan media diupload/keluar dari screen terkait, setelah itu hapus file cache tersebut.
   - Handling MainActivity destruction (`image_picker`)
When under high memory pressure the Android system may kill the MainActivity of the application using the image_picker. On Android the image_picker makes use of the default Intent.ACTION_GET_CONTENT or MediaStore.ACTION_IMAGE_CAPTURE intents. This means that while the intent is executing the source application is moved to the background and becomes eligible for cleanup when the system is low on memory. When the intent finishes executing, Android will restart the application. Since the data is never returned to the original call use the ImagePicker.retrieveLostData() method to retrieve the lost data. For example:

```dart
Future<void> getLostData() async {
  final picker = ImagePicker();
  final LostDataResponse response = await picker.retrieveLostData();
  if (response.isEmpty) {
    return;
  }
  final List<XFile>? files = response.files;
  if (files != null) {
    _handleLostFiles(files);
  } else {
    _handleError(response.exception);
  }
}
```

This check should always be run at startup in order to detect and handle this case.