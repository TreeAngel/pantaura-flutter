import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../incidents/add_report/widgets/section_step_header.dart';

/// Peta interaktif dengan pin yang bisa digeser pengguna + input alamat manual.
class LocationPickerSection extends StatefulWidget {
  const LocationPickerSection({
    super.key,
    required this.pin,
    required this.address,
    required this.isLocating,
    required this.onPinMoved,
    required this.onRefreshGps,
    required this.onAddressChanged,
  });

  final LatLng? pin;
  final String address;
  final bool isLocating;
  final ValueChanged<LatLng?> onPinMoved;
  final Future<void> Function() onRefreshGps;
  final ValueChanged<String> onAddressChanged;

  @override
  State<LocationPickerSection> createState() => _LocationPickerSectionState();
}

class _LocationPickerSectionState extends State<LocationPickerSection> {
  static const LatLng _fallbackCenter = LatLng(-6.19099, 106.84264);
  static const double _moveThreshold = 0.0002;
  static const Duration _moveDebounce = Duration(milliseconds: 300);

  final MapController _controller = MapController();
  late final TextEditingController _addressController;
  Timer? _moveTimer;
  bool _showManualAddress = false;
  LatLng? _lastReportedPoint;

  @override
  void initState() {
    super.initState();
    _addressController = TextEditingController(text: widget.address);
    _lastReportedPoint = widget.pin;
  }

