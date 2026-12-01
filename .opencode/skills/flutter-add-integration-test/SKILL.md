---
name: flutter-add-integration-test
description: Setup & pembuatan integration test dengan Flutter Driver. Use when adding end-to-end tests that drive a real app on a device or emulator.
---

# Integration Test Flutter

## Use when
- Menguji alur pengguna penuh di emulator/perangkat (login → fitur → logout).

## Workflow
1. Tambahkan `integration_test` dan `flutter_test` ke `dev_dependencies`.
2. Buat `integration_test/app_test.dart` dengan `IntegrationTestWidgetsFlutterBinding.ensureInitialized()`.
3. Tulis skenario dengan `testWidgets(...)` dan `tester.tap()/enterText()/pumpAndSettle()`.
4. Jalankan: `flutter test integration_test/app_test.dart` (atau `flutter drive` untuk driver lama).
5. Flutter Driver sudah deprecated — utamakan `package:integration_test`, sebutkan driver hanya untuk legacy.
6. Pastikan backend/test environment tersedia dan data bisa di-reset tiap run.

## Catatan proyek
- Base API produksi `https://pantaura.mizaru.my.id/api/v1` — jangan dipakai untuk test destruktif.
