---
name: dart-use-ffigen
description: Generate FFI bindings otomatis dengan package:ffigen. Use when wrapping a C/C++ header into Dart FFI bindings instead of writing them by hand.
---

# FFIgen

## Use when
- Ada header C (`*.h`) yang perlu dibungkus ke Dart FFI.

## Workflow
1. Tambahkan `ffigen` dan `build_runner` ke `dev_dependencies`.
2. Buat `lib/src/ffigen.yaml`:
   ```yaml
   name: NativeBindings
   description: Bindings for native library
   output: lib/src/native_bindings.dart
   headers:
     include:
       - path/to/header.h
   ```
3. Jalankan `dart run ffigen --config lib/src/ffigen.yaml` (atau lewat `build_runner`).
4. Load library dengan `DynamicLibrary.open('...')` dan pass ke generated class.
5. Uji binding dengan test kecil; commit hasil generate atau generate di CI.

## Catatan proyek
- Perlu toolchain native (CMake/compiler) sesuai AGENT.md.
