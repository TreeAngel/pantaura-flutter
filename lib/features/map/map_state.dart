import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../core/models/api_models.dart';

/// State immutable halaman peta bencana interaktif.
class MapData {
  /// Titik awal demo ( Jakarta Timur ) agar peta langsung terisi saat dibuka.
  static const LatLng demoCenter = LatLng(-6.19099, 106.84264);
  static const double demoZoom = 15.0;

  const MapData({
    this.incidents = const [],
    this.safeZones = const [],
    this.apiStatusCounts,
    this.selectedIncidentId,
    this.selectedDetail,
    this.selectedSafeZone,
    this.isDetailLoading = false,
    this.userPosition,
    this.activeStatusFilter,
    this.searchQuery = '',
  });

  final List<IncidentSummaryModel> incidents;

  /// Posko/titik aman — tidak ikut filter status insiden.
  final List<SafeZoneModel> safeZones;
  final StatusCountsModel? apiStatusCounts;
  final String? selectedIncidentId;
  final IncidentDetailModel? selectedDetail;
  final SafeZoneModel? selectedSafeZone;
  final bool isDetailLoading;
  final Position? userPosition;
  final String? activeStatusFilter;
  final String searchQuery;

  LatLng pointOf(IncidentSummaryModel incident) =>
      LatLng(incident.latitude, incident.longitude);

  LatLng pointOfSafeZone(SafeZoneModel zone) =>
      LatLng(zone.latitude, zone.longitude);

  /// Id marker posko memakai prefix agar tidak bertabrakan dengan insiden.
  String safeZoneMarkerId(SafeZoneModel zone) => 'safezone_${zone.id}';

  /// Filter status: null = Semua, 'pending' = menunggu verifikasi + sedang diproses.
  List<IncidentSummaryModel> get filteredIncidents {
    final query = searchQuery.trim().toLowerCase();
    return incidents.where((incident) {
      if (!_matchesStatus(incident.status, activeStatusFilter)) return false;
      if (query.isEmpty) return true;
      final address = incident.address ?? '';
      return incident.title.toLowerCase().contains(query) ||
          incident.disasterTypeLabel.toLowerCase().contains(query) ||
          address.toLowerCase().contains(query);
    }).toList();
  }

  /// Jumlah untuk chip filter: semua / terverifikasi / menunggu / pulih.
  Map<String, int> get statusCounts {
    final counts = apiStatusCounts;
    if (counts != null) {
      return {
        'all': counts.all,
        'verified': counts.verified,
        'pending': counts.inProcess,
        'resolved': counts.resolved,
      };
    }

    return {
      'all': incidents.length,
      'verified': incidents
          .where((incident) => incident.status == 'verified')
          .length,
      'pending': incidents
          .where((incident) =>
              incident.status == 'unverified' ||
              incident.status == 'resolution_submitted')
          .length,
      'resolved': incidents
          .where((incident) => incident.status == 'resolved')
          .length,
    };
  }

  static bool _matchesStatus(String status, String? filter) => switch (filter) {
        null => true,
        'verified' => status == 'verified',
        'pending' =>
          status == 'unverified' || status == 'resolution_submitted',
        'resolved' => status == 'resolved',
        _ => true,
      };

  MapData copyWith({
    List<IncidentSummaryModel>? incidents,
    List<SafeZoneModel>? safeZones,
    StatusCountsModel? apiStatusCounts,
    String? selectedIncidentId,
    bool clearSelection = false,
    IncidentDetailModel? selectedDetail,
    bool clearSelectedDetail = false,
    SafeZoneModel? selectedSafeZone,
    bool clearSelectedSafeZone = false,
    bool? isDetailLoading,
    Position? userPosition,
    bool clearUserPosition = false,
    String? activeStatusFilter,
    bool clearStatusFilter = false,
    String? searchQuery,
  }) {
    return MapData(
      incidents: incidents ?? this.incidents,
      safeZones: safeZones ?? this.safeZones,
      apiStatusCounts: apiStatusCounts ?? this.apiStatusCounts,
      selectedIncidentId:
          clearSelection ? null : (selectedIncidentId ?? this.selectedIncidentId),
      selectedDetail: clearSelectedDetail
          ? null
          : (selectedDetail ?? this.selectedDetail),
      selectedSafeZone: clearSelectedSafeZone
          ? null
          : (selectedSafeZone ?? this.selectedSafeZone),
      isDetailLoading: isDetailLoading ?? this.isDetailLoading,
      userPosition:
          clearUserPosition ? null : (userPosition ?? this.userPosition),
      activeStatusFilter: clearStatusFilter
          ? null
          : (activeStatusFilter ?? this.activeStatusFilter),
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}
