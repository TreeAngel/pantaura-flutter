import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/api_models.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/resolved_address_text.dart';

/// Bottom sheet pratinjau titik aman / posko saat pin safe zone diketuk.
class SafeZonePreviewSheet extends StatelessWidget {
  const SafeZonePreviewSheet({
    super.key,
    required this.safeZone,
    required this.userPosition,
    required this.onClose,
  });

  final SafeZoneModel safeZone;
  final Position? userPosition;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.48,
      ),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppRadius.xl),
            topRight: Radius.circular(AppRadius.xl),
          ),
          boxShadow: AppShadows.level4,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.margin,
                AppSpacing.spaceXs,
                AppSpacing.spaceXs,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: onClose,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        height: 24,
                        alignment: Alignment.center,
                        child: Container(
                          width: 48,
                          height: 6,
                          decoration: BoxDecoration(
                            color: AppColors.outlineVariant,
                            borderRadius: AppRadius.roundedFull,
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onClose,
                    icon: const Icon(Icons.close_rounded, size: 20),
                    color: AppColors.onSurfaceVariant,
                    tooltip: 'Tutup pratinjau',
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.margin,
                  AppSpacing.space2xs,
                  AppSpacing.margin,
                  AppSpacing.spaceMd,
                ),
                child: _SafeZoneSheetContent(
                  safeZone: safeZone,
                  userPosition: userPosition,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.spaceSm),
          ],
        ),
      ),
    );
  }
}

class _SafeZoneSheetContent extends StatelessWidget {
  const _SafeZoneSheetContent({
    required this.safeZone,
    required this.userPosition,
  });

  final SafeZoneModel safeZone;
  final Position? userPosition;

  ({IconData icon, String label}) _resolveTypeMeta(String rawType) {
    final trimmed = rawType.trim();
    final lower = trimmed.toLowerCase();
    if (lower == 'hospital' ||
        lower.contains('rumah sakit') ||
        lower.contains('rumah_sakit')) {
      return (
        icon: Icons.local_hospital_rounded,
        label: lower == 'hospital' ? 'Rumah Sakit' : trimmed,
      );
    }
    if (lower == 'posko' || lower.contains('posko')) {
      return (
        icon: Icons.gite_rounded,
        label: lower == 'posko' ? 'Posko' : trimmed,
      );
    }
    return (
      icon: Icons.emergency_rounded,
      label: trimmed.isNotEmpty ? trimmed : 'Titik Aman',
    );
  }

  String _distanceLabel() {
    final position = userPosition;
    if (position == null) return '-';
    final meters = Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      safeZone.latitude,
      safeZone.longitude,
    );
    if (meters < 1000) return '${meters.round()} m dari Anda';
    return '${(meters / 1000).toStringAsFixed(1)} km dari Anda';
  }

  @override
  Widget build(BuildContext context) {
    final typeMeta = _resolveTypeMeta(safeZone.type);
    final fallbackAddress =
        'Lat: ${safeZone.latitude.toStringAsFixed(5)}, '
        'Lng: ${safeZone.longitude.toStringAsFixed(5)}';
    final rawDescription = safeZone.description?.trim();
    final descriptionText =
        (rawDescription != null && rawDescription.isNotEmpty)
            ? rawDescription
            : 'Belum ada keterangan tambahan untuk titik aman ini.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.spaceXs,
          runSpacing: AppSpacing.spaceXs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _ActiveStatusChip(isActive: safeZone.isActive),
            Container(
              constraints: const BoxConstraints(
                minHeight: AppSpacing.statusChipMinHeight,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.statusResolutionBg,
                borderRadius: AppRadius.roundedStandard,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    typeMeta.icon,
                    size: 14,
                    color: AppColors.statusResolution,
                  ),
                  const SizedBox(width: AppSpacing.space2xs),
                  Text(
                    typeMeta.label,
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.statusResolution,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: AppRadius.roundedFull,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.directions_car_rounded,
                    size: 14,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.space2xs),
                  Text(
                    _distanceLabel(),
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.spaceSm),
        Text(
          safeZone.name,
          style: AppTypography.headlineMd.copyWith(
            color: AppColors.textHeader,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.space2xs),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.location_on_rounded,
              size: 18,
              color: AppColors.primary,
            ),
            const SizedBox(width: AppSpacing.space2xs),
            Expanded(
              child: ResolvedAddressText(
                address: safeZone.address,
                latitude: safeZone.latitude,
                longitude: safeZone.longitude,
                fallbackText: fallbackAddress,
                style: AppTypography.bodyMd.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.spaceSm),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: AppRadius.roundedMd,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'INFORMASI TITIK AMAN',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space2xs),
                    Text(
                      descriptionText,
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.spaceXs),
                    Row(
                      children: [
                        const Icon(
                          Icons.people_outline_rounded,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: AppSpacing.space2xs),
                        Flexible(
                          child: Text(
                            'Kapasitas: ${safeZone.capacity != null ? '${safeZone.capacity} orang' : 'Tidak tersedia'}',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Koordinat: ${safeZone.latitude.toStringAsFixed(5)}, '
                      '${safeZone.longitude.toStringAsFixed(5)}',
                      style: AppTypography.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.spaceSm),
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: AppColors.statusResolvedBg,
                  borderRadius: AppRadius.roundedSm,
                ),
                child: Icon(
                  typeMeta.icon,
                  size: 40,
                  color: AppColors.statusResolved,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActiveStatusChip extends StatelessWidget {
  const _ActiveStatusChip({required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final bgColor =
        isActive ? AppColors.statusResolvedBg : AppColors.statusRejectedBg;
    final textColor =
        isActive ? AppColors.statusResolved : AppColors.statusRejected;

    return Container(
      constraints: const BoxConstraints(
        minHeight: AppSpacing.statusChipMinHeight,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.roundedStandard,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isActive ? Icons.check_circle_rounded : Icons.pause_circle_rounded,
            size: 14,
            color: textColor,
          ),
          const SizedBox(width: AppSpacing.space2xs),
          Text(
            isActive ? 'AKTIF' : 'NONAKTIF',
            style: AppTypography.labelSm.copyWith(
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
