import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers.dart';

/// Menampilkan alamat dari API atau otomatis melakukan reverse geocoding
/// dari [latitude] & [longitude] jika [address] kosong.
class ResolvedAddressText extends ConsumerWidget {
  const ResolvedAddressText({
    super.key,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.fallbackText,
    this.style,
    this.maxLines,
    this.overflow,
  });

  final String? address;
  final double latitude;
  final double longitude;
  final String fallbackText;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final raw = address?.trim();
    if (raw != null && raw.isNotEmpty) {
      return Text(
        raw,
        style: style,
        maxLines: maxLines,
        overflow: overflow,
      );
    }

    final resolved = ref
        .watch(reverseGeocodeProvider((lat: latitude, lng: longitude)))
        .value;
    final displayText = (resolved != null && resolved.trim().isNotEmpty)
        ? resolved.trim()
        : fallbackText;

    return Text(
      displayText,
      style: style,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
