---
name: flutter-apply-architecture-best-practices
description: Arsitektur berlapis Flutter (UI, Logic, Data). Use when structuring a new feature or refactoring code into UI, state/logic, and data layers.
---

# Arsitektur Berlapis Flutter

## Use when
- Menambah fitur baru atau merapikan kode yang bercampur UI, logic, dan network.

## Workflow
1. Feature-first: `lib/features/<feature>/{data,domain,presentation}/` + `lib/core/` bersama.
2. Lapisan data: model/DTO + service (Dio) + repository; serialisasi di model, bukan di widget.
3. Lapisan logic: Riverpod `Notifier`/`AsyncNotifier` yang memanggil repository; state immutable.
4. Lapisan UI: widget "dumb", konsumsi provider dengan `ref.watch`, navigasi via `go_router`.
5. Dependency injection lewat provider Riverpod di `lib/core/providers.dart`.
6. Hindari `BuildContext` di lapisan data/logic; Hindari `setState` untuk state lintas widget.
7. Uji tiap lapisan terpisah (unit test logic, widget test UI).

## Catatan proyek
- Ikuti struktur di AGENT.md: `core/{models,network,services,theme,utils,widgets}` dan `features/...`.
- Wajib Riverpod + go_router; design mengikuti DESIGN.md / Stitch "Pantaura Flutter".
