---
name: dart-use-doc-examples
description: Menyisipkan contoh kode eksternal di Dartdoc ({@example}). Use when documenting an API with an external code sample instead of an inline code block.
---

# Dartdoc {@example}

## Use when
- Dokumentasi API ingin menautkan contoh dari file eksternal agar tidak duplikat kode.

## Workflow
1. Taruh contoh di `example/` atau `doc/` (mis. `example/foo/bar.dart`).
2. Di Dartdoc: `{@example example/foo/bar.dart region}` dengan `// region: name` ... `// endregion: name` di file contoh.
3. Tanpa region, seluruh file akan disertakan: `{@example example/foo/bar.dart}`.
4.Pastikan path relatif terhadap root package dan file contoh valid (`dart analyze example/`).
5. Periksa hasil dengan `dart doc .` dan buka `doc/api/index.html`.

## Catatan proyek
- Contoh sebaiknya bisa dijalankan agar dokumentasi tetap akurat.
