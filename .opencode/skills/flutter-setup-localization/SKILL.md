---
name: flutter-setup-localization
description: Setup lokalisasi (flutter_localizations, intl, l10n.yaml). Use when adding translations, locale switching, or localized formatting (dates, numbers).
---

# Lokalisasi Flutter

## Use when
- Aplikasi perlu beberapa bahasa atau format tanggal/angka sesuai locale.

## Workflow
1. Tambahkan `flutter_localizations` dan `intl` ke `dependencies`.
2. Buat `l10n.yaml` di root:
   ```yaml
   arb-dir: lib/l10n
   template-arb-file: app_id.arb
   output-localization-file: app_localizations.dart
   ```
3. Buat `lib/l10n/app_id.arb` dan file `<locale>.arb` (mis. `app_en.arb`).
4. Aktifkan di `MaterialApp`: `localizationsDelegates`, `supportedLocales`.
5. Pakai `AppLocalizations.of(context)!.title` (atau generated getter).
6. Format dengan `intl`: `DateFormat.yMMMd(locale)`, `NumberFormat.currency(locale: ...)`.
7. Jalankan `flutter gen-l10n` / `flutter pub get` untuk regenerate.

## Catatan proyek
- Gunakan locale Indonesia (`id`) sebagai default bila tidak ditentukan lain.
- Pastikan teks panjang tidak overflow dengan panduan DESIGN.md (text scaling besar).
