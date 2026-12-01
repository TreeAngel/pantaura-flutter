---
name: dart-generate-test-mocks
description: Membuat mock test dengan mockito & build_runner. Use when a test needs generated mocks, stubs, or verification of interactions with dependencies.
---

# Mock Test dengan Mockito

## Use when
- Dependensi tidak bisa diganti dengan fake sederhana dan perlu verifikasi interaksi.

## Workflow
1. Tambahkan `mockito` dan `build_runner` ke `dev_dependencies`.
2. Buat file `test/..._mocks.dart`, awali dengan `@GenerateMocks([SomeClass])` / `@MockSpec<T>()`.
3. Jalankan `dart run build_runner build --delete-conflicting-outputs`.
4. Di test: `when(mock.method(any)).thenReturn(value)` lalu `verify(mock.method(...)).called(1)`.
5. `addAdditionalExpectations` atau `expectLater` untuk async; reset mock antar test bila perlu.

## Catatan proyek
- Utamakan fake ringan + injection dependency; generated mock hanya bila benar-benar perlu.
- `build_runner` bisa lambat di Windows — jalankan sekali untuk semua file.
