import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/section_header.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.onSettingsTap});

  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    return SectionHeader(
      leadingIcon: Icons.person_rounded,
      title: 'Profil Warga',
    );
  }
}
