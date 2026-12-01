---
name: dart-run-static-analysis
description: Menjalankan dart analyze & dart fix --apply. Use before finishing any Dart/Flutter change, or when analyzer reports lints and infos.
---

# Static Analysis

## Use when
- Selesai mengubah kode Dart/Flutter, atau ada lint/analyzer error.

## Workflow
1. Jalankan `dart analyze` (atau `flutter analyze`) dari root proyek.
2. Lihat daftar issue; perbaiki error dan warning yang relevan.
3. Terapkan perbaikan otomatis: `dart fix --apply` (Flutter: `flutter fix --apply`).
4. Format: `dart format .` (atau `flutter format`).
5. Jalankan ulang analisis sampai bersih, lalu `flutter test`.

## Catatan proyek
- `analysis_options.yaml` memuat `riverpod_lint` — patuhi lint Riverpod juga.
- Jangan menekan lint dengan `// ignore:` tanpa alasan yang jelas.
