---
name: dart-use-primary-constructors
description: Penggunaan primary constructor di Dart. Use when defining classes with a concise primary constructor (Dart 3.x) and deciding between positional and named parameters.
---

# Primary Constructor

## Use when
- Mendefinisikan kelas dengan field sederhana yang bisa langsung jadi parameter konstruktor.

## Workflow
1. Syntax ringkas: `class Point(this.x, this.y);` atau `class Point({required this.x, required this.y});`.
2. Pakai named parameter untuk argumen > 2 agar呼叫 situs tetap jelas.
3. Tambahkan `const` bila memungkinkan agar widget/objek bisa di-const.
4. Untuk immutable state, pertimbangkan `final` field + `copyWith` (Freezed bila kompleks).
5. Hindari sekunder constructor yang hanya meneruskan nilai — gunakan named constructor bila maknanya berbeda.

## Catatan proyek
- Selaraskan dengan pola immutable state di `.agent/skills/dart-flutter-patterns/SKILL.md`.
