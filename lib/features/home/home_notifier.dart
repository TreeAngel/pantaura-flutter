import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/models/api_models.dart';
import '../../core/providers.dart';
import '../auth/auth_notifier.dart';
import 'home_state.dart';

/// Notifier untuk mengelola data Beranda Warga secara reaktif.
class HomeNotifier extends AsyncNotifier<HomeData> {
  @override
  Future<HomeData> build() async {
    return _fetchInitialData();
  }

  Future<HomeData> _fetchInitialData({
    DisasterCategoryFilter category = DisasterCategoryFilter.all,
    IncidentStatusFilter status = IncidentStatusFilter.all,
    WatchAreaModel? activeWatchArea,
  }) async {
    final incidentService = ref.read(incidentServiceProvider);
    final safeZoneService = ref.read(safeZoneServiceProvider);
    final watchAreaService = ref.read(watchAreaServiceProvider);
    final authService = ref.read(authServiceProvider);

    // Sebelum mengambil data spesifik user (watch area & alert), pastikan data
    // user tersedia. Bila belum ada di state auth, ambil lewat GET /auth/me.
    final authUser = switch (ref.read(authNotifierProvider)) {
      AuthAuthenticated(:final user) => user,
      _ => null,
    };
    final currentUser = authUser ??
        await authService
            .getMe()
            .then<UserModel?>((user) => user)
            .catchError((_) => null);
    final isAuthenticated = currentUser != null;

    // Jalankan request secara konkuren sesuai best practice Dart 3
    final incidentsFuture = activeWatchArea != null
        ? incidentService
            .getNearbyIncidents(
              latitude: activeWatchArea.latitude,
              longitude: activeWatchArea.longitude,
              type: category.apiValue,
              radiusMeters: activeWatchArea.radiusMeters,
            )
            .then(
              (list) => PaginatedList<IncidentSummaryModel>(
                data: _filterNearbyByStatus(list, status),
                currentPage: 1,
                lastPage: 1,
                total: list.length,
              ),
            )
        : _fetchIncidentsForFilter(
            category: category,
            status: status,
            page: 1,
          );

    final safeZonesFuture = safeZoneService
        .getSafeZones()
        .catchError((_) => <SafeZoneModel>[]);

    final watchAreasFuture = isAuthenticated
        ? watchAreaService
            .getWatchAreas()
            .catchError((_) => <WatchAreaModel>[])
        : Future.value(<WatchAreaModel>[]);

    final alertsFuture = isAuthenticated
        ? watchAreaService
            .getAlerts()
            .catchError((_) => <AlertModel>[])
        : Future.value(<AlertModel>[]);

    final userPositionFuture = _resolveUserPosition();

    final (paginatedIncidents, safeZones, watchAreas, alerts, userPosition) =
        await (
      incidentsFuture,
      safeZonesFuture,
      watchAreasFuture,
      alertsFuture,
      userPositionFuture,
    ).wait;

    final unreadCount = alerts.where((alert) => !alert.isRead).length;
    if (isAuthenticated && alerts.isNotEmpty && ref.mounted) {
      await ref.read(notificationServiceProvider).notifyNewAlerts(alerts);
    }

    return HomeData(
      incidents: paginatedIncidents.data,
      allIncidentsForSummary: paginatedIncidents.data,
      safeZones: safeZones.where((z) => z.isActive).toList(),
      watchAreas: watchAreas,
      currentUser: currentUser,
      activeWatchArea: activeWatchArea,
      apiStatusCounts: paginatedIncidents.statusCounts,
      selectedCategory: category,
      selectedStatus: status,
      unreadAlertsCount: unreadCount,
      currentPage: paginatedIncidents.currentPage,
      lastPage: paginatedIncidents.lastPage,
      userLatitude: userPosition?.latitude,
      userLongitude: userPosition?.longitude,
      lastUpdated: DateTime.now(),
    );
  }

  Future<Position?> _resolveUserPosition() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;

