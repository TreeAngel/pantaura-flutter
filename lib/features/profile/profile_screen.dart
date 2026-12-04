import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/api_models.dart';
import '../../core/providers.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/emergency_112_dialog.dart';
import '../auth/auth_notifier.dart';
import '../home/home_notifier.dart';
import '../home/widgets/watch_area_sheet.dart';
import 'widgets/early_warning_sheet.dart';
import 'widgets/help_section.dart';
import 'widgets/logout_button.dart';
import 'widgets/logout_confirmation_sheet.dart';
import 'widgets/profile_header.dart';
import 'widgets/profile_identity_card.dart';
import 'widgets/security_section.dart';

/// Halaman profil warga: identitas, menu pajangan, bantuan, dan logout.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _showComingSoon(BuildContext context, String label) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label masih dikembangkan')),
    );
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    await ref.read(authNotifierProvider.notifier).logout();
    if (!context.mounted) return;
    context.go(AppRoutes.login);
  }

  Future<void> _showWatchAreaSheet(
    BuildContext context,
    WidgetRef ref,
    WatchAreaModel? activeWatchArea,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.bottomSheet,
      ),
      builder: (_) => WatchAreaSheet(
        activeWatchAreaId: activeWatchArea?.id,
        onAreaSelected: (area) =>
            ref.read(homeNotifierProvider.notifier).selectWatchArea(area),
      ),
    );
  }

  Future<void> _openEarlyWarningSheet(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final granted = await ref
        .read(permissionServiceProvider)
        .requestNotificationPermission(context: context);
    if (!context.mounted) return;

    if (!granted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Izin notifikasi diperlukan untuk simulasi peringatan dini.',
          ),
        ),
      );
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.bottomSheet,
      ),
      builder: (sheetContext) => EarlyWarningSimulationSheet(
        onTrigger: (category) async {
          try {
            await ref
                .read(notificationServiceProvider)
                .showDisasterEarlyWarning(category);
          } catch (error) {
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Gagal memicu simulasi notifikasi: $error'),
              ),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final authUser = switch (authState) {
      AuthAuthenticated(:final user) => user,
      _ => null,
    };
    // Fallback bila state auth belum terisi (mis. masuk langsung ke home).
    final homeUser = ref.watch(
      homeNotifierProvider.select((state) => state.value?.currentUser),
    );
    final activeWatchArea = ref.watch(
      homeNotifierProvider.select((state) => state.value?.activeWatchArea),
    );
    final user = authUser ?? homeUser;

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: AppSpacing.space2xl),
          child: Column(
            children: [
              ProfileHeader(
                onSettingsTap: () => _showComingSoon(context, 'Pengaturan'),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.margin),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.spaceMd),
                    ProfileIdentityCard(user: user),
                    const SizedBox(height: AppSpacing.spaceMd),
                    SecuritySection(
                      activeWatchArea: activeWatchArea,
                      onWatchAreaTap: () =>
                          _showWatchAreaSheet(context, ref, activeWatchArea),
                      onEarlyWarningTap: () =>
                          _openEarlyWarningSheet(context, ref),
                      onComingSoon: (label) =>
                          _showComingSoon(context, label),
                    ),
                    const SizedBox(height: AppSpacing.spaceMd),
                    HelpSection(
                      onComingSoon: (label) =>
                          _showComingSoon(context, label),
                      onEmergencyCall: () => showEmergency112Dialog(context),
                    ),
                    const SizedBox(height: AppSpacing.spaceMd),
                    LogoutButton(
                      onTap: () => showLogoutConfirmationSheet(
                        context,
                        onConfirm: () => _logout(context, ref),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
