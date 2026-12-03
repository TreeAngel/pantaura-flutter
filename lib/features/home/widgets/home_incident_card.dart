import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/api_models.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/disaster_icon_box.dart';
import '../../../core/widgets/incident_confirmations_count.dart';
import '../../../core/widgets/incident_status_chip.dart';
import '../../../core/widgets/resolved_address_text.dart';

/// Kartu insiden bencana pada feed Beranda Warga.
class HomeIncidentCard extends StatelessWidget {
  const HomeIncidentCard({
    super.key,
    required this.incident,
    required this.onTap,
  });

  final IncidentSummaryModel incident;
  final VoidCallback onTap;

  IncidentStatus _mapStatus(String status) {
    return switch (status) {
      'verified' => IncidentStatus.verified,
      'resolution_submitted' => IncidentStatus.resolutionSubmitted,
      'resolved' => IncidentStatus.resolved,
      'rejected' => IncidentStatus.rejected,
      _ => IncidentStatus.unverified,
    };
  }

  IconData _disasterIcon(String type) {
    return switch (type) {
      'flood' => Icons.flood_rounded,
      'earthquake' => Icons.public_rounded,
      'landslide' => Icons.landslide_rounded,
      'fire' => Icons.local_fire_department_rounded,
      _ => Icons.warning_amber_rounded,
    };
  }

  String _relativeTime(DateTime? dateTime) {
    if (dateTime == null) return 'Baru saja';
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    return '${diff.inDays} hari lalu';
  }

  @override
  Widget build(BuildContext context) {
    final mappedStatus = _mapStatus(incident.status);
    final isResolved = mappedStatus == IncidentStatus.resolved;
    final fallbackLocation =
        '${incident.latitude.toStringAsFixed(4)}, ${incident.longitude.toStringAsFixed(4)}';

    return Material(
      color: AppColors.surfaceCard,
      borderRadius: AppRadius.roundedLg,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.roundedLg,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.spaceMd),
          decoration: BoxDecoration(
            borderRadius: AppRadius.roundedLg,
            border: Border.all(color: AppColors.borderSubtle),
            boxShadow: AppShadows.level1,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: Category chip + Status chip
              Wrap(
                spacing: AppSpacing.spaceXs,
                runSpacing: AppSpacing.spaceXs,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    constraints: const BoxConstraints(
                      minHeight: AppSpacing.statusChipMinHeight,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: AppRadius.roundedStandard,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _disasterIcon(incident.disasterType),
                          size: 15,
                          color: AppColors.textHeader,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          incident.disasterTypeLabel.isNotEmpty
                              ? incident.disasterTypeLabel
                              : incident.disasterType,
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.textHeader,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IncidentStatusChip(
                    status: mappedStatus,
                    customLabel: incident.statusLabel.isNotEmpty
                        ? incident.statusLabel.toUpperCase()
                        : null,
                  ),
                  ConfirmationsCount(
                    confirmationsCount: incident.confirmationsCount,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.spaceSm),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: AppRadius.roundedMd,
                    child: SizedBox(
                      width: 64,
                      height: 64,
                      child: DisasterIconBox(
                        disasterType: incident.disasterType,
                        status: incident.status,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.spaceSm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Title
                        Text(
                          incident.title,
                          style: AppTypography.headlineSm.copyWith(
                            color: AppColors.textHeader,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Location line
                            Icon(
                              Icons.pin_drop_rounded,
                              size: 18,
                              color: isResolved
                                  ? AppColors.statusResolved
                                  : AppColors.primary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: ResolvedAddressText(
                                address: incident.address,
                                latitude: incident.latitude,
                                longitude: incident.longitude,
                                fallbackText: fallbackLocation,
                                style: AppTypography.bodyMd.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.spaceSm),

              // Description highlight box
              if (incident.description.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.spaceXs),
                  decoration: BoxDecoration(
                    color: isResolved
                        ? AppColors.statusResolvedBg.withValues(alpha: 0.45)
                        : AppColors.surfaceContainerLow,
                    borderRadius: AppRadius.roundedMd,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        isResolved
                            ? Icons.verified_rounded
                            : Icons.info_outline_rounded,
                        size: 18,
                        color: isResolved
                            ? AppColors.statusResolved
                            : AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          incident.description,
                          style: AppTypography.bodySm.copyWith(
                            color: isResolved
                                ? const Color(0xFF15803D)
                                : AppColors.textHeader,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: AppSpacing.spaceSm),

              // Footer meta: reports count & relative time
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.statusResolutionBg,
                      borderRadius: AppRadius.roundedFull,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.campaign_rounded,
                          size: 15,
                          color: AppColors.textHeader,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${incident.reportsCount > 0 ? incident.reportsCount : 1} Laporan Warga Tergabung',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.textHeader,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        size: 14,
                        color: AppColors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _relativeTime(incident.createdAt),
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kartu yang menampilkan info Posko Siaga / Safe Zone terdekat dari lokasi user.
class SafeZoneReassuranceCard extends StatelessWidget {
  const SafeZoneReassuranceCard({
    super.key,
    required this.safeZones,
    this.userLatitude,
    this.userLongitude,
  });

  final List<SafeZoneModel> safeZones;
  final double? userLatitude;
  final double? userLongitude;

  ({SafeZoneModel? zone, double? distanceMeters}) _findNearestZone() {
    if (safeZones.isEmpty) return (zone: null, distanceMeters: null);

    final lat = userLatitude;
    final lng = userLongitude;
    if (lat == null || lng == null) {
      return (zone: safeZones.first, distanceMeters: null);
    }

    SafeZoneModel nearest = safeZones.first;
    var minDistance = Geolocator.distanceBetween(
      lat,
      lng,
      nearest.latitude,
      nearest.longitude,
    );

    for (final zone in safeZones.skip(1)) {
      final distance = Geolocator.distanceBetween(
        lat,
        lng,
        zone.latitude,
        zone.longitude,
      );
      if (distance < minDistance) {
        minDistance = distance;
        nearest = zone;
      }
    }

    return (zone: nearest, distanceMeters: minDistance);
  }

  String _formatDistance(double meters) {
    if (meters < 1000) return ' • ${meters.round()} m';
    return ' • ${(meters / 1000).toStringAsFixed(1)} km';
  }

  @override
  Widget build(BuildContext context) {
    final (:zone, :distanceMeters) = _findNearestZone();
    final distanceLabel =
        distanceMeters != null ? _formatDistance(distanceMeters) : '';
    final subtitle = zone != null
        ? 'Posko siaga terdekat (${zone.name}$distanceLabel) siap siaga 24 jam${zone.address != null ? ' di ${zone.address}' : ''}.'
        : 'Posko siaga terdekat siap siaga 24 jam untuk membantu warga sekitar.';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.spaceMd),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: AppRadius.roundedLg,
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: AppShadows.level1,
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: AppColors.statusResolutionBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.health_and_safety_rounded,
              color: AppColors.statusResolution,
              size: 22,
            ),
          ),
          const SizedBox(width: AppSpacing.spaceSm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kondisi Wilayah Terpantau Stabil',
                  style: AppTypography.labelMd.copyWith(
                    color: AppColors.textHeader,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTypography.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
