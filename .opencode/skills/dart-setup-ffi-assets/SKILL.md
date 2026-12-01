---
name: dart-setup-ffi-assets
description: Konfigurasi Native Assets FFI (build.dart / link.dart). Use when adding native libraries, Native Assets, or bundling FFI assets into a Dart/Flutter build.
---

# Native Assets / FFI Assets

## Use when
- Membutuhkan library native (`.so`, `.dylib`, `.dll`) atau pipeline Native Assets.

## Workflow
1. Untuk Native Assets modern: buat `build.dart` di root package dan `hook/build.dart` bila memakai `package:hooks`.
2. Deklarasikan `NativeAsset` dengan `target`, `assets`, dan `dependencies` di `build.dart`.
3. Jalankan `dart run native_assets_cli:build` / biarkan `flutter build` memanggil hook.
4. Untuk pendekatan klasik: taruh binary di `android/src/main/jniLibs/<abi>/` atau `ios/`, daftarkan di `pubspec.yaml` (`flutter: assets:`).
5. Pastikan ABI target lengkap (armeabi-v7a, arm64-v8a, x86_64).
6. Uji di perangkat nyata, bukan hanya emulator.

## Catatan proyek
- AGENT.md menyebut CMake 3.22.1 diperlukan toolchain FFI/JNI di Windows.
