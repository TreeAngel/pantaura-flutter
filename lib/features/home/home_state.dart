import '../../core/models/api_models.dart';

/// Filter kategori bencana untuk halaman Beranda sesuai API.md.
enum DisasterCategoryFilter {
  all(null, 'Semua'),
  flood('flood', 'Banjir'),
  earthquake('earthquake', 'Gempa Bumi'),
  landslide('landslide', 'Tanah Longsor'),
  fire('fire', 'Kebakaran');

  const DisasterCategoryFilter(this.apiValue, this.label);

  final String? apiValue;
  final String label;
}

/// Filter status bencana untuk tombol ringkasan status di Beranda.
enum IncidentStatusFilter {
  all(null, 'Semua'),
  verified('verified', 'Aktif'),
  inProcess('unverified', 'Proses'),
  resolved('resolved', 'Pulih');

  const IncidentStatusFilter(this.apiValue, this.label);

  final String? apiValue;
  final String label;
}

/// Ringkasan jumlah insiden berdasarkan status siklus hidupnya.
class IncidentStatusCounts {
  const IncidentStatusCounts({
    this.all = 0,
    this.verified = 0,
    this.inProcess = 0,
    this.resolved = 0,
  });

  final int all;
  final int verified;
  final int inProcess;
  final int resolved;

  int get total => all > 0 ? all : (verified + inProcess + resolved);
}

/// State immutable untuk halaman Beranda Warga.
class HomeData {
  const HomeData({
    required this.incidents,
    required this.allIncidentsForSummary,
    required this.safeZones,
    required this.watchAreas,
    this.currentUser,
    this.activeWatchArea,
    this.apiStatusCounts,
    this.selectedCategory = DisasterCategoryFilter.all,
    this.selectedStatus = IncidentStatusFilter.all,
    this.unreadAlertsCount = 0,
    this.currentPage = 1,
    this.lastPage = 1,
    this.isLoadingMore = false,
    this.isFiltering = false,
    this.userLatitude,
    this.userLongitude,
    required this.lastUpdated,
  });

  final List<IncidentSummaryModel> incidents;
  final List<IncidentSummaryModel> allIncidentsForSummary;
  final List<SafeZoneModel> safeZones;
  final List<WatchAreaModel> watchAreas;
  final UserModel? currentUser;
  final WatchAreaModel? activeWatchArea;
  final StatusCountsModel? apiStatusCounts;
  final DisasterCategoryFilter selectedCategory;
  final IncidentStatusFilter selectedStatus;
  final int unreadAlertsCount;
  final int currentPage;
  final int lastPage;
  final bool isLoadingMore;
  final bool isFiltering;
  final double? userLatitude;
  final double? userLongitude;
  final DateTime lastUpdated;

  bool get hasMore => currentPage < lastPage;

  IncidentStatusCounts get statusCounts {
    final counts = apiStatusCounts;
    if (counts != null) {
      return IncidentStatusCounts(
        all: counts.all,
        verified: counts.verified,
        inProcess: counts.inProcess,
        resolved: counts.resolved,
      );
    }

    var verified = 0;
    var inProcess = 0;
    var resolved = 0;

    for (final item in allIncidentsForSummary) {
      switch (item.status) {
        case 'verified':
          verified++;
        case 'unverified' || 'resolution_submitted':
          inProcess++;
        case 'resolved':
          resolved++;
      }
    }

    return IncidentStatusCounts(
      all: allIncidentsForSummary.length,
      verified: verified,
      inProcess: inProcess,
      resolved: resolved,
    );
  }

  Map<DisasterCategoryFilter, int> get categoryCounts {
    final counts = <DisasterCategoryFilter, int>{
      DisasterCategoryFilter.all: allIncidentsForSummary.length,
      DisasterCategoryFilter.flood: 0,
      DisasterCategoryFilter.earthquake: 0,
      DisasterCategoryFilter.landslide: 0,
      DisasterCategoryFilter.fire: 0,
    };

    for (final item in allIncidentsForSummary) {
      switch (item.disasterType) {
        case 'flood':
          counts[DisasterCategoryFilter.flood] =
              (counts[DisasterCategoryFilter.flood] ?? 0) + 1;
        case 'earthquake':
          counts[DisasterCategoryFilter.earthquake] =
              (counts[DisasterCategoryFilter.earthquake] ?? 0) + 1;
        case 'landslide':
          counts[DisasterCategoryFilter.landslide] =
              (counts[DisasterCategoryFilter.landslide] ?? 0) + 1;
        case 'fire':
          counts[DisasterCategoryFilter.fire] =
              (counts[DisasterCategoryFilter.fire] ?? 0) + 1;
      }
    }
    return counts;
  }

  HomeData copyWith({
    List<IncidentSummaryModel>? incidents,
    List<IncidentSummaryModel>? allIncidentsForSummary,
    List<SafeZoneModel>? safeZones,
    List<WatchAreaModel>? watchAreas,
    UserModel? currentUser,
    WatchAreaModel? activeWatchArea,
    bool clearActiveWatchArea = false,
    StatusCountsModel? apiStatusCounts,
    bool clearApiStatusCounts = false,
    DisasterCategoryFilter? selectedCategory,
    IncidentStatusFilter? selectedStatus,
    int? unreadAlertsCount,
    int? currentPage,
    int? lastPage,
    bool? isLoadingMore,
    bool? isFiltering,
    double? userLatitude,
    double? userLongitude,
    DateTime? lastUpdated,
  }) {
    return HomeData(
      incidents: incidents ?? this.incidents,
      allIncidentsForSummary:
          allIncidentsForSummary ?? this.allIncidentsForSummary,
      safeZones: safeZones ?? this.safeZones,
      watchAreas: watchAreas ?? this.watchAreas,
      currentUser: currentUser ?? this.currentUser,
      activeWatchArea: clearActiveWatchArea
          ? null
          : (activeWatchArea ?? this.activeWatchArea),
      apiStatusCounts: clearApiStatusCounts
          ? null
          : (apiStatusCounts ?? this.apiStatusCounts),
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedStatus: selectedStatus ?? this.selectedStatus,
      unreadAlertsCount: unreadAlertsCount ?? this.unreadAlertsCount,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isFiltering: isFiltering ?? this.isFiltering,
      userLatitude: userLatitude ?? this.userLatitude,
      userLongitude: userLongitude ?? this.userLongitude,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}
