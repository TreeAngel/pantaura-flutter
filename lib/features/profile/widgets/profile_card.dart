import 'package:material_ui/material_ui.dart';
import 'package:pantaura/core/theme/theme.dart';

/// Kartu umum untuk section profil.
class ProfileCard extends StatelessWidget {
  const ProfileCard({
    super.key,
    required this.title,
    this.icon,
    this.subtitle,
    required this.children,
  });

  final String title;
  final IconData? icon;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.spaceMd),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: AppRadius.roundedLg,
        boxShadow: AppShadows.level1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceTintIce,
                    borderRadius: AppRadius.roundedSm,
                  ),
                  child: Icon(icon, size: 20, color: AppColors.primary),
                ),
                const SizedBox(width: AppSpacing.spaceXs),
                Expanded(
                  child: Text(
                    title,
                    style: AppTypography.headlineSm.copyWith(
                      color: AppColors.textHeader,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            if (subtitle != null) ...[
              const SizedBox(height: AppSpacing.space2xs),
              Padding(
                padding: const EdgeInsets.only(left: 40),
                child: Text(subtitle!, style: AppTypography.caption),
              ),
            ],
            const SizedBox(height: AppSpacing.spaceSm),
          ] else
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.spaceXs),
              child: Text(
                title,
                style: AppTypography.headlineSm.copyWith(
                  color: AppColors.textHeader,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ...children,
        ],
      ),
    );
  }
}
