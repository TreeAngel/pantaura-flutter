import 'package:material_ui/material_ui.dart';
import '../../../core/theme/theme.dart';
import '../home_state.dart';

/// Grid 2x2 ringkasan & tombol filter status bencana wilayah (Semua, Aktif, Proses, Pulih).
class HomeStatusSummaryStrip extends StatelessWidget {
  const HomeStatusSummaryStrip({
    super.key,
    required this.counts,
    required this.lastUpdated,
    required this.selectedStatus,
    required this.onStatusSelected,
  });

  final IncidentStatusCounts counts;
  final DateTime lastUpdated;
  final IncidentStatusFilter selectedStatus;
  final ValueChanged<IncidentStatusFilter> onStatusSelected;

  String _formatUpdatedTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inSeconds < 60) {
      return 'Baru saja diperbarui';
    }
    if (diff.inMinutes < 60) {
      return 'Pembaruan ${diff.inMinutes} menit lalu';
    }
    return 'Pembaruan ${diff.inHours} jam lalu';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Status Bencana Terekam',
                    style: AppTypography.headlineSm.copyWith(
                      color: AppColors.textHeader,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    _formatUpdatedTime(lastUpdated),
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.spaceXs),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: AppColors.statusResolved,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.spaceXs),
        Row(
          children: [
            Expanded(
              child: _SummaryStatCard(
                label: 'Semua',
                sublabel: 'Seluruh Insiden',
                count: counts.all,
                icon: Icons.apps_rounded,
                color: AppColors.primary,
                backgroundColor: AppColors.surfaceContainerLow,
                isSelected: selectedStatus == IncidentStatusFilter.all,
                onTap: () => onStatusSelected(IncidentStatusFilter.all),
              ),
            ),
            const SizedBox(width: AppSpacing.spaceXs),
            Expanded(
              child: _SummaryStatCard(
                label: 'Aktif',
                sublabel: 'Terverifikasi',
                count: counts.verified,
                icon: Icons.warning_amber_rounded,
                color: AppColors.statusVerified,
                backgroundColor: const Color(0xFFFEF2F2),
                isSelected: selectedStatus == IncidentStatusFilter.verified,
                onTap: () => onStatusSelected(IncidentStatusFilter.verified),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.spaceXs),
        Row(
          children: [
            Expanded(
              child: _SummaryStatCard(
                label: 'Proses',
                sublabel: 'Pengecekan',
                count: counts.inProcess,
                icon: Icons.schedule_rounded,
                color: AppColors.statusUnverified,
                backgroundColor: const Color(0xFFFFFBEB),
                isSelected: selectedStatus == IncidentStatusFilter.inProcess,
                onTap: () => onStatusSelected(IncidentStatusFilter.inProcess),
              ),
            ),
            const SizedBox(width: AppSpacing.spaceXs),
            Expanded(
              child: _SummaryStatCard(
                label: 'Pulih',
                sublabel: 'Telah Tuntas',
                count: counts.resolved,
                icon: Icons.check_circle_rounded,
                color: AppColors.statusResolved,
                backgroundColor: const Color(0xFFF0FDF4),
                isSelected: selectedStatus == IncidentStatusFilter.resolved,
                onTap: () => onStatusSelected(IncidentStatusFilter.resolved),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SummaryStatCard extends StatelessWidget {
  const _SummaryStatCard({
    required this.label,
    required this.sublabel,
    required this.count,
    required this.icon,
    required this.color,
    required this.backgroundColor,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final String sublabel;
  final int count;
  final IconData icon;
  final Color color;
  final Color backgroundColor;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: AppRadius.roundedMd,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.roundedMd,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.spaceSm),
          decoration: BoxDecoration(
            borderRadius: AppRadius.roundedMd,
            border: Border.all(
              color: isSelected ? color : color.withValues(alpha: 0.2),
              width: isSelected ? 2 : 1,
            ),
            boxShadow: isSelected ? AppShadows.level2 : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, size: 18, color: color),
                  Text(
                    '$count',
                    style: AppTypography.headlineMd.copyWith(
                      color: color,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: AppTypography.labelMd.copyWith(
                  color: AppColors.textHeader,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                sublabel,
                style: AppTypography.caption.copyWith(fontSize: 11),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
