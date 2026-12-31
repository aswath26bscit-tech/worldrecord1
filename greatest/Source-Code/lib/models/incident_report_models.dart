import 'package:material_ui/material_ui.dart';

enum IncidentType {
  fireSmoke('Fire / Smoke', Icons.local_fire_department_rounded, Color(0xFFE11D48)),
  medical('Medical', Icons.medical_services_rounded, Color(0xFF0D9488)),
  blockedExit('Blocked Exit', Icons.block_rounded, Color(0xFFD97706)),
  electrical('Electrical', Icons.electrical_services_rounded, Color(0xFF4F46E5)),
  security('Security', Icons.shield_rounded, Color(0xFF1E3A5F)),
  other('Other', Icons.report_problem_rounded, Color(0xFF64748B));

  const IncidentType(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

enum ReportPriority {
  critical('Critical', Color(0xFFE11D48)),
  high('High', Color(0xFFD97706)),
  normal('Normal', Color(0xFF0284C7));

  const ReportPriority(this.label, this.color);

  final String label;
  final Color color;
}

enum ReportStatus {
  open('Open', Color(0xFFE11D48)),
  investigating('In Progress', Color(0xFFD97706)),
  resolved('Resolved', Color(0xFF0D9488));

  const ReportStatus(this.label, this.color);

  final String label;
  final Color color;
}

class EmergencyIncidentReport {
  const EmergencyIncidentReport({
    required this.id,
    required this.title,
    required this.type,
    required this.location,
    required this.description,
    required this.priority,
    required this.reporterName,
    required this.timestamp,
    this.status = ReportStatus.open,
  });

  final String id;
  final String title;
  final IncidentType type;
  final String location;
  final String description;
  final ReportPriority priority;
  final String reporterName;
  final String timestamp;
  final ReportStatus status;

  EmergencyIncidentReport copyWith({ReportStatus? status}) {
    return EmergencyIncidentReport(
      id: id,
      title: title,
      type: type,
      location: location,
      description: description,
      priority: priority,
      reporterName: reporterName,
      timestamp: timestamp,
      status: status ?? this.status,
    );
  }
}

List<EmergencyIncidentReport> buildSeedIncidentReports() {
  return const [
    EmergencyIncidentReport(
      id: 'INC-204',
      title: 'Boxes blocking East stairwell landing',
      type: IncidentType.blockedExit,
      location: 'Floor 2 • East Landing',
      description: 'Two large delivery cartons partially obstruct the push-bar fire exit door.',
      priority: ReportPriority.high,
      reporterName: 'Ananya Nair',
      timestamp: '12 mins ago',
      status: ReportStatus.investigating,
    ),
    EmergencyIncidentReport(
      id: 'INC-203',
      title: 'Flickering EXIT sign above corridor',
      type: IncidentType.electrical,
      location: 'Floor 1 • Reception Corridor',
      description: 'Green illuminated exit sign flickers intermittently when backup switch tests.',
      priority: ReportPriority.normal,
      reporterName: 'Ramesh Iyer',
      timestamp: 'Today, 10:15 AM',
      status: ReportStatus.open,
    ),
    EmergencyIncidentReport(
      id: 'INC-202',
      title: 'Minor water spill near pantry entrance',
      type: IncidentType.other,
      location: 'Floor 3 • West Pantry',
      description: 'Wet floor hazard cleaned and caution cone placed by housekeeping.',
      priority: ReportPriority.normal,
      reporterName: 'Divya Sharma',
      timestamp: 'Yesterday, 04:40 PM',
      status: ReportStatus.resolved,
    ),
  ];
}
