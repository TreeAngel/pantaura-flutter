---
name: dart-resolve-package-conflicts
description: Mengatasi konflik versi package pub get. Use when `flutter pub get` fails due to SDK constraints, version solving, or dependency overrides.
---

# Resolusi Konflik Package

## Use when
- `pub get` gagal karena constraint bertabrakan atau versi tidak tersedia.

## Workflow
1. Baca pesan error "because ... depends on ..." untuk melihat rantai konflik.
2. Jalankan `flutter pub get` (bukan `dart pub get`) agar constraint Flutter SDK terpenuhi.
3. Cek `flutter pub outdated` untuk melihat versi yang tersedia.
4. Longgarkan constraint di `pubspec.yaml` bila aman; hindari `dependency_overrides` kecuali sementara.
5. `flutter pub cache repair` bila cache korup; hapus `pubspec.lock` hanya bila perlu resolve ulang penuh.
6. Verifikasi `dart analyze` dan test setelah resolve.

## Catatan proyek
- SDK proyek: Dart `^3.14.0`. Jangan turunkan constraint hanya agar `pub get` lolos.
