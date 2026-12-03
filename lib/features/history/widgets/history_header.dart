import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/section_header.dart';

class HistoryHeader extends StatelessWidget {
  const HistoryHeader({super.key, required this.onFilterTap});

  final VoidCallback onFilterTap;

  @override
  Widget build(BuildContext context) {
    return SectionHeader(
      leadingIcon: Icons.history_edu_rounded,
      eyebrow: 'Pantaura • Tanggap Warga',
      title: 'Riwayat Laporan Warga',
    );
  }
}