      final permission = await Geolocator.checkPermission();
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        return null;
      }

      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) return lastKnown;

      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 3),
        ),
      );
    } catch (_) {
      return null;
    }
  }

  /// Sinkronkan area pantauan & jumlah alert yang belum dibaca dari
  /// `watchAreaNotifierProvider` tanpa memuat ulang seluruh Beranda.
  void syncWatchAreaData({
    required List<WatchAreaModel> watchAreas,
    required int unreadAlertsCount,
  }) {
    final current = state.value;
    if (current == null) return;

    final active = current.activeWatchArea;
    final activeStillExists =
        active == null || watchAreas.any((area) => area.id == active.id);

    state = AsyncData(
      current.copyWith(
        watchAreas: watchAreas,
        unreadAlertsCount: unreadAlertsCount,
        clearActiveWatchArea: !activeStillExists,
      ),
    );

    // Area aktif dihapus → kembalikan daftar insiden ke semua wilayah.
    if (!activeStillExists) {
      unawaited(selectWatchArea(null));
    }
  }

  Future<PaginatedList<IncidentSummaryModel>> _fetchIncidentsForFilter({
    required DisasterCategoryFilter category,
    required IncidentStatusFilter status,
    required int page,
  }) async {
    final incidentService = ref.read(incidentServiceProvider);
    if (status == IncidentStatusFilter.inProcess) {
      final (unverified, resolutionSubmitted) = await (
        incidentService.getIncidents(
          status: 'unverified',
          type: category.apiValue,
          page: page,
        ),
        incidentService.getIncidents(
          status: 'resolution_submitted',
          type: category.apiValue,
          page: page,
        ),
      ).wait;

      final byId = <String, IncidentSummaryModel>{
        for (final item in resolutionSubmitted.data) item.id: item,
        for (final item in unverified.data) item.id: item,
      };
      final merged = byId.values.toList()
        ..sort((a, b) {
          final ta = a.createdAt ?? DateTime(0);
          final tb = b.createdAt ?? DateTime(0);
          return tb.compareTo(ta);
        });

      return PaginatedList<IncidentSummaryModel>(
        data: merged,
        currentPage: unverified.currentPage,
        lastPage: unverified.lastPage > resolutionSubmitted.lastPage
            ? unverified.lastPage
            : resolutionSubmitted.lastPage,
        total: unverified.total + resolutionSubmitted.total,
        statusCounts:
            unverified.statusCounts ?? resolutionSubmitted.statusCounts,
      );
    }

    return incidentService.getIncidents(
      status: status.apiValue,
      type: category.apiValue,
      page: page,
    );
  }

  List<IncidentSummaryModel> _filterNearbyByStatus(
    List<IncidentSummaryModel> list,
    IncidentStatusFilter status,
  ) {
    return switch (status) {
      IncidentStatusFilter.all => list,
      IncidentStatusFilter.verified =>
        list.where((item) => item.status == 'verified').toList(),
      IncidentStatusFilter.inProcess => list
          .where(
            (item) =>
                item.status == 'unverified' ||
                item.status == 'resolution_submitted',
          )
          .toList(),
      IncidentStatusFilter.resolved =>
        list.where((item) => item.status == 'resolved').toList(),
    };
  }

  /// Muat ulang seluruh data Beranda.
  Future<void> refresh() async {
    final current = state.value;
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _fetchInitialData(
        category: current?.selectedCategory ?? DisasterCategoryFilter.all,
        status: current?.selectedStatus ?? IncidentStatusFilter.all,
        activeWatchArea: current?.activeWatchArea,
      ),
    );
  }

  /// Ubah filter status bencana dan ambil data relevan dari API (termasuk status=resolved).
  Future<void> selectStatus(IncidentStatusFilter status) async {
    final current = state.value;
    if (current == null || current.selectedStatus == status) return;

    state = AsyncData(
      current.copyWith(
        selectedStatus: status,
        isFiltering: true,
      ),
    );

    try {
      final incidentService = ref.read(incidentServiceProvider);
      final watchArea = current.activeWatchArea;
      final category = current.selectedCategory;

      if (watchArea != null) {
        final nearby = await incidentService.getNearbyIncidents(
          latitude: watchArea.latitude,
          longitude: watchArea.longitude,
          type: category.apiValue,
          radiusMeters: watchArea.radiusMeters,
        );
        state = AsyncData(
          current.copyWith(
            incidents: _filterNearbyByStatus(nearby, status),
            allIncidentsForSummary: category == DisasterCategoryFilter.all
                ? _filterNearbyByStatus(nearby, status)
                : current.allIncidentsForSummary,
            selectedStatus: status,
            currentPage: 1,
            lastPage: 1,
            isFiltering: false,
            lastUpdated: DateTime.now(),
          ),
        );
      } else {
        final paginated = await _fetchIncidentsForFilter(
          category: category,
          status: status,
          page: 1,
        );
        state = AsyncData(
          current.copyWith(
            incidents: paginated.data,
            allIncidentsForSummary: category == DisasterCategoryFilter.all
                ? paginated.data
                : current.allIncidentsForSummary,
            apiStatusCounts: paginated.statusCounts ?? current.apiStatusCounts,
            selectedStatus: status,
            currentPage: paginated.currentPage,
            lastPage: paginated.lastPage,
            isFiltering: false,
            lastUpdated: DateTime.now(),
          ),
        );
      }
    } catch (_) {
      state = AsyncData(current.copyWith(isFiltering: false));
    }
  }

  /// Ubah filter kategori bencana dan ambil data relevan dari API.
  Future<void> selectCategory(DisasterCategoryFilter category) async {
    final current = state.value;
    if (current == null || current.selectedCategory == category) return;

    state = AsyncData(
      current.copyWith(
        selectedCategory: category,
        isFiltering: true,
      ),
    );

    try {
      final incidentService = ref.read(incidentServiceProvider);
      final watchArea = current.activeWatchArea;

      if (watchArea != null) {
        final nearby = await incidentService.getNearbyIncidents(
          latitude: watchArea.latitude,
          longitude: watchArea.longitude,
          type: category.apiValue,
          radiusMeters: watchArea.radiusMeters,
        );
        state = AsyncData(
          current.copyWith(
            incidents: _filterNearbyByStatus(nearby, current.selectedStatus),
            selectedCategory: category,
            currentPage: 1,
            lastPage: 1,
            isFiltering: false,
            lastUpdated: DateTime.now(),
          ),
        );
      } else {
        final paginated = await _fetchIncidentsForFilter(
          category: category,
          status: current.selectedStatus,
          page: 1,
        );
        state = AsyncData(
          current.copyWith(
            incidents: paginated.data,
            allIncidentsForSummary: category == DisasterCategoryFilter.all
                ? paginated.data
                : current.allIncidentsForSummary,
            apiStatusCounts: paginated.statusCounts ?? current.apiStatusCounts,
            selectedCategory: category,
            currentPage: paginated.currentPage,
            lastPage: paginated.lastPage,
            isFiltering: false,
            lastUpdated: DateTime.now(),
          ),
        );
      }
    } catch (_) {
      state = AsyncData(current.copyWith(isFiltering: false));
    }
  }

  /// Ubah area pantauan aktif (null = Semua Wilayah).
  Future<void> selectWatchArea(WatchAreaModel? watchArea) async {
    final current = state.value;
    if (current == null) return;

    state = AsyncData(
      current.copyWith(
        activeWatchArea: watchArea,
        clearActiveWatchArea: watchArea == null,
        isFiltering: true,
      ),
    );

    try {
      final incidentService = ref.read(incidentServiceProvider);
      final category = current.selectedCategory;

      if (watchArea != null) {
        final nearby = await incidentService.getNearbyIncidents(
          latitude: watchArea.latitude,
          longitude: watchArea.longitude,
          type: category.apiValue,
          radiusMeters: watchArea.radiusMeters,
        );
        state = AsyncData(
          current.copyWith(
            incidents: _filterNearbyByStatus(nearby, current.selectedStatus),
            allIncidentsForSummary:
                category == DisasterCategoryFilter.all ? nearby : current.allIncidentsForSummary,
            activeWatchArea: watchArea,
            clearApiStatusCounts: true,
            currentPage: 1,
            lastPage: 1,
            isFiltering: false,
            lastUpdated: DateTime.now(),
          ),
        );
      } else {
        final paginated = await _fetchIncidentsForFilter(
          category: category,
          status: current.selectedStatus,
          page: 1,
        );
        state = AsyncData(
          current.copyWith(
            incidents: paginated.data,
            allIncidentsForSummary: category == DisasterCategoryFilter.all
                ? paginated.data
                : current.allIncidentsForSummary,
            clearActiveWatchArea: true,
            apiStatusCounts: paginated.statusCounts ?? current.apiStatusCounts,
            currentPage: paginated.currentPage,
            lastPage: paginated.lastPage,
            isFiltering: false,
            lastUpdated: DateTime.now(),
          ),
        );
      }
    } catch (_) {
      state = AsyncData(current.copyWith(isFiltering: false));
    }
  }

  /// Pindah ke halaman insiden tertentu (pagination bernomor).
  Future<void> goToPage(int page) async {
    final current = state.value;
    if (current == null ||
        current.isLoadingMore ||
        current.activeWatchArea != null) {
      return;
    }
    if (page < 1 || page > current.lastPage || page == current.currentPage) {
      return;
    }

    state = AsyncData(current.copyWith(isLoadingMore: true));

    try {
      final paginated = await _fetchIncidentsForFilter(
        category: current.selectedCategory,
        status: current.selectedStatus,
        page: page,
      );

      state = AsyncData(
        current.copyWith(
          incidents: paginated.data,
          allIncidentsForSummary:
              current.selectedCategory == DisasterCategoryFilter.all
                  ? paginated.data
                  : current.allIncidentsForSummary,
          apiStatusCounts: paginated.statusCounts ?? current.apiStatusCounts,
          currentPage: paginated.currentPage,
          lastPage: paginated.lastPage,
          isLoadingMore: false,
          lastUpdated: DateTime.now(),
        ),
      );
    } catch (_) {
      state = AsyncData(current.copyWith(isLoadingMore: false));
    }
  }
}

/// Provider untuk HomeNotifier.
final homeNotifierProvider =
    AsyncNotifierProvider<HomeNotifier, HomeData>(() {
  return HomeNotifier();
});
