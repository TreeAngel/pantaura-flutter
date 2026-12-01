---
name: dart-migrate-to-checks-package
description: Migrasi package:matcher ke package:checks. Use when replacing classic matchers with checks-style assertions in Dart tests.
---

# Migrasi ke package:checks

## Use when
- Ingin assertion lebih komposabel dan pesan error lebih jelas dari `package:matcher`.

## Workflow
1. Tambahkan `checks: ^0.x` ke `dev_dependencies`.
2. Import `package:checks/checks.dart`; ganti `expect(x, matcher)` dengan `check(x).equals(...)`.
3. Padanan umum: `equals` → `equals`, `isA<T>()` → `isA<T>()`, `hasLength(n)` → `hasLength(n)`, `throwsA` → `throws(...)`.
4. Bila tetap butuh matcher lama, gunakan `package:checks/checks.dart` bersama `package:matcher/matcher.dart`.
5. Jalankan `dart analyze` + test setelah migrasi bertahap per file.

## Catatan proyek
- Migrasi bertahap; jangan campur gaya assertion dalam satu file test yang sama.
