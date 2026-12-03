import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';

/// Tombol keluar + catatan keamanan data.
class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 56,
          child: OutlinedButton.icon(
            onPressed: onTap,
            icon: const Icon(Icons.logout_rounded, size: 24),
            label: Text(
              'Keluar dari Akun',
              style: AppTypography.headlineSm.copyWith(
                color: AppColors.statusVerified,
                fontWeight: FontWeight.w700,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.statusVerified,
              side: const BorderSide(color: AppColors.borderSubtle),
              shape: const RoundedRectangleBorder(
                borderRadius: AppRadius.roundedMd,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
