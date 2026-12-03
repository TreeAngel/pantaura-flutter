import 'package:material_ui/material_ui.dart';

import '../../../core/services/notification_service.dart';
import '../../../core/theme/theme.dart';

/// Bottom sheet simulasi notifikasi peringatan dini untuk 4 kategori bencana.
class EarlyWarningSimulationSheet extends StatelessWidget {
  const EarlyWarningSimulationSheet({
    super.key,
    required this.onTrigger,
  });

  final ValueChanged<EarlyWarningCategory> onTrigger;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.72,
      ),
      child: SafeArea(
        top: false,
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
                      onTap: () => Navigator.of(context).pop(),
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
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 20),
                    color: AppColors.onSurfaceVariant,
                    tooltip: 'Tutup simulasi',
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
                  AppSpacing.spaceLg,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SIMULASI PERINGATAN DINI BENCANA',
                      style: AppTypography.headlineMd.copyWith(
                        color: AppColors.textHeader,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pilih kategori bencana untuk menguji notifikasi prioritas tinggi '
                      'dengan suara sirine, getar, dan bypass Do Not Disturb.',
                      style: AppTypography.bodySm,
                    ),
                    const SizedBox(height: AppSpacing.spaceMd),
                    for (var i = 0; i < EarlyWarningCategory.values.length; i++) ...[
                      _EarlyWarningButton(
                        category: EarlyWarningCategory.values[i],
                        onTap: () => onTrigger(EarlyWarningCategory.values[i]),
                      ),
                      if (i < EarlyWarningCategory.values.length - 1)
                        const SizedBox(height: AppSpacing.spaceXs),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space2xs),
          ],
        ),
      ),
    );
  }
}

class _EarlyWarningButton extends StatelessWidget {
  const _EarlyWarningButton({
    required this.category,
    required this.onTap,
  });

  final EarlyWarningCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: category.color.withValues(alpha: 0.1),
      borderRadius: AppRadius.roundedMd,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.roundedMd,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSpacing.inputMinHeight),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.spaceMd,
            vertical: AppSpacing.spaceXs,
          ),
          decoration: BoxDecoration(
            borderRadius: AppRadius.roundedMd,
            border: Border.all(color: category.color.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: category.color,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  category.icon,
                  color: AppColors.onPrimary,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppSpacing.spaceSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.label,
                      style: AppTypography.labelLg.copyWith(
                        color: AppColors.textHeader,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      category.subtitle,
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.notifications_active_rounded,
                color: category.color,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
