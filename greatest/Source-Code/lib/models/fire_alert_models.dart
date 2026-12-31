import 'package:material_ui/material_ui.dart';

enum AlertSeverity {
  critical('Critical', Icons.local_fire_department_rounded, Color(0xFFE11D48)),
  warning('Warning', Icons.warning_amber_rounded, Color(0xFFD97706)),
  drill('Fire Drill', Icons.campaign_rounded, Color(0xFF4F46E5)),
  allClear('All Clear', Icons.verified_rounded, Color(0xFF0D9488));

  const AlertSeverity(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

class FireAlert {
  const FireAlert({
    required this.id,
    required this.title,
    required this.location,
    required this.message,
    required this.severity,
    required this.timestamp,
    this.acknowledged = false,
  });

  final String id;
  final String title;
  final String location;
  final String message;
  final AlertSeverity severity;
  final String timestamp;
  final bool acknowledged;

  bool get isActiveUrgent =>
      !acknowledged && (severity == AlertSeverity.critical || severity == AlertSeverity.warning);

  FireAlert copyWith({bool? acknowledged}) {
    return FireAlert(
      id: id,
      title: title,
      location: location,
      message: message,
      severity: severity,
      timestamp: timestamp,
      acknowledged: acknowledged ?? this.acknowledged,
    );
  }
}

List<FireAlert> buildSeedFireAlerts() {
  return const [
    FireAlert(
      id: 'FA-301',
      title: 'Smoke Sensor Advisory',
      location: 'Floor 2 • East Pantry',
      message: 'Elevated heat detected near microwave bay. Floor Warden inspecting — keep East Stairwell clear.',
      severity: AlertSeverity.warning,
      timestamp: 'Just now',
      acknowledged: false,
    ),
    FireAlert(
      id: 'FA-300',
      title: 'Scheduled Fire Evacuation Drill',
      location: 'All Floors (1–3)',
      message: 'Quarterly evacuation drill begins Friday at 3:00 PM. Gather at assigned assembly zones A & B.',
      severity: AlertSeverity.drill,
      timestamp: 'Today, 09:30 AM',
      acknowledged: false,
    ),
    FireAlert(
      id: 'FA-299',
      title: 'Sensor Check Complete — All Clear',
      location: 'Floor 3 • Server Core',
      message: 'Routine smoke detector calibration completed with zero faults. Normal operations resumed.',
      severity: AlertSeverity.allClear,
      timestamp: 'Yesterday, 05:15 PM',
      acknowledged: true,
    ),
  ];
}
