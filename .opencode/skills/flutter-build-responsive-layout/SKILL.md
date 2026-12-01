---
name: flutter-build-responsive-layout
description: Layout responsif (LayoutBuilder, MediaQuery, Expanded/Flexible). Use when adapting UI to different screen sizes, orientations, or breakpoints.
---

# Layout Responsif

## Use when
- UI harus tampil baik di phone kecil, tablet, landscape, atau font besar.

## Workflow
1. Gunakan `LayoutBuilder` untuk constraint-based breakpoint, bukan hardcode ukuran device.
2. `MediaQuery.sizeOf(context)` / `MediaQuery.textScalerOf(context)` untuk orientation dan aksesibilitas.
3. `Expanded`/`Flexible` untuk pembagian ruang; `Wrap` untuk konten yang bisa pindah baris.
4. Batasi lebar konten dengan `ConstrainedBox(maxWidth: ...)` agar tidak terlalu lebar di tablet.
5. Uji dengan beberapa ukuran via widget test / emulator.
6. Dukung text scaling besar tanpa overflow (DESIGN.md: elder-friendly).

## Catatan proyek
- Touch target minimal 48–56 px dan kontras WCAG AAA sesuai DESIGN.md.
