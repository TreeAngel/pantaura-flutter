import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/network/api_exception.dart';
import '../../core/providers.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/emergency_112_dialog.dart';
import '../auth/auth_notifier.dart';
import 'home_notifier.dart';
import 'home_state.dart';
import 'watch_area_notifier.dart';
import 'widgets/home_alert_sheet.dart';
import 'widgets/home_category_filter.dart';
import 'widgets/home_emergency_banner.dart';
import 'widgets/home_header_section.dart';
import 'widgets/home_incident_card.dart';
import 'widgets/home_status_summary.dart';
import 'widgets/watch_area_sheet.dart';

/// Halaman Beranda Warga Pantaura sesuai desain Stitch & DESIGN.md.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(permissionServiceProvider).ensureAll();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _goToPage(int page) async {
    await ref.read(homeNotifierProvider.notifier).goToPage(page);
    if (!mounted || !_scrollController.hasClients) return;
    await _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  Future<void> _showWatchAreaSheet(HomeData data) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.bottomSheet,
      ),
      builder: (_) => WatchAreaSheet(
        activeWatchAreaId: data.activeWatchArea?.id,
        onAreaSelected: (area) =>
            ref.read(homeNotifierProvider.notifier).selectWatchArea(area),
      ),
    );
  }

  Future<void> _showAlertsSheet() async {
    await ref
        .read(permissionServiceProvider)
        .requestNotificationPermission();
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.bottomSheet,
      ),
      builder: (_) => HomeAlertSheet(
        onAlertSelected: (alert) {
          final incidentId = alert.incidentId;
          if (incidentId != null && incidentId.isNotEmpty && mounted) {
            context.push(AppRoutes.incidentDetail(incidentId));
          }
        },
      ),
    );
  }

  Future<void> _showEmergency112Dialog() => showEmergency112Dialog(context);

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authNotifierProvider, (previous, next) {
      if (previous is! AuthAuthenticated && next is AuthAuthenticated) {
        ref.read(permissionServiceProvider).ensureAll();
        ref.invalidate(watchAreaNotifierProvider);
      }
    });
    ref.listen(watchAreaNotifierProvider, (_, _) {});
    final homeAsync = ref.watch(homeNotifierProvider);
    final authState = ref.watch(authNotifierProvider);
    final fetchedName = homeAsync.value?.currentUser?.name;
    final authName = switch (authState) {
      AuthAuthenticated(:final user) => user.name,
      _ => null,
    };
    final rawName = (fetchedName != null && fetchedName.trim().isNotEmpty)
        ? fetchedName
        : authName;
    final userName = (rawName != null && rawName.trim().isNotEmpty)
        ? rawName.trim()
        : 'Warga Pantaura';

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      appBar: HomeTopBar(
        unreadAlertsCount: homeAsync.value?.unreadAlertsCount ?? 0,
        onAlertsTap: _showAlertsSheet,
        onProfileTap: () => context.go(AppRoutes.profile),
      ),
      body: homeAsync.when(
        loading: () => const _HomeLoadingView(),
        error: (error, _) {
          final message = error is ApiException
              ? error.message
              : 'Gagal memuat data beranda. Periksa koneksi internet Anda.';
          return _HomeErrorView(
            message: message,
            onRetry: () => ref.read(homeNotifierProvider.notifier).refresh(),
          );
        },
        data: (data) => RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => ref.read(homeNotifierProvider.notifier).refresh(),
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: HomeGreetingHeader(
                  userName: userName,
                  activeWatchArea: data.activeWatchArea,
                  isRefreshing: data.isFiltering,
                  onRefreshTap: () =>
                      ref.read(homeNotifierProvider.notifier).refresh(),
                  onWatchAreaTap: () => _showWatchAreaSheet(data),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.margin,
                  AppSpacing.spaceMd,
                  AppSpacing.margin,
                  AppSpacing.spaceMd,
                ),
                sliver: SliverList.list(
                  children: [
                    HomeEmergencyBanner(
                      onCreateReportTap: () =>
                          context.push(AppRoutes.createReport),
                      onEmergencyCallTap: _showEmergency112Dialog,
                    ),
                    const SizedBox(height: AppSpacing.spaceMd),
                    HomeStatusSummaryStrip(
                      counts: data.statusCounts,
                      lastUpdated: data.lastUpdated,
                      selectedStatus: data.selectedStatus,
                      onStatusSelected: (status) => ref
                          .read(homeNotifierProvider.notifier)
                          .selectStatus(status),
                    ),
                  ],
                ),
              ),
              SliverToBoxAdapter(
                child: HomeCategoryFilterBar(
                  selectedCategory: data.selectedCategory,
                  categoryCounts: data.categoryCounts,
                  onCategorySelected: (category) => ref
                      .read(homeNotifierProvider.notifier)
                      .selectCategory(category),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.margin,
                  AppSpacing.spaceMd,
                  AppSpacing.margin,
                  AppSpacing.spaceXs,
                ),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Insiden di Sekitar Anda',
                        style: AppTypography.headlineMd.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => context.go(AppRoutes.map),
                        iconAlignment: IconAlignment.end,
                        icon: const Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: AppColors.statusResolution,
                        ),
                        label: Text(
                          'Lihat Peta',
                          style: AppTypography.labelMd.copyWith(
                            color: AppColors.statusResolution,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (data.isFiltering)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.margin,
                      vertical: AppSpacing.spaceXs,
                    ),
                    child: LinearProgressIndicator(
                      color: AppColors.statusResolution,
                      backgroundColor: AppColors.surfaceTintIce,
                    ),
                  ),
                ),
              if (data.incidents.isEmpty)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.margin,
                    vertical: AppSpacing.spaceSm,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: _EmptyIncidentsCard(
                      selectedCategory: data.selectedCategory,
                      onResetFilter: () => ref
                          .read(homeNotifierProvider.notifier)
                          .selectCategory(DisasterCategoryFilter.all),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.margin,
                  ),
                  sliver: SliverList.separated(
                    itemCount: data.incidents.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.spaceSm),
                    itemBuilder: (context, index) {
                      final incident = data.incidents[index];
                      return HomeIncidentCard(
                        incident: incident,
                        onTap: () => context.push(
                          AppRoutes.incidentDetail(incident.id),
                        ),
                      );
                    },
                  ),
                ),
              if (data.activeWatchArea == null && data.incidents.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.margin,
                    AppSpacing.spaceMd,
                    AppSpacing.margin,
                    0,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: _HomePaginationBar(
                      currentPage: data.currentPage,
                      lastPage: data.lastPage,
                      isLoading: data.isLoadingMore,
                      onPageSelected: _goToPage,
                    ),
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.margin,
                  AppSpacing.spaceMd,
                  AppSpacing.margin,
                  112,
                ),
                sliver: SliverToBoxAdapter(
                  child: SafeZoneReassuranceCard(
                    safeZones: data.safeZones,
                    userLatitude: data.userLatitude,
                    userLongitude: data.userLongitude,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomePaginationBar extends StatelessWidget {
  const _HomePaginationBar({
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

class _EmptyIncidentsCard extends StatelessWidget {
  const _EmptyIncidentsCard({
    required this.selectedCategory,
    required this.onResetFilter,
  });

  final DisasterCategoryFilter selectedCategory;
  final VoidCallback onResetFilter;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.spaceLg),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: AppRadius.roundedLg,
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.verified_user_outlined,
            size: 44,
            color: AppColors.statusResolution,
          ),
          const SizedBox(height: AppSpacing.spaceXs),
          Text(
            'Belum ada insiden untuk kategori ${selectedCategory.label}',
            textAlign: TextAlign.center,
            style: AppTypography.headlineSm.copyWith(
              color: AppColors.textHeader,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Wilayah pantauan dalam kondisi aman atau tidak ada laporan baru.',
            textAlign: TextAlign.center,
            style: AppTypography.bodySm,
          ),
          if (selectedCategory != DisasterCategoryFilter.all) ...[
            const SizedBox(height: AppSpacing.spaceMd),
            SecondaryButton(
              label: 'Tampilkan Semua Kategori',
              onPressed: onResetFilter,
            ),
          ],
        ],
      ),
    );
  }
}

class _HomeLoadingView extends StatelessWidget {
  const _HomeLoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: AppColors.primary),
          SizedBox(height: AppSpacing.spaceSm),
          Text('Memuat kondisi wilayah terkini...'),
        ],
      ),
    );
  }
}

class _HomeErrorView extends StatelessWidget {
  const _HomeErrorView({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.marginLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 52,
              color: AppColors.error,
            ),
            const SizedBox(height: AppSpacing.spaceSm),
            Text(
              'Tidak Dapat Memuat Beranda',
              style: AppTypography.headlineMd.copyWith(
                color: AppColors.textHeader,
              ),
            ),
            const SizedBox(height: AppSpacing.spaceXs),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMd,
            ),
            const SizedBox(height: AppSpacing.spaceMd),
            PrimaryButton(
              label: 'Coba Lagi',
              icon: Icons.refresh_rounded,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
