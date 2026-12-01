---
name: dart-fix-runtime-errors
description: Memperbaiki runtime error dengan get_runtime_errors & LSP. Use when diagnosing exceptions, type errors, or crashes reported by the analyzer or a running Dart/Flutter app.
---

# Fix Runtime Errors

## Use when
- Ada exception/stack trace, error analyzer, atau perilaku crash saat runtime.

## Workflow
1. Kumpulkan pesan error lengkap + stack trace (log `flutter run` / `role=server` di `opencode.log`).
2. Gunakan tool diagnostik yang tersedia (`get_runtime_errors`, LSP diagnostics) bila ada.
3. Baca baris pertama stack trace yang menunjuk ke kode proyek, bukan frame framework.
4. Perbaiki akar masalah (null, tipe, async, context setelah await), jangan hanya menyembunyikan dengan `try/catch` kosong.
5. Tambahkan test regresi yang mereproduksi error.
6. Verifikasi: `dart analyze` lalu `flutter test`.

## Catatan proyek
- Hindari `!`; gunakan `?.`, `??`, atau pattern matching. Cek `context.mounted` setelah `await`.
