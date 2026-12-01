---
name: dart-use-pattern-matching
description: Penerapan pattern matching & switch expression Dart 3. Use when simplifying nested conditionals, casting, destructuring records, or exhaustively handling sealed states.
---

# Pattern Matching Dart 3

## Use when
- Cek tipe + destructuring, state sealed, atau if-else bertingkat.

## Workflow
1. Gunakan `if (x case Type(:final field))` untuk destructure objek/record.
2. Pakai `switch` expression untuk pemetaan ekshaustif:
   ```dart
   final label = switch (status) {
     Status.loading => 'Memuat',
     Status(:final message) => message,
   };
   ```
3. Manfaatkan `sealed class` + `switch` agar compiler menagih semua cabang.
4. Hindari `as`/`!` dengan `case` + guard `when`.
5. Gunakan `patterns` untuk list/map bila cocok, mis. `case [final first, ...]`.

## Catatan proyek
- Sesuai aturan proyek: hindari `!`, utamakan `?.`, `??`, dan pattern matching.
