import 'package:material_ui/material_ui.dart';
import 'package:pantaura/core/theme/theme.dart';


class ConfirmationsCount extends StatelessWidget {
  const new({
    super.key,
    required this.confirmationsCount,
  });

  final int confirmationsCount;

  @override
  Widget build(BuildContext context) {
    return Container(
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
            Icons.people_alt_rounded,
            size: 15,
            color: AppColors.textHeader,
          ),
          const SizedBox(width: 4),
          Text('$confirmationsCount Konfirmasi Warga',
            style: AppTypography.labelSm.copyWith(
                  color: AppColors.textHeader,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