  @override
  void didUpdateWidget(covariant LocationPickerSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.address != oldWidget.address &&
        widget.address != _addressController.text) {
      _addressController.text = widget.address;
    }
    final pin = widget.pin;
    if (pin == null) {
      _moveTimer?.cancel();
      _lastReportedPoint = null;
      return;
    }
    if (pin == oldWidget.pin || pin == _lastReportedPoint) return;
    _moveTimer?.cancel();
    _lastReportedPoint = pin;
    _controller.move(pin, _controller.camera.zoom);
  }

  @override
  void dispose() {
    _moveTimer?.cancel();
    _controller.dispose();
    _addressController.dispose();
    super.dispose();
  }

  static bool _beyondThreshold(LatLng a, LatLng b) =>
      (a.latitude - b.latitude).abs() > _moveThreshold ||
      (a.longitude - b.longitude).abs() > _moveThreshold;

  void _handleMapMoved(LatLng center) {
    _moveTimer?.cancel();
    _moveTimer = Timer(_moveDebounce, () {
      final anchor = _lastReportedPoint ?? widget.pin;
      // Belum ada titik (GPS masih berjalan): jangan menaruh pin dari geseran peta.
      if (anchor == null || !_beyondThreshold(anchor, center)) return;
      _lastReportedPoint = center;
      widget.onPinMoved(center);
    });
  }

  void _handleLongPress(LatLng point) {
    _moveTimer?.cancel();
    _lastReportedPoint = point;
    widget.onPinMoved(point);
  }

  void _removePin() {
    _moveTimer?.cancel();
    _lastReportedPoint = null;
    widget.onPinMoved(null);
  }

  void _zoomBy(double delta) {
    final camera = _controller.camera;
    final nextZoom = (camera.zoom + delta).clamp(12.0, 19.0);
    _controller.move(camera.center, nextZoom);
  }

  Future<void> _refreshGps() async {
    await widget.onRefreshGps();
    if (!mounted) return;
    final target = widget.pin ?? _lastReportedPoint;
    if (target != null) {
      _controller.move(target, _controller.camera.zoom);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pin = widget.pin;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.margin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionStepHeader(
            stepNumber: '2',
            title: 'Lokasi Kejadian',
            badgeText: 'Wajib',
          ),
          const SizedBox(height: AppSpacing.spaceSm),
          RepaintBoundary(
            child: ClipRRect(
              borderRadius: AppRadius.roundedLg,
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.3,
                width: double.infinity,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: FlutterMap(
                        key: const ValueKey<String>('create_report_map'),
                        mapController: _controller,
                        options: MapOptions(
                          initialCenter: pin ?? _fallbackCenter,
                          initialZoom: 15,
                          minZoom: 12,
                          maxZoom: 19,
                          interactionOptions: const InteractionOptions(
                            flags:
                                InteractiveFlag.all & ~InteractiveFlag.rotate,
                          ),
                          onLongPress: (_, point) => _handleLongPress(point),
                          onPositionChanged: (camera, hasGesture) {
                            if (hasGesture) _handleMapMoved(camera.center);
                          },
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName:
                                'com.paradisus_animalium.pantaura',
                            tileProvider: NetworkTileProvider(
                              cachingProvider:
                                  const DisabledMapCachingProvider(),
                            ),
                          ),
                          if (pin != null)
                            MarkerLayer(
                              markers: [
                                Marker(
                                  point: pin,
                                  width: 132,
                                  height: 68,
                                  child: GestureDetector(
                                    onTap: _removePin,
                                    child: const Center(child: _ReportPin()),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: AppSpacing.spaceXs,
                      right: AppSpacing.spaceXs,
                      child: Material(
                        color: AppColors.surfaceCard,
                        borderRadius: AppRadius.roundedMd,
                        child: InkWell(
                          onTap: _refreshGps,
                          borderRadius: AppRadius.roundedMd,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.spaceSm,
                              vertical: AppSpacing.space2xs,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (widget.isLocating)
                                  const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.primary,
                                    ),
                                  )
                                else
                                  const Icon(Icons.my_location_rounded,
                                      size: 18, color: AppColors.primary),
                                const SizedBox(width: AppSpacing.space2xs),
                                Text(
                                  'GPS Akurat',
                                  style: AppTypography.labelSm.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 56,
                      right: AppSpacing.spaceXs,
                      child: _ZoomControls(
                        onZoomIn: () => _zoomBy(1),
                        onZoomOut: () => _zoomBy(-1),
                      ),
                    ),
                    const Positioned(
                      bottom: AppSpacing.spaceXs,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: _MapGuideChip(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.spaceSm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.spaceMd),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: AppRadius.roundedLg,
              boxShadow: AppShadows.level1,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: AppColors.statusResolutionBg,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.pin_drop_rounded,
                          size: 22, color: AppColors.statusResolution),
                    ),
                    const SizedBox(width: AppSpacing.spaceSm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.address.trim().isEmpty
                                ? 'Titik lokasi kejadian'
                                : widget.address.trim(),
                            style: AppTypography.headlineSm.copyWith(
                              color: AppColors.textHeader,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.space2xs),
                          Text(
                            pin == null
                                ? 'Titik belum ditentukan — ketuk peta'
                                : '${pin.latitude.toStringAsFixed(5)}, '
                                    '${pin.longitude.toStringAsFixed(5)}',
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.spaceXs),
                Align(
                  child: TextButton.icon(
                    onPressed: () =>
                        setState(() => _showManualAddress = !_showManualAddress),
                    icon: const Icon(Icons.edit_location_alt_rounded,
                        size: 18),
                    label: Text(
                      _showManualAddress
                          ? 'Sembunyikan Alamat Manual'
                          : 'Ketik Alamat Patokan Manual',
                      style: AppTypography.labelMd.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                if (_showManualAddress) ...[
                  const SizedBox(height: AppSpacing.space2xs),
                  TextField(
                    controller: _addressController,
                    onChanged: widget.onAddressChanged,
                    maxLines: 2,
                    style: AppTypography.bodyMd,
                    decoration: InputDecoration(
                      hintText: 'Contoh: Jl. Otista Raya No. 45, RT 04/RW 02',
                      hintStyle: AppTypography.bodyMd
                          .copyWith(color: AppColors.outline),
                      filled: true,
                      fillColor: AppColors.surfaceCanvas,
                      border: const OutlineInputBorder(
                        borderRadius: AppRadius.roundedStandard,
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.all(AppSpacing.spaceSm),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Kontrol zoom: 12–19 sesuai batas [MapOptions].
class _ZoomControls extends StatelessWidget {
  const _ZoomControls({
    required this.onZoomIn,
    required this.onZoomOut,
  });

  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: AppRadius.roundedMd,
        boxShadow: AppShadows.level2,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: IconButton(
              onPressed: onZoomIn,
              icon: const Icon(Icons.add_rounded, size: 26),
              color: AppColors.textHeader,
              tooltip: 'Perbesar (maks 19)',
            ),
          ),
          const Divider(height: 1, color: AppColors.borderSubtle),
          SizedBox(
            width: 48,
            height: 48,
            child: IconButton(
              onPressed: onZoomOut,
              icon: const Icon(Icons.remove_rounded, size: 26),
              color: AppColors.textHeader,
              tooltip: 'Perkecil (maks 12)',
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportPin extends StatelessWidget {
  const _ReportPin();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: const BoxDecoration(
            color: AppColors.statusVerified,
            shape: BoxShape.circle,
            boxShadow: AppShadows.level2,
          ),
          child: const Icon(Icons.location_on_rounded,
              color: AppColors.onPrimary, size: 22),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.textHeader.withValues(alpha: 0.9),
            borderRadius: AppRadius.roundedSm,
          ),
          child: Text(
            'Pusat Titik Laporan',
            style: AppTypography.caption.copyWith(
              color: AppColors.onPrimary,
              fontSize: 10,
            ),
          ),
        ),
      ],
    );
  }
}

class _MapGuideChip extends StatelessWidget {
  const _MapGuideChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(AppSpacing.spaceXs),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.spaceSm,
        vertical: AppSpacing.space2xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard.withValues(alpha: 0.95),
        borderRadius: AppRadius.roundedFull,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Expanded(
            flex: 1,
            child: Icon(Icons.touch_app_rounded,
                size: 15, color: AppColors.primary),
          ),
          Expanded(
            flex: 6,
            child: Text(
              'Tekan lama peta untuk titik • ketuk pin untuk hapus',
              style: AppTypography.caption.copyWith(color: AppColors.textHeader),
            ),
          ),
        ],
      ),
    );
  }
}
