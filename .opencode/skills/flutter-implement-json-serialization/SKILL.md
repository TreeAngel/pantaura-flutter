---
name: flutter-implement-json-serialization
description: Serialisasi JSON manual (fromJson/toJson) dengan dart:convert. Use when mapping API JSON to Dart models without code generation.
---

# Serialisasi JSON Manual

## Use when
- Model dari API perlu `fromJson`/`toJson` tanpa `json_serializable`.

## Workflow
1. Import `dart:convert`.
2. Definisikan model immutable dengan `final` field + konstruktor `const`.
3. `factory Model.fromJson(Map<String, dynamic> json)` — parse dengan aman: `json['field'] as String? ?? ''`.
4. `Map<String, dynamic> toJson()` untuk request body.
5. Handle nested list: `(json['items'] as List? ?? []).map((e) => Item.fromJson(e as Map<String, dynamic>)).toList()`.
6. Tangani format tanggal/null/int-vs-double eksplisit; jangan pakai `!` pada data API.
7. Parse di boundary data layer: `jsonDecode(response.body) as Map<String, dynamic>`.

## Catatan proyek
- Taruh model di `lib/core/models/` atau `lib/features/<feature>/data/models/`.
- API mengikuti `API.md`; gunakan Dio (bukan `http`) untuk request.
