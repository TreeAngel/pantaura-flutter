import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/api_models.dart';
import '../../core/theme/theme.dart';
import 'map_notifier.dart';
import 'map_state.dart';
import 'widgets/incident_pin.dart';
import 'widgets/incident_preview_sheet.dart';
import 'widgets/map_controls.dart';
import 'widgets/map_filter_chips.dart';
import 'widgets/map_header.dart';
import 'widgets/map_search_bar.dart';
import 'widgets/safe_zone_pin.dart';
import 'widgets/safe_zone_preview_sheet.dart';
import 'widgets/user_location_pin.dart';

/// Peta bencana interaktif: tap pin → reload detail → bottom sheet.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final MapController _controller = MapController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onSafeZoneTap(SafeZoneModel zone) {
    ref.read(mapProvider.notifier).selectSafeZone(zone);
  }

  void _zoomBy(double delta) {
    final camera = _controller.camera;
    final nextZoom = (camera.zoom + delta).clamp(4.0, 19.0);
    _controller.move(camera.center, nextZoom);
  }

  Future<void> _locate() async {
    await ref.read(mapProvider.notifier).refreshLocation();
    if (!mounted) return;
    final position = ref.read(mapProvider).value?.userPosition;
    final target = position != null
        ? LatLng(position.latitude, position.longitude)
        : MapData.demoCenter;
    _controller.move(target, _controller.camera.zoom);
  }

  Future<void> _onSearchSubmitted(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    final target =
        await ref.read(mapProvider.notifier).searchLocation(trimmed);
    if (!mounted) return;

    if (target != null) {
      _controller.move(target, 15.0);
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Lokasi "$trimmed" tidak ditemukan'),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  List<Marker> _buildMarkers(MapData data) {
    final markers = <Marker>[];

    // Posko dipasang lebih dulu agar menang bila koordinatnya beririsan.
    for (final zone in data.safeZones) {
      markers.add(
        Marker(
          key: ValueKey(data.safeZoneMarkerId(zone)),
          point: data.pointOfSafeZone(zone),
          width: 72,
          height: 72,
          child: GestureDetector(
            onTap: () => _onSafeZoneTap(zone),
            child: Center(child: SafeZonePin(type: zone.type)),
          ),
        ),
      );
    }

    for (final incident in data.filteredIncidents) {
      markers.add(
        Marker(
          key: ValueKey('incident_${incident.id}'),
          point: data.pointOf(incident),
          width: 80,
          height: 80,
          child: GestureDetector(
            onTap: () =>
                ref.read(mapProvider.notifier).selectIncident(incident.id),
            child: Center(
              child: IncidentPin(
                disasterType: incident.disasterType,
                status: incident.status,
                reportsCount: incident.reportsCount,
                isSelected: data.selectedIncidentId == incident.id,
              ),
            ),
          ),
        ),
      );
    }

    final position = data.userPosition;
    final userPoint = position != null
        ? LatLng(position.latitude, position.longitude)
        : MapData.demoCenter;
    markers.add(
      Marker(
        key: const ValueKey('user_location'),
        point: userPoint,
        width: 112,
        height: 72,
        child: Center(child: UserLocationPin(isDemo: position == null)),
      ),
    );

    return markers;
  }

  @override
  Widget build(BuildContext context) {
    final mapAsync = ref.watch(mapProvider);
    final data = mapAsync.value ?? const MapData();
    final selectedDetail = data.selectedDetail;
    final selectedSafeZone = data.selectedSafeZone;

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            Positioned.fill(
              child: FlutterMap(
                mapController: _controller,
                options: const MapOptions(
                  initialCenter: MapData.demoCenter,
                  initialZoom: MapData.demoZoom,
                  minZoom: 4,
                  maxZoom: 19,
                  interactionOptions: InteractionOptions(
                    flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.paradisus_animalium.pantaura',
                    tileProvider: NetworkTileProvider(
                      cachingProvider: const DisabledMapCachingProvider(),
                    ),
                  ),
                  MarkerLayer(markers: _buildMarkers(data)),
                  const RichAttributionWidget(
                    attributions: [
                      TextSourceAttribution('OpenStreetMap contributors'),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  const MapHeader(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.margin,
                      AppSpacing.spaceXs,
                      AppSpacing.margin,
                      0,
                    ),
                    child: MapSearchBar(
                      query: data.searchQuery,
                      onSearch: ref.read(mapProvider.notifier).setSearch,
                      onSubmit: _onSearchSubmitted,
                      onClear: ref.read(mapProvider.notifier).clearSearch,
                      onLocate: _locate,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.margin,
                      AppSpacing.spaceXs,
                      0,
                      0,
                    ),
                    child: MapFilterChips(
                      counts: data.statusCounts,
                      activeFilter: data.activeStatusFilter,
                      onSelected: ref.read(mapProvider.notifier).setStatusFilter,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: AppSpacing.margin,
              bottom: AppSpacing.spaceMd,
              child: MapControls(
                onZoomIn: () => _zoomBy(1),
                onZoomOut: () => _zoomBy(-1),
                onLocate: _locate,
              ),
            ),
            if (selectedDetail != null || data.isDetailLoading)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: IncidentPreviewSheet(
                  detail: selectedDetail,
                  isLoading: data.isDetailLoading,
                  userPosition: data.userPosition,
                  onClose: ref.read(mapProvider.notifier).clearSelection,
                ),
              )
            else if (selectedSafeZone != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SafeZonePreviewSheet(
                  safeZone: selectedSafeZone,
                  userPosition: data.userPosition,
                  onClose: ref.read(mapProvider.notifier).clearSelection,
                ),
              ),
            if (mapAsync.isLoading)
              const Positioned.fill(
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              ),
            if (mapAsync.hasError)
              Positioned.fill(
                child: Container(
                  color: AppColors.surfaceCanvas.withValues(alpha: 0.92),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.marginLg),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.cloud_off_rounded,
                            size: 48,
                            color: AppColors.error,
                          ),
                          const SizedBox(height: AppSpacing.spaceSm),
                          Text(
                            'Gagal memuat peta bencana',
                            style: AppTypography.headlineSm.copyWith(
                              color: AppColors.textHeader,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.spaceMd),
                          FilledButton.icon(
                            onPressed: () => ref.invalidate(mapProvider),
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
