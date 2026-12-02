import 'package:material_ui/material_ui.dart';
import 'package:pantaura/features/map/widgets/incident_pin.dart';

class DisasterIconBox extends StatelessWidget {
  const DisasterIconBox({
    super.key,
    required this.disasterType,
    required this.status,
  });

  final String disasterType;
  final String status;

  @override
  Widget build(BuildContext context) {
    final pinColor = statusPinColor(status);
    return Container(
      color: pinColor.withValues(alpha: 0.12),
      alignment: Alignment.center,
      child: Icon(disasterIcon(disasterType), size: 40, color: pinColor),
    );
  }
}
