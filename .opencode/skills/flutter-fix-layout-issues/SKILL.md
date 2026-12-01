---
name: flutter-fix-layout-issues
description: Memperbaiki error layout Flutter (overflow, unbounded constraints). Use when the screen shows yellow/black stripes, "RenderFlex overflowed", or unbounded height/width errors.
---

# Perbaiki Error Layout

## Use when
- Muncul `RenderFlex overflowed`, `unbounded constraints`, atau pixel overflow.

## Workflow
1. Baca error lengkap: widget mana yang overflow dan jumlah pixelnya.
2. Untuk `Row`/`Column` dalam scroll: bungkus children dengan `Expanded`/`Flexible`.
3. Untuk tinggi tak terhingga di `Column` → `ListView`: beri `Expanded` atau `Flexible` pada list.
4. Untuk konten panjang: `Flexible(child: Text(..., overflow: TextOverflow.ellipsis, maxLines: n))`.
5. Gunakan `SingleChildScrollView` + `ConstrainedBox`/`IntrinsicHeight` hanya bila memang perlu.
6. Cek `mainAxisSize`/`crossAxisAlignment`, padding, dan `SizedBox` yang memaksa ukuran.
7. Verifikasi ulang di emulator dengan text scaling besar.

## Catatan proyek
- Jangan sembunyikan overflow dengan `clipBehavior` tanpa memperbaiki akar masalah.
