---
name: dart-collect-coverage
description: Mengumpulkan test coverage & laporan LCOV. Use when measuring test coverage, generating lcov.info, or reporting which lines are untested.
---

# Coverage Dart/Flutter

## Use when
- Mengukur cakupan test dan menghasilkan laporan LCOV.

## Workflow
1. Flutter: `flutter test --coverage` → `coverage/lcov.info`.
2. Dart murni: `dart test --coverage=coverage`, lalu `dart run coverage:format_coverage --lcov --in=coverage --out=coverage/lcov.info --packages=.dart_tool/package_config.json --report-on=lib`.
3. Lihat ringkasan: `dart run coverage:format_coverage --summary --lcov --in=coverage/lcov.info`.
4. Buka laporan HTML dengan `genhtml coverage/lcov.info -o coverage/html` (bila `lcov` tersedia).
5. Tambahkan `coverage/` ke `.gitignore` kecuali pipeline CI membutuhkannya.

## Catatan proyek
- Fokus coverage pada `lib/core/` dan notifier Riverpod; widget UI cukup widget test utama.
