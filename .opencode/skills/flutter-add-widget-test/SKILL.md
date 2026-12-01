---
name: flutter-add-widget-test
description: Menulis widget test dengan WidgetTester. Use when testing a Flutter widget's rendering, interactions, and state changes without a device.
---

# Widget Test

## Use when
- Menguji tampilan/interaksi widget: teks, tap, input, validasi, loading/error state.

## Workflow
1. Import `package:flutter_test/flutter_test.dart`.
2. Pump widget dalam `MaterialApp` (atau `ProviderScope` untuk Riverpod) + `tester.pumpAndSettle()`.
3. Temukan dengan `find.text`, `find.byType`, `find.byKey`; gunakan key stabil bila perlu.
4. Interaksi: `await tester.tap(...)`, `await tester.enterText(...)`, lalu `await tester.pump()`/`pumpAndSettle()`.
5. Assert dengan `expect(find..., findsOneWidget)`, `matchesGoldenFile` untuk golden test.
6. Override provider: `ProviderScope(overrides: [someProvider.overrideWithValue(...)])`.
7. Hindari bergantung pada animasi/network; inject fake repository.

## Catatan proyek
- Bungkus dengan `ProviderScope` karena state management proyek memakai Riverpod.
- Target sentuh minimal 48–56 px sesuai DESIGN.md — bisa di-assert di test.
