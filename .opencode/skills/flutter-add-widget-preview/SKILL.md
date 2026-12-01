---
name: flutter-add-widget-preview
description: Menambahkan widget preview (previews.dart). Use when creating previews of widgets for the widget preview tool without running the full app.
---

# Widget Preview

## Use when
- Ingin melihat satu widget secara isolated di panel preview.

## Workflow
1. Buat `previews.dart` dekat widget (mis. `lib/core/widgets/previews.dart`).
2. Definisikan fungsi/annotasi preview yang tersedia di SDK (mis. `@Preview()` bila didukung versi Flutter).
3. Bungkus widget dengan `MaterialApp`/`Directionality` bila memakai `Theme`, `Text`, atau `Navigator`.
4. Berikan beberapa state (default, loading, error, disabled) agar desain mudah diverifikasi.
5. Jalankan preview melalui tool/IDE yang mendukung, atau fallback ke `flutter run` dengan route khusus.
6. Pastikan preview tidak mengandung logika/network.

## Catatan proyek
- Gunakan token dari `lib/core/theme/` agar preview mewakili desain Stitch/DESIGN.md.
