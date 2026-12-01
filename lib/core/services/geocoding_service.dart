import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart';

/// Layanan geocoding (alamat ↔ koordinat) dengan cache memori sederhana.
class GeocodingService {
  final Map<String, String> _reverseCache = <String, String>{};
  final Geocoding _geocoding = Geocoding();

  /// Forward geocoding: mencari koordinat dari teks alamat/wilayah.
  Future<LatLng?> searchCoordinates(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return null;

    try {
      final locations = await _geocoding.locationFromAddress(trimmed);
      if (locations.isEmpty) return null;
      return LatLng(locations.first.latitude, locations.first.longitude);
    } catch (_) {
      return null;
    }
  }

  /// Reverse geocoding: menerjemahkan koordinat menjadi nama alamat ringkas.
  Future<String?> getAddressFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    final cacheKey =
        '${latitude.toStringAsFixed(4)},${longitude.toStringAsFixed(4)}';
    final cached = _reverseCache[cacheKey];
    if (cached != null) return cached;

    try {
      final placemarks = await _geocoding.placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isEmpty) return null;

      final place = placemarks.first;
      final parts = <String?>[
        place.street,
        place.subLocality,
        place.locality,
        place.subAdministrativeArea,
      ]
          .whereType<String>()
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toSet();

      if (parts.isEmpty) return null;
      final formatted = parts.join(', ');
      _reverseCache[cacheKey] = formatted;
      return formatted;
    } catch (_) {
      return null;
    }
  }
}
