---
name: dart-use-path-package
description: Manipulasi path lintas platform dengan package:path & package:file. Use when building file paths, joining segments, or accessing app directories cross-platform.
---

# package:path & package:file

## Use when
- Menggabungkan path, mengambil direktori aplikasi, atau menulis file lintas platform.

## Workflow
1. Tambahkan `path` dan `path_provider` (Flutter) / `file` ke `pubspec.yaml`.
2. Gunakan `join`, `split`, `basename`, `extension` dari `package:path/path.dart`, jangan konkatenasi string dengan `/` atau `\`.
3. Untuk Flutter: `getApplicationDocumentsDirectory()` / `getTemporaryDirectory()` dari `path_provider`.
4. Abstraksi filesystem dengan `package:file` bila ingin mudah di-mock di test.
5. Tutup file/stream setelah selesai dan tangani `FileSystemException`.

## Catatan proyek
- Hindari hardcode path absolut Windows di kode; selalu pakai API platform.
