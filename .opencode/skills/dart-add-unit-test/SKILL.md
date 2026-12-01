---
name: dart-add-unit-test
description: Menulis unit test dengan package:test. Use when creating or updating Dart unit tests for pure Dart classes, validators, formatters, or business logic.
---

# Dart Unit Test

## Use when
- Menguji kelas/fungsi Dart murni (validator, formatter, kalkulasi, notifier tanpa UI).

## Workflow
1. Pastikan `test: ^1.x` ada di `dev_dependencies` (Flutter cukup `flutter_test`).
2. Buat file di `test/` meniru struktur `lib/`, mis. `test/core/utils/validators_test.dart`.
3. Import `package:test/test.dart` (atau `package:flutter_test/flutter_test.dart`).
4. Susun dengan `group()` + `test()`/`testWidgets()` yang deskriptif (arrange-act-assert).
5. Pakai `expect(actual, matcher)`; exception: `expect(() => f(), throwsA(isA<SomeException>()))`.
6. Jalankan `dart test` / `flutter test test/path_test.dart`.

## Catatan proyek
- Injeksi dependensi agar tidak perlu mock; gunakan fake sederhana bila perlu.
