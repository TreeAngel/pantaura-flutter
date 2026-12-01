---
name: flutter-setup-declarative-routing
description: Konfigurasi routing deklaratif (go_router). Use when defining routes, nested navigation, deep links, or auth redirects in Flutter.
---

# Routing dengan go_router

## Use when
- Menambah halaman, route bertingkat, deep link, atau auth guard.

## Workflow
1. Pastikan `go_router` ada di `dependencies`.
2. Definisikan `GoRouter` dengan `routes: [GoRoute(path: '/', builder: ...)]`.
3. Gunakan `context.go('/path')` untuk replace, `context.push('/path')` untuk stack.
4. Auth guard: `redirect: (context, state) { ... }` + `refreshListenable` dari notifier Riverpod.
5. Passing argumen lewat `pathParameters`/`extra`, baca di `state` — jangan `ModalRoute.of`.
6. Daftarkan `GoRouterProvider` di `ProviderScope` dan gunakan di `MaterialApp.router`.
7. Uji redirect dengan unit test pada callback redirect.

## Catatan proyek
- AGENT.md mewajibkan `go_router`; jangan pakai `Navigator.pushNamed` untuk fitur baru.
- Alur auth dan daftar route mengikuti `lib/features/`.
