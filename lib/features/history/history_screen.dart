import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';
import 'history_notifier.dart';
import 'history_state.dart';
import 'widgets/history_empty_state.dart';
import 'widgets/history_filter_chips.dart';
import 'widgets/history_header.dart';
import 'widgets/history_report_card.dart';
import 'widgets/history_tab_bar.dart';

/// Riwayat laporan warga dengan tab, filter, pagination, dan pull-to-refresh.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _goToPage(int page) {
    ref.read(historyProvider.notifier).goToPage(page);
    _scrollToTop();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(historyProvider);
    final data = async.value ?? const HistoryData();
    final reports = data.filteredReports;

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: Column(
        children: [
          HistoryHeader(onFilterTap: _scrollToTop),
          Expanded(
            child: async.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
              error: (_, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.marginLg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.cloud_off_rounded,
                          size: 48, color: AppColors.error),
                      const SizedBox(height: AppSpacing.spaceSm),
                      Text(
                        'Gagal memuat riwayat laporan',
                        style: AppTypography.headlineSm
                            .copyWith(color: AppColors.textHeader),
                      ),
                      const SizedBox(height: AppSpacing.spaceMd),
                      FilledButton.icon(
                        onPressed: () => ref.invalidate(historyProvider),
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (_) => RefreshIndicator(
                color: AppColors.primary,
                onRefresh: ref.read(historyProvider.notifier).refresh,
                child: CustomScrollView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.margin,
                        AppSpacing.spaceMd,
                        AppSpacing.margin,
                        AppSpacing.spaceXs,
                      ),
                      sliver: SliverList.list(
                        children: [
                          HistoryTabBar(
                            activeTab: data.activeTab,
                            reportCount: data.reportCount,
                            recoveryCount: data.recoveryCount,
                            onChanged: ref.read(historyProvider.notifier).setTab,
                          ),
                          const SizedBox(height: AppSpacing.spaceSm),
                          HistoryFilterChips(
                            activeFilter: data.statusFilter,
                            onChanged:
                                ref.read(historyProvider.notifier).setStatusFilter,
                          ),
                        ],
                      ),
                    ),
                    if (reports.isEmpty)
                      SliverToBoxAdapter(
                        child: HistoryEmptyState(
                          message: data.statusFilter == 'rejected'
                              ? 'Belum ada laporan yang ditolak.'
                              : data.activeTab == HistoryTab.recovery
                                  ? 'Belum ada pengajuan pemulihan.'
                                  : 'Belum ada laporan pada filter ini.',
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.margin,
                        ),
                        sliver: SliverList.separated(
                          itemCount: reports.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.spaceSm),
                          itemBuilder: (context, index) =>
                              HistoryReportCard(report: reports[index]),
                        ),
                      ),
                    if (data.reports.isNotEmpty)
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.margin,
                          AppSpacing.spaceMd,
                          AppSpacing.margin,
                          0,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: _HistoryPaginationBar(
                            currentPage: data.currentPage,
                            lastPage: data.lastPage,
                            isLoading: data.isLoadingMore,
                            onPageSelected: _goToPage,
                          ),
                        ),
                      ),
                    const SliverToBoxAdapter(
                      child: SizedBox(height: 112),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryPaginationBar extends StatelessWidget {
  const _HistoryPaginationBar({
    required this.currentPage,
    required this.lastPage,
    required this.isLoading,
    required this.onPageSelected,
  });

  final int currentPage;
  final int lastPage;
  final bool isLoading;
  final ValueChanged<int> onPageSelected;

  List<int> _visiblePages() {
    if (lastPage <= 5) {
      return List<int>.generate(lastPage, (index) => index + 1);
    }
    var start = currentPage - 2;
    var end = currentPage + 2;
    if (start < 1) {
      end += 1 - start;
      start = 1;
    }
    if (end > lastPage) {
      start -= end - lastPage;
      end = lastPage;
    }
    start = start.clamp(1, lastPage);
    end = end.clamp(1, lastPage);
    return List<int>.generate(end - start + 1, (index) => start + index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = _visiblePages();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.spaceSm,
        vertical: AppSpacing.spaceXs,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: AppRadius.roundedLg,
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: AppShadows.level1,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Halaman $currentPage dari $lastPage',
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.textHeader,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (isLoading) ...[
                const SizedBox(width: AppSpacing.spaceXs),
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.spaceXs),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: AppSpacing.minTouchTarget,
                  height: AppSpacing.minTouchTarget,
                  child: IconButton(
                    onPressed: !isLoading && currentPage > 1
                        ? () => onPageSelected(currentPage - 1)
                        : null,
                    icon: const Icon(Icons.chevron_left_rounded),
                    tooltip: 'Halaman sebelumnya',
                  ),
                ),
                for (final page in pages) ...[
                  const SizedBox(width: 4),
                  _PageNumberButton(
                    page: page,
                    isActive: page == currentPage,
                    onTap: !isLoading && page != currentPage
                        ? () => onPageSelected(page)
                        : null,
                  ),
                ],
                const SizedBox(width: 4),
                SizedBox(
                  width: AppSpacing.minTouchTarget,
                  height: AppSpacing.minTouchTarget,
                  child: IconButton(
                    onPressed: !isLoading && currentPage < lastPage
                        ? () => onPageSelected(currentPage + 1)
                        : null,
                    icon: const Icon(Icons.chevron_right_rounded),
                    tooltip: 'Halaman berikutnya',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PageNumberButton extends StatelessWidget {
  const _PageNumberButton({
    required this.page,
    required this.isActive,
    required this.onTap,
  });

  final int page;
  final bool isActive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive ? AppColors.primary : AppColors.surfaceContainerLow,
      borderRadius: AppRadius.roundedStandard,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.roundedStandard,
        child: Container(
          constraints: const BoxConstraints(
            minWidth: 44,
            minHeight: AppSpacing.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          child: Text(
            '$page',
            style: AppTypography.labelMd.copyWith(
              color: isActive ? AppColors.onPrimary : AppColors.textHeader,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
