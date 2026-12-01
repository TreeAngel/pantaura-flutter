---
name: dart-write-documentation
description: Penulisan dokumentasi API Dart (///). Use when adding or improving Dartdoc comments for public APIs, libraries, and parameters.
---

# Dartdoc Dart

## Use when
- Menulis docs untuk public API/class/method/parameter.

## Workflow
1. Awali dengan `///` (bukan `//`) tepat di atas deklarasi.
2. Kalimat pertama adalah ringkasan singkat, diakhiri titik; lanjutkan detail di paragraf berikutnya.
3. Dokumentasikan parameter/return/error bila tidak jelas: `@param`, `@returns`, `@throws` atau prosa.
4. Sertakan contoh dengan `[contoh](...)` atau fenced ```dart``` bila membantu.
5. Tautkan simbol dengan `[NamaClass]`; hindari docs yang hanya mengulang nama method.
6. Cek dengan `dart doc .` dan perbaiki warning.

## Catatan proyek
- Utamakan dokumentasi pada `lib/core/` (theme, network, services) yang dipakai lintas fitur.
